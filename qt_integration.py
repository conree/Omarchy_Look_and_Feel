"""Detect Qt theme plugins and journal a single Omarchy session override.

Plugin metadata is read without loading its library. We never change the
activation environment or restart applications. A fresh login is required when
changing the selector; Omarchy imports the compositor environment at startup.
"""
from functools import lru_cache
from pathlib import Path
import os
import re

BEGIN = '\n-- Look and Feel Qt integration BEGIN\n'
END = '-- Look and Feel Qt integration END\n'


@lru_cache(maxsize=1)
def plugins():
    try:
        from PySide6.QtCore import QLibraryInfo, QPluginLoader
    except ImportError:
        return {}
    roots = {5: Path('/usr/lib/qt/plugins'),
             6: Path(QLibraryInfo.path(QLibraryInfo.PluginsPath))}
    result = {}
    for version, root in roots.items():
        path = root / f'platformthemes/libqt{version}ct.so'
        if path.is_file():
            keys = QPluginLoader(str(path)).metaData().get('MetaData', {}).get('Keys', [])
            result[version] = set(keys) & {'qt5ct', 'qt6ct'}
    return result


def gtk_palette_supported(version):
    if version != 6 or os.environ.get("QT_QPA_PLATFORMTHEME") != "gtk3":
        return False
    try:
        from PySide6.QtCore import QLibraryInfo, QPluginLoader
        version = QLibraryInfo.version()
        plugin = Path(QLibraryInfo.path(QLibraryInfo.PluginsPath)) / 'platformthemes/libqgtk3.so'
        keys = QPluginLoader(str(plugin)).metaData().get('MetaData', {}).get('Keys', [])
        return (version.majorVersion(), version.minorVersion()) >= (6, 10) and 'gtk3' in keys
    except ImportError:
        return False


def active(version):
    return os.environ.get('QT_QPA_PLATFORMTHEME', '').split(':')[0] in plugins().get(version, set())


def foreign_lines(text):
    """The lines another program added below Look & Feel's own Qt block, if any.

    Only when the block itself is whole and untouched; anything else is not
    another program's addition but a damaged block, and stays an error."""
    if text.count(BEGIN) != 1 or text.count(END) != 1:
        return None
    at, end = text.index(BEGIN), text.index(END) + len(END)
    if at > end or text.endswith(END):
        return None
    value = text[at + len(BEGIN):end - len(END)]
    if not re.fullmatch(r'-- Applied in session: ([A-Za-z0-9_.-]{1,200})\nhl.env\("QT_QPA_PLATFORMTHEME", "(qt5ct|qt6ct)"\)\n', value):
        return None
    tail = text[end:]
    return tail if tail.strip() else None


def _shown(line, limit=120):
    """One line of someone else's file, safe and short enough to show."""
    clean = ''.join(ch for ch in line if ch.isprintable()).strip()
    return clean if len(clean) <= limit else clean[:limit - 1].rstrip() + '…'


def _window_classes(tail):
    """Window classes the added lines are about (`class = "…"` in a window rule)."""
    found = []
    for pattern in re.findall(r'\bclass\s*=\s*"((?:[^"\\\n]|\\.){1,200})"', tail)[:8]:
        plain = pattern.replace('\\\\', '\\').replace('\\.', '.').strip('^$')
        if re.fullmatch(r'[A-Za-z0-9_.-]{1,200}', plain) and plain not in found:
            found.append(plain)
    return found


def _application_name(window_class):
    """The installed application that opens windows of this class, by its launcher."""
    from configparser import ConfigParser, Error
    data_home = os.environ.get('XDG_DATA_HOME') or str(Path.home() / '.local/share')
    roots = [data_home] + (os.environ.get('XDG_DATA_DIRS') or '/usr/local/share:/usr/share').split(':')
    wanted = window_class.lower()
    for root in roots[:16]:
        folder = Path(root) / 'applications'
        try:
            entries = sorted(folder.glob('*.desktop'))[:2000]
        except OSError:
            continue
        for entry in entries:
            try:
                if entry.stat().st_size > 64 * 1024:
                    continue
                parser = ConfigParser(interpolation=None, strict=False)
                parser.read_string(entry.read_text('utf-8', errors='replace'))
                section = parser['Desktop Entry']
            except (OSError, Error, KeyError, UnicodeError):
                continue
            if wanted in {entry.stem.lower(), section.get('StartupWMClass', '').strip().lower()}:
                name = _shown(section.get('Name', ''), 60)
                if name:
                    return name
    return None


def _apps_for(tail):
    """'for OmaClient (io.github.conree.omaclient)', from the window rules in the lines, or ''."""
    apps = []
    for window_class in _window_classes(tail):
        name = _application_name(window_class)
        label = f'{name} ({window_class})' if name else window_class
        if label not in apps:
            apps.append(label)
    return f' for {" and ".join(apps)}' if apps else ''


