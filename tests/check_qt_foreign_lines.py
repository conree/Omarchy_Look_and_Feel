"""Someone else's lines below the Qt block: harmless ones are not reported; an override is, plainly."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile
from unittest.mock import patch
SOURCE = Path(__file__).resolve().parents[1]
if len(sys.argv) == 1:
    with tempfile.TemporaryDirectory(prefix='laf-qt-foreign-') as root:
        env = dict(os.environ, HOME=root, XDG_CONFIG_HOME=root+'/config', XDG_STATE_HOME=root+'/state', XDG_DATA_HOME=root+'/data', QT_QPA_PLATFORMTHEME='gtk3', HYPRLAND_INSTANCE_SIGNATURE='test-session', PYTHONDONTWRITEBYTECODE='1')
        subprocess.run([sys.executable, '-B', __file__, 'run'], env=env, check=True)
    raise SystemExit()
sys.path.insert(0, str(SOURCE))
import application_themes as themes
import qt_integration as qt
import seen_notices
import transaction as tx
import controller

path = Path.home() / tx.FILE_TARGETS['hypr-qt-integration']
path.parent.mkdir(parents=True, exist_ok=True)
apps = Path(os.environ['XDG_DATA_HOME']) / 'applications'
apps.mkdir(parents=True)
(apps / 'org.example.mail.desktop').write_text('[Desktop Entry]\nType=Application\nName=Example Mail\nExec=true\n')
block = ('\n-- Look and Feel Qt integration BEGIN\n-- Applied in session: other-session\n'
         'hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")\n-- Look and Feel Qt integration END\n')
base = 'require("default.hypr.omarchy")\n' + block
harmless = '\n-- A reminder box: float it.\no.window({ class = "^org\\\\.example\\\\.mail$" }, { float = true })\n'
override = '\n-- Example Mail wants its own look.\no.window({ class = "^org\\\\.example\\\\.mail$" }, {})\nhl.env("QT_QPA_PLATFORMTHEME", "kde")\n'
plugins = {5: {'qt5ct', 'qt6ct'}, 6: {'qt6ct', 'qt5ct'}}

# Only another program's lines after a whole block count; a damaged block does not.
assert qt.foreign_lines(base + harmless) == harmless
assert qt.foreign_lines(base) is None
assert qt.foreign_lines(base.replace('qt6ct', 'other') + harmless) is None
assert qt.foreign_lines(base + harmless + block) is None

with patch.object(qt, 'plugins', return_value=plugins), patch.object(qt, 'active', return_value=True):
    # Harmless lines below the block: nothing said, nothing rewritten, the block still counts.
    path.write_text(base + harmless)
    before = path.read_bytes()
    for automatic in (True, False):
        plan = themes.Plan()
        assert qt.prepare(plan, automatic=automatic) == 'qt6ct'
        assert plan.pending == [] and not plan.targets and path.read_bytes() == before

    # The block must change but someone else's lines are below it: asked to move them, never rewritten.
    path.write_text((base + harmless).replace('qt6ct', 'qt5ct'))
    before = path.read_bytes()
    plan = themes.Plan()
    assert qt.prepare(plan, automatic=False) is None and not plan.targets and path.read_bytes() == before
    item, = plan.pending
    assert item['action'] == 'move-lines' and 'for Example Mail (org.example.mail)' in item['reason'], item

    # A line below the block that sets the selector: said plainly, with the app and the value.
    path.write_text(base + override)
    before = path.read_bytes()
    plan = themes.Plan()
    assert qt.prepare(plan, automatic=True) is None and not plan.targets and path.read_bytes() == before
    item, = plan.pending
    assert item['action'] == 'qt-overridden' and len(item['notice']) == 64
    reason = item['reason']
    assert 'Your Qt theme is being overridden' in reason and 'for Example Mail (org.example.mail)' in reason, reason
    assert 'QT_QPA_PLATFORMTHEME to “kde”' in reason and 'hyprland.lua' in reason and 'Remove that line' in reason

    # "Got it" hides it until those lines change.
    assert controller._main(['dismiss-notice', item['notice']]) == 0
    plan = themes.Plan()
    assert qt.prepare(plan, automatic=True) is None and plan.pending == []
    path.write_text(base + override + '-- again\n')
    plan = themes.Plan()
    qt.prepare(plan, automatic=True)
    assert [p['action'] for p in plan.pending] == ['qt-overridden'] and plan.pending[0]['notice'] != item['notice']

# What is shown of someone else's line is printable and short; a fingerprint that isn't one is refused.
reason, _ = qt.override_notice('\nhl.env("QT_QPA_PLATFORMTHEME", "\x1b[31m' + 'x' * 500 + '")\n', None)
assert '\x1b' not in reason and '…' in reason and len(reason) < 800
assert qt.override_notice('\no.window({ class = "^unknown\\\\.app$" }, {})\n', None) is None
assert controller._main(['dismiss-notice', 'not-a-fingerprint']) == 1
assert seen_notices.seen() >= {item['notice']}
print('qt foreign lines: ok')
