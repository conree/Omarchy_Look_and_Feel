"""Offline default-profile font preferences. The browser must remain closed."""
from contextlib import contextmanager
from pathlib import Path
import copy,json,os,re,socket,stat
import subprocess

# Chromium-family browsers whose default profile fonts are managed, all with the
# same Preferences schema: display name, file target, and launcher ids.
BROWSERS = (
    ('Brave', 'brave-default-preferences', ('brave-browser.desktop',)),
    ('Chrome', 'chrome-default-preferences', ('google-chrome.desktop', 'com.google.Chrome.desktop')),
)
TARGETS = tuple(target for _name, target, _ids in BROWSERS)


def installed(desktop_ids):
    """The managed browsers whose launcher is present, in table order."""
    return [(name, target) for name, target, ids in BROWSERS if any(i in desktop_ids for i in ids)]


def name_for(path):
    """The browser that owns a Preferences path, for messages."""
    from transaction import FILE_TARGETS, _home
    try:
        rel = str(Path(path).relative_to(_home()))
    except ValueError:
        return 'the browser'
    for name, target, _ids in BROWSERS:
        if FILE_TARGETS.get(target) == rel:
            return name
    return 'the browser'


FIELDS = {
    'standard': ('webkit','webprefs','fonts','standard','Zyyy'),
    'serif': ('webkit','webprefs','fonts','serif','Zyyy'),
    'sansserif': ('webkit','webprefs','fonts','sansserif','Zyyy'),
    'fixed': ('webkit','webprefs','fonts','fixed','Zyyy'),
    'size': ('webkit','webprefs','default_font_size'),
    'fixed_size': ('webkit','webprefs','default_fixed_font_size'),
}


def family_notes(system_family, terminal_family, desktop_ids):
    """Explain Chromium's first-family-only menu without changing font faces."""
    browsers = [name for name, _target in installed(desktop_ids)]
    if not browsers:
        return []
    try:
        result = subprocess.run(['fc-list', ':scalable=true', '--format', '%{family[0]}\t%{family}\n'],
                                capture_output=True, text=True, timeout=5, check=True)
        if len(result.stdout) > 1024 * 1024:
            return []
        primary, aliases = set(), set()
        for line in result.stdout.splitlines():
            first, separator, names = line.partition('\t')
            if separator:
                primary.add(first)
                aliases.update(names.split(','))
        return [f'{name} may display Custom for {family} in its font menu. '
                'The selected font family name is preserved.'
                for name in browsers
                for family in dict.fromkeys((system_family, terminal_family))
                if family in aliases and family not in primary]
    except (OSError, subprocess.SubprocessError, UnicodeError):
        return []


def values(data):
    if not isinstance(data, dict):raise ValueError('invalid browser preferences')
    result={}
    for key, parts in FIELDS.items():
        node=data
        for part in parts:
            if not isinstance(node,dict):raise ValueError('unsupported browser font preference structure')
            if part not in node:
                node=None
                break
            node=node[part]
            if node is None and part != parts[-1]:
                raise ValueError('unsupported null browser preference structure')
        result[key]=node
    validate(result)
    return result


def validate(row):
    if not isinstance(row,dict) or set(row)!=set(FIELDS):raise ValueError('invalid browser font snapshot')
    for key,value in row.items():
        if value is None:continue
        if key in ('size','fixed_size'):
            if type(value) is not int or not 1 <= value <= 200:raise ValueError('invalid browser font size')
        elif not isinstance(value,str) or len(value)>300 or any(ord(c)<32 for c in value):
            raise ValueError('invalid browser font family')


def merge(data,row):
    values(data);validate(row);result=copy.deepcopy(data)
    for key,parts in FIELDS.items():
        node=result
        for part in parts[:-1]:
            node=node.setdefault(part,{})
        if row[key] is None:node.pop(parts[-1],None)
        else:node[parts[-1]]=row[key]
    return result


def busy(path):
    lock=Path(path).parent.parent/'SingletonLock'
    try:
        lock.lstat()
        return True
    except FileNotFoundError:
        return False
    except OSError:
        return True


