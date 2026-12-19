"""Lines another program adds below the Qt block: said once, plainly, never rewritten."""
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
block = ('\n-- Look and Feel Qt integration BEGIN\n-- Applied in session: test-session\n'
         'hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")\n-- Look and Feel Qt integration END\n')
base = 'require("default.hypr.omarchy")\n' + block
added = '\n-- A reminder box: float it.\no.window({ class = "^org\\\\.example\\\\.mail$" }, { float = true })\n'
apps = Path(os.environ['XDG_DATA_HOME']) / 'applications'
apps.mkdir(parents=True)
(apps / 'org.example.mail.desktop').write_text('[Desktop Entry]\nType=Application\nName=Example Mail\nExec=true\n')
path.write_text(base + added)
plugins = {5: {'qt5ct', 'qt6ct'}, 6: {'qt6ct', 'qt5ct'}}

# Only another program's lines after a whole block count; a damaged block does not.
assert qt.foreign_lines(base + added) == added
assert qt.foreign_lines(base) is None
assert qt.foreign_lines(base.replace('qt6ct', 'other') + added) is None
assert qt.foreign_lines(base + added + block) is None

with patch.object(qt, 'plugins', return_value=plugins):
    # Said plainly: when, where, what was added; nothing rewritten.
    before = path.read_bytes()
    plan = themes.Plan()
    assert qt.prepare(plan, automatic=False) is None
    assert not plan.targets and path.read_bytes() == before
    item, = plan.pending
    assert item['action'] == 'foreign-lines' and len(item['notice']) == 64
    reason = item['reason']
    assert 'hyprland.lua' in reason and 'A reminder box' in reason
    assert 'for Example Mail (org.example.mail)' in reason, reason
    assert '(and 1 more line)' in reason and 'nothing you need to do' in reason

    # The background check says the same, until "Got it".
    plan = themes.Plan()
    qt.prepare(plan, automatic=True)
    assert plan.pending == [item]
    assert controller._main(['dismiss-notice', item['notice']]) == 0
    plan = themes.Plan()
    assert qt.prepare(plan, automatic=True) is None and plan.pending == [] and not plan.targets

    # Changed again: said again, once.
    path.write_text(base + added + 'o.window({ class = "y" }, { float = true })\n')
    plan = themes.Plan()
    qt.prepare(plan, automatic=False)
    assert [p['action'] for p in plan.pending] == ['foreign-lines'] and plan.pending[0]['notice'] != item['notice']

# A shown line is printable and short; a fingerprint that isn't one is refused.
long = '\n' + '\x1b[31m' + 'x' * 500 + '\n'
reason, _ = qt.foreign_notice(long, None)
assert '\x1b' not in reason and '…' in reason and len(reason) < 400
assert controller._main(['dismiss-notice', 'not-a-fingerprint']) == 1
assert seen_notices.seen() >= {item['notice']}
# A class no launcher has is named as it is.
reason, _ = qt.foreign_notice('\no.window({ class = "^unknown\\\\.app$" }, {})\n', None)
assert 'for unknown.app was added' in reason, reason
print('qt foreign lines: ok')