def override_notice(tail, changed, where='~/.config/hypr/hyprland.lua'):
    """The warning when lines below the block set the Qt theme selector, or None.

    Lines below the block that leave QT_QPA_PLATFORMTHEME alone are harmless
    (the block's setting still holds) and are not reported at all. A later line
    that sets it wins over the block, so that one is said plainly."""
    import hashlib
    from datetime import datetime
    touching = [line for line in tail.splitlines() if 'QT_QPA_PLATFORMTHEME' in line]
    if not touching:
        return None
    value = re.search(r'QT_QPA_PLATFORMTHEME["\']?\s*,\s*["\']([^"\'\n]{0,60})["\']', tail)
    to = f' to “{_shown(value[1], 60)}”' if value else ''
    when = datetime.fromtimestamp(changed).strftime('%-d %b at %H:%M') if changed else 'recently'
    reason = (f'Your Qt theme is being overridden. On {when}, a line{_apps_for(tail)} was added to {where} '
              f'below Look & Feel\'s Qt block that sets QT_QPA_PLATFORMTHEME{to}: “{_shown(touching[0])}”. '
              'Because it comes after the block, it wins, and Qt applications will not follow your Look & Feel theme. '
              'Remove that line, or move it above the Look & Feel block, then sign out and back in.')
    return reason, hashlib.sha256(tail.encode('utf-8')).hexdigest()


def blocked_notice(tail, where='~/.config/hypr/hyprland.lua'):
    """When Look & Feel must change its block but someone else's lines sit below it."""
    lines = [line for line in tail.splitlines() if line.strip()]
    first = _shown(lines[0]) if lines else ''
    return (f'Look & Feel needs to update its Qt block in {where}, but {len(lines)} line{"s" if len(lines) != 1 else ""}'
            f'{_apps_for(tail)} sit below it, beginning “{first}”. Look & Feel never rewrites lines it did not write. '
            'Move them above the Look & Feel block, then click APPLY CHANGES again.')


def decode(text):
    from wezterm_blocks import _tokens
    body, selector = text, None
    if BEGIN in text or END in text:
        if text.count(BEGIN) != 1 or text.count(END) != 1 or not text.endswith(END):
            raise ValueError('Qt integration block was edited; preserving the Hyprland configuration.')
        at = text.index(BEGIN)
        comments = {a for kind, a, _ in _tokens(text, comments=True) if kind == 'COMMENT'}
        if at + 1 not in comments or text.index(END) not in comments:
            raise ValueError('Qt integration marker is inside a Lua literal.')
        value = text[at + len(BEGIN):-len(END)]
        match = re.fullmatch(r'-- Applied in session: ([A-Za-z0-9_.-]{1,200})\nhl.env\("QT_QPA_PLATFORMTHEME", "(qt5ct|qt6ct)"\)\n', value)
        if not match:
            raise ValueError('Qt integration block was edited; preserving it.')
        body, selector = text[:at], {'session': match[1], 'selector': match[2]}
    return {'body': body, 'integration': selector}


def encode(data):
    selector = data.get('integration')
    if selector is not None and (not isinstance(selector, dict) or set(selector) != {'selector', 'session'}
            or selector['selector'] not in {'qt5ct', 'qt6ct'}
            or not re.fullmatch(r'[A-Za-z0-9_.-]{1,200}', selector['session'])):
        raise ValueError('Unsupported Qt selector')
    body = data.get('body', '')
    return body + (BEGIN + f'-- Applied in session: {selector["session"]}\nhl.env("QT_QPA_PLATFORMTHEME", "{selector["selector"]}")\n' + END if selector else '')


def checked_config(text):
    """Reject ambiguous control flow before appending executable configuration."""
    from wezterm_blocks import _tokens
    data = decode(text)
    tokens = list(_tokens(data['body']))
    stack, default_loaded = [], False
    for index, (word, a, b) in enumerate(tokens):
        if 'function' not in stack:
            if word == 'local':
                rest = tokens[index + 1:]
                if rest and rest[0][0] == 'function':
                    rest = rest[1:]
                expect_name = True
                for token, _, _ in rest:
                    if expect_name:
                        if token in {'hl', 'require'}:
                            raise ValueError('Custom Hyprland API binding needs a reviewed integration adapter.')
                        expect_name = False
                    elif token == ',':
                        expect_name = True
                    else:
                        break
            if word == 'return':
                raise ValueError('Custom Hyprland return needs a reviewed integration adapter.')
            following = [t[0] for t in tokens[index:index+5]]
            if (word in {'hl', 'require'} and index + 1 < len(tokens) and tokens[index + 1][0] in {'=', ','}
                    or following[:4] == ['hl', '.', 'env', '=']
                    or following[:4] == ['function', 'hl', '.', 'env']
                    or following[:2] == ['function', 'require']):
                raise ValueError('Custom Hyprland hl binding needs a reviewed integration adapter.')
            if not stack and word == 'require' and [t[0] for t in tokens[index:index+4]] == ['require', '(', 'STRING', ')']:
                literal = data['body'][tokens[index+2][1]:tokens[index+2][2]]
                default_loaded |= literal in ('"default.hypr.omarchy"', "'default.hypr.omarchy'")
        if word in ('(', '[', '{', 'function', 'if', 'do', 'repeat'):
            stack.append(word)
        elif word in (')', ']', '}', 'end', 'until'):
            allowed = {')': {'('}, ']': {'['}, '}': {'{'}, 'end': {'function', 'if', 'do'}, 'until': {'repeat'}}
            if not stack or stack.pop() not in allowed[word]:
                raise ValueError('Unsupported Hyprland Lua structure')
    if stack or not default_loaded:
        raise ValueError('Qt integration requires the standard Omarchy Lua configuration.')
    return data