def probable_stale_lock(path):
    """Read-only diagnosis; never bypass the Chromium singleton write gate."""
    lock = Path(path).parent.parent / 'SingletonLock'
    try:
        before = lock.lstat()
        if not stat.S_ISLNK(before.st_mode) or before.st_uid != os.getuid():
            return False
        target = os.readlink(lock)
        match = re.fullmatch(r'(.+)-([1-9][0-9]*)', target)
        if not match or match.group(1) != socket.gethostname():
            return False
        pid = int(match.group(2))
        if pid > 2**31 - 1:
            return False
        try:
            os.kill(pid, 0)
        except ProcessLookupError:
            pass
        except (OSError, OverflowError):
            return False
        else:
            return False
        after = lock.lstat()
        return ((before.st_dev, before.st_ino, before.st_uid, before.st_mtime_ns)
                == (after.st_dev, after.st_ino, after.st_uid, after.st_mtime_ns)
                and os.readlink(lock) == target)
    except (OSError, ValueError, OverflowError):
        return False


def busy_reason(path):
    if probable_stale_lock(path):
        name = name_for(path)
        return (f'{name} appears to have a stale profile lock. Open {name} normally, '
                'fully quit it, then Apply again.')
    return 'Save work and close the browser, then keep it closed while applying its font defaults.'


def assert_closed_default(path):
    path=Path(path)
    from transaction import _ensure_home_path
    _ensure_home_path(path,allow_missing_leaf=False)
    if busy(path):
        raise RuntimeError(busy_reason(path))
    state=path.parent.parent/'Local State'
    if state.exists():
        _ensure_home_path(state,allow_missing_leaf=False)
        data=json.loads(state.read_text())
        if not isinstance(data,dict) or not isinstance(data.get('profile',{}),dict):
            raise ValueError('unsupported browser profile metadata')
        if data.get('profile',{}).get('last_used','Default')!='Default':
            raise RuntimeError('the supported browser profile is not selected')


@contextmanager
def lock_paths(paths):
    # The transaction's own lock serializes plugin writers. Chromium does not
    # honor an advisory Python lock: require it to remain closed, and check at
    # each write as well. Do not manufacture a Chromium SingletonLock.
    browsers=[Path(p) for p in paths if Path(p).name=='Preferences']
    for path in browsers:assert_closed_default(path)
    yield


def build(system_family,system_size,terminal_family,terminal_size,desktop_ids):
    targets,pending={},[]
    for name,target in installed(desktop_ids):
        found,waiting=_build_one(name,target,system_family,system_size,terminal_family,terminal_size)
        targets.update(found);pending.extend(waiting)
    return targets,pending


def _build_one(name,target,system_family,system_size,terminal_family,terminal_size):
    from transaction import FILE_TARGETS
    from global_font_actions import HOME,_read
    path=HOME/FILE_TARGETS[target]
    if not path.is_file():return {},[{'app':name,'action':'profile-unresolved','reason':'The supported default browser profile was not found.'}]
    state=path.parent.parent/'Local State'
    if state.is_file():
        state_data=json.loads(_read(state))
        if not isinstance(state_data,dict) or not isinstance(state_data.get('profile',{}),dict):
            raise ValueError('unsupported browser profile metadata')
        last=state_data.get('profile',{}).get('last_used','Default')
        if last!='Default':return {},[{'app':name,'action':'profile-unresolved','reason':'The selected browser profile needs a reviewed font adapter.'}]
    data=json.loads(_read(path))
    selected={'standard':system_family,'serif':system_family,'sansserif':system_family,'fixed':terminal_family,
              'size':round(system_size*96/72),'fixed_size':round(terminal_size*96/72)}
    if values(data) == selected:return {},[]
    if busy(path):return {},[{'app':name,'action':'close-and-apply','reason':busy_reason(path)}]
    return {target:(json.dumps(merge(data,selected),ensure_ascii=False,separators=(',',':'))+'\n').encode()},[]
