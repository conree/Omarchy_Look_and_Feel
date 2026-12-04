from pathlib import Path
from tempfile import TemporaryDirectory
from contextlib import ExitStack
from unittest.mock import patch
import json,os,socket,sys
import subprocess
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import transaction as tx
import browser_font_actions as app
import global_font_actions as fonts
metadata='Test Sans\tTest Sans,Test Sans Medium\nTest Mono\tTest Mono\n'
with patch.object(app.subprocess, 'run', return_value=subprocess.CompletedProcess([],0,metadata,'')):
    notes=app.family_notes('Test Sans Medium','Test Mono',{'brave-browser.desktop'})
    assert len(notes)==1 and 'Custom' in notes[0] and 'Test Sans Medium' in notes[0]
    assert app.family_notes('Test Sans','Test Mono',{'brave-browser.desktop'})==[]
    assert app.family_notes('Missing','Test Mono',{'brave-browser.desktop'})==[]
    assert app.family_notes('Test Sans Medium','Test Mono',set())==[]
    # Chrome uses the same adapter: its note names Chrome, and both browsers get one each.
    notes=app.family_notes('Test Sans Medium','Test Mono',{'google-chrome.desktop'})
    assert len(notes)==1 and notes[0].startswith('Chrome ')
    notes=app.family_notes('Test Sans Medium','Test Mono',{'brave-browser.desktop','com.google.Chrome.desktop'})
    assert [n.split()[0] for n in notes]==['Brave','Chrome']
with patch.object(app.subprocess,'run',side_effect=OSError('font query unavailable')):
    assert app.family_notes('Test Sans Medium','Test Mono',{'brave-browser.desktop'})==[]
old={'webkit':{'webprefs':{'fonts':{'standard':{'Zyyy':'Old','Jpan':'Keep Japanese'},'fixed':{'Zyyy':'Old Mono'}},'default_font_size':18}},'unrelated':{'value':1}}
wanted={'standard':'Avenir Next','sansserif':'Avenir Next','serif':'Avenir Next','fixed':'Comic Code Ligatures','size':16,'fixed_size':16}
for bad in ({'webkit':None},{'webkit':{'webprefs':None}},{'webkit':{'webprefs':{'fonts':7}}}):
    try:app.values(bad)
    except ValueError:pass
    else:raise AssertionError('invalid structure accepted')