def prepare(plan, *, automatic):
    from application_themes import read
    available = plugins()
    if 5 not in available:
        if Path('/usr/lib/qt/plugins/platformthemes/libqt5ct.so').is_file():
            plan.wait('Qt', 'detector-unavailable', 'Could not inspect the installed Qt 5 integration. PySide6 and readable qtct plugin metadata are required.')
        return None
    if not {5, 6}.issubset(available):
        plan.wait('Qt', 'integration-unavailable', 'Both qt5ct and qt6ct must be installed before enabling the shared Qt integration.')
        return None
    common = available[5] & available[6]
    if not common:
        plan.wait('Qt', 'integration-unavailable', 'Installed Qt integrations have no shared selector; both qt5ct and qt6ct need compatible versions.')
        return None
    selected = 'qt6ct' if 'qt6ct' in common else 'qt5ct'
    try:
        raw = read('hypr-qt-integration', missing=False).decode()
        tail = foreign_lines(raw)
        if tail is not None:
            # Someone else's lines below the block are never rewritten here.
            # Harmless ones (they leave the Qt selector alone) are not
            # reported; one that overrides the selector is, until it is fixed
            # or the owner says "Got it".
            from seen_notices import seen
            from transaction import FILE_TARGETS
            where = '~/' + FILE_TARGETS['hypr-qt-integration']
            try:
                changed = (Path.home() / FILE_TARGETS['hypr-qt-integration']).stat().st_mtime
            except OSError:
                changed = None
            notice = override_notice(tail, changed, where)
            if notice is not None:
                reason, fingerprint = notice
                if fingerprint not in seen():
                    plan.wait('Qt', 'qt-overridden', reason, notice=fingerprint)
                return None
            raw = raw[:len(raw) - len(tail)]
        data = checked_config(raw)
        # Do not introduce a new desktop integration from the background timer.
        if data['integration'] is None and all(active(v) for v in available):
            return os.environ['QT_QPA_PLATFORMTHEME'].split(':')[0]
        previous = data['integration']
        if (previous or {}).get('selector') != selected and automatic:
            plan.wait('Qt', 'apply-integration', 'Press Apply once to enable the shared Qt font and palette integration.')
            return None
        if (previous or {}).get('selector') != selected:
            # Theme Apply runs before Fonts Apply. Do not activate existing
            # malformed fonts merely by enabling qtct; Theme owns no fonts.
            from managed_preferences import decode as preferences
            from global_font_actions import _parse_qt_font
            for version in (5, 6):
                target = f'qt{version}ct-settings'
                values = preferences(target, read(target))
                for key in ('Fonts/general', 'Fonts/fixed'):
                    if key in values and _parse_qt_font(values[key], version) is None:
                        plan.wait('Qt', 'repair-fonts-first',
                                  f'Qt {version} has malformed saved fonts. Apply Fonts first, then apply the theme again to enable Qt integration.')
                        return None
        session = os.environ.get('HYPRLAND_INSTANCE_SIGNATURE', '')
        if not re.fullmatch(r'[A-Za-z0-9_.-]{1,200}', session):
            raise ValueError('Apply Qt integration from the active Omarchy desktop session.')
        if tail is not None and (previous or {}).get('selector') != selected:
            plan.wait('Qt', 'move-lines', blocked_notice(tail, where))
            return None
        data['integration'] = previous if (previous or {}).get('selector') == selected else {'selector': selected, 'session': session}
        if tail is None:
            plan.targets['hypr-qt-integration'] = encode(data).encode()
            plan.surfaces.append('Qt desktop integration for the next login')
        if data['integration']['session'] == session or not all(active(v) for v in available):
            plan.wait('Qt', 'login', 'Qt integration is saved. Sign out and back in once so launchers and newly opened Qt applications use it.')
        return selected
    except (OSError, ValueError, RuntimeError) as exc:
        plan.wait('Qt', 'integration-conflict', str(exc))
        return None