# The same scenario for each managed Chromium-family browser.
for TARGET,NAME,DESKTOP in (('brave-default-preferences','Brave','brave-browser.desktop'),
                             ('chrome-default-preferences','Chrome','google-chrome.desktop')):
    with TemporaryDirectory(prefix='laf-browser-fonts-') as tmp,ExitStack() as stack:
        home=Path(tmp);path=home/tx.FILE_TARGETS[TARGET];path.parent.mkdir(parents=True)
        stack.enter_context(patch.object(tx,'_home',return_value=home))
        stack.enter_context(patch.dict(os.environ,{'XDG_CONFIG_HOME':str(home/'.config'),'XDG_STATE_HOME':str(home/'.local/state')}))
        path.write_text(json.dumps(old))
        payload=json.dumps(app.merge(old,wanted)).encode()
        newest=json.loads(path.read_text());newest['saved.before.lock']='keep';path.write_text(json.dumps(newest))
        tid=tx.apply_file_targets({TARGET:payload},label='browser')
        current=json.loads(path.read_text());assert app.values(current)==wanted
        assert current['saved.before.lock']=='keep'
        assert current['webkit']['webprefs']['fonts']['standard']['Jpan']=='Keep Japanese'
        current['unrelated']['value']=2;current['after.startup']=True;path.write_text(json.dumps(current))
        assert tx.rollback_latest(label='browser')==tid
        restored=json.loads(path.read_text());assert app.values(restored)==app.values(old)
        assert restored['after.startup'] and restored['unrelated']['value']==2
        # Exact-snapshot Undo also refuses before any write when browser is running.
        tid=tx.apply_file_targets({TARGET:payload},label='browser')
        lock=path.parent.parent/'SingletonLock';lock.symlink_to('running-browser')
        before=path.read_bytes()
        try:tx.rollback_latest(label='browser')
        except RuntimeError:pass
        else:raise AssertionError('running browser Undo allowed')
        assert path.read_bytes()==before
        lock.unlink();assert tx.rollback_latest(label='browser')==tid
        # Revalidate profile selection even for stale prepared payloads.
        state=path.parent.parent/'Local State';state.write_text('{"profile":{"last_used":"Profile 1"}}')
        before=path.read_bytes()
        try:tx.apply_file_targets({TARGET:payload},label='browser')
        except RuntimeError:pass
        else:raise AssertionError('non-selected profile written')
        assert path.read_bytes()==before
        state.unlink()
        # A stale local lock is diagnostic only: it remains a write barrier and
        # none of Chromium's lock artifacts are removed by the plugin.
        child=subprocess.Popen(['true']); dead_pid=child.pid; child.wait()
        hostname=socket.gethostname()
        lock.symlink_to(f'{hostname}-{dead_pid}')
        assert app.probable_stale_lock(path) and app.busy(path)
        with patch.object(fonts, 'HOME', home):
            result, pending = app.build('New Sans', 12, 'New Mono', 12, {DESKTOP})
        assert not result and f'Open {NAME} normally' in pending[0]['reason']
        before=path.read_bytes()
        try: tx.apply_file_targets({TARGET:payload}, label='stale-lock')
        except RuntimeError as exc: assert 'stale profile lock' in str(exc)
        else: raise AssertionError('stale browser lock bypassed')
        assert lock.is_symlink() and path.read_bytes()==before
        with patch.object(app.os, 'readlink', side_effect=[f'{hostname}-{dead_pid}', 'changed-lock']):
            assert not app.probable_stale_lock(path)
        with patch.object(app.os, 'kill', side_effect=PermissionError('not permitted')):
            assert not app.probable_stale_lock(path)
        lock.unlink()
        for name in (f'{hostname}-{os.getpid()}', f'remote-host-{dead_pid}', 'invalid-lock', f'{hostname}-0'):
            lock.symlink_to(name)
            assert app.busy(path) and not app.probable_stale_lock(path)
            assert 'stale profile lock' not in app.busy_reason(path)
            assert lock.is_symlink()
            lock.unlink()
        # A browser startup detected after writing leaves recoverable state, never
        # overwrites the now-live profile during rollback, and recovers after close.
        real_write=tx._atomic_write
        def start_browser(target,payload,mode):
            real_write(target,payload,mode)
            if target==path:lock.symlink_to('running-browser')
        with patch.object(tx,'_atomic_write',side_effect=start_browser):
            try:tx.apply_file_targets({TARGET:payload},label='startup')
            except tx.TransactionError:pass
            else:raise AssertionError('concurrent startup ignored')
        journals=[json.loads(p.read_text()) for p in tx.transactions_path().glob('*/transaction.json')]
        assert any(j.get('label')=='startup' and j['state']=='recovery_required' for j in journals)
        lock.unlink();assert tx.recover_pending()
with TemporaryDirectory(prefix='laf-browser-both-') as tmp,ExitStack() as stack:
    home=Path(tmp)
    stack.enter_context(patch.object(tx,'_home',return_value=home))
    stack.enter_context(patch.object(fonts,'HOME',home))
    for target in app.TARGETS:
        p=home/tx.FILE_TARGETS[target];p.parent.mkdir(parents=True);p.write_text(json.dumps(old))
    result,pending=app.build('New Sans',12,'New Mono',12,{'brave-browser.desktop','google-chrome.desktop'})
    assert set(result)==set(app.TARGETS) and not pending
    assert all(app.values(json.loads(v))['standard']=='New Sans' for v in result.values())
    result,pending=app.build('New Sans',12,'New Mono',12,{'google-chrome.desktop'})
    assert set(result)=={'chrome-default-preferences'}
    assert tx.BROWSER_FONT_TARGETS==app.TARGETS
print('Browser tests passed (Brave and Chrome): merge/Undo preservation, malformed data, closed-profile guards, selected-profile recheck, startup interruption and recovery.')
