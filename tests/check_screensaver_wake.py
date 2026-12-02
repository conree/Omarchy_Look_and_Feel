"""Screensaver wake path with a stalled shell: bounded, and closed only when locked.

Runs the real screensaver/render against stand-in commands. While the stand-in
omarchy-shell and omarchy-system-lock never return (and ignore SIGTERM):
  - two renderers on terminals stay up, never close the screensaver, and are
    responsive again afterwards: once the lock reports secure, a new wake
    closes both;
  - a renderer without a terminal gives up in bounded time without closing the
    other monitors' screensavers.
With a working shell but a wake lock that is never released, a renderer without
a terminal still locks and closes instead of waiting forever.
Takes about a minute. An optional argument names another render script to test.
"""
from pathlib import Path
import fcntl, os, pty, signal, subprocess, sys, tempfile, time

SOURCE = Path(__file__).resolve().parents[1]
RENDER = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else SOURCE / 'screensaver/render'

STALL = '[[ -e $STUB/stall ]] && { trap "" TERM; while :; do sleep 1; done; }\n'
STUBS = {
    'omarchy-shell': 'echo "shell $*" >>"$STUB/calls"\n' + STALL +
                     '[[ "$1 $2" == "lock status" ]] || exit 0\n'
                     'if [[ -e $STUB/secure ]]; then echo \'{"secure":true}\'; else echo \'{"secure":false}\'; fi\n',
    'omarchy-system-lock': 'echo "system-lock" >>"$STUB/calls"\n' + STALL,
    'hyprctl': 'case $1 in activewindow) echo \'{"class":"org.omarchy.screensaver"}\';; '
               'cursorpos) echo \'{"x":1,"y":1}\';; esac\n',
    'pkill': 'echo "pkill $*" >>"$STUB/calls"\n',
    'pgrep': 'exit 0\n',
    'ttfx': 'exec sleep 600\n',
}


def world(root, name):
    stub = Path(root, name)
    (stub / 'bin').mkdir(parents=True)
    for command, body in STUBS.items():
        path = stub / 'bin' / command
        path.write_text('#!/bin/bash\n' + body)
        path.chmod(0o755)
    (stub / 'stall').touch()
    env = dict(os.environ, STUB=str(stub), XDG_RUNTIME_DIR=str(stub), HOME=str(stub),
               PATH=f"{stub / 'bin'}:{os.environ['PATH']}")
    return stub, env


def calls(stub):
    path = stub / 'calls'
    return path.read_text().splitlines() if path.exists() else []


def closed(stub):
    return any('rg.omarchy.screensaver' in line for line in calls(stub))


def wait_all(processes, seconds):
    deadline = time.monotonic() + seconds
    while time.monotonic() < deadline and any(p.poll() is None for p in processes):
        time.sleep(0.2)
    return all(p.poll() is not None for p in processes)


started = []
with tempfile.TemporaryDirectory(prefix='laf-wake-') as root:
    try:
        # Two monitors' renderers, each on its own terminal.
        stub, env = world(root, 'terminals')
        masters, renderers = [], []
        for _ in range(2):
            master, slave = pty.openpty()
            renderers.append(subprocess.Popen([str(RENDER), 'idle'], stdin=slave, stdout=slave, stderr=slave,
                                              env=env, start_new_session=True))
            os.close(slave)
            masters.append(master)
        # One renderer whose terminal is gone.
        lone_stub, lone_env = world(root, 'no-terminal')
        lone_start = time.monotonic()
        lone = subprocess.Popen([str(RENDER), 'idle'], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                                stderr=subprocess.DEVNULL, env=lone_env, start_new_session=True)
        # A healthy, secure shell, but the wake lock is held and never released.
        held_stub, held_env = world(root, 'held-lock')
        (held_stub / 'stall').unlink()
        (held_stub / 'secure').touch()
        holder = open(held_stub / 'omarchy-look-and-feel-screensaver-wake.lock', 'w')
        fcntl.flock(holder, fcntl.LOCK_EX)
        held = subprocess.Popen([str(RENDER), 'idle'], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                                stderr=subprocess.DEVNULL, env=held_env, start_new_session=True)
        started = renderers + [lone, held]

        time.sleep(3)  # renderers reach their input loop
        for master in masters:
            os.write(master, b'x')  # wake both while the shell is stalled
        time.sleep(30)  # longer than one renderer's whole bounded attempt
        assert held.poll() == 0 and closed(held_stub), ('lock wait is not bounded', held.poll(), calls(held_stub))
        assert all(p.poll() is None for p in renderers), 'a renderer left while the lock was unconfirmed'
        assert not closed(stub), calls(stub)
        assert 'shell lock lock' in calls(stub), calls(stub)

        # The shell recovers and the lock is secure: the next wake closes both.
        (stub / 'stall').unlink()
        (stub / 'secure').touch()
        for master in masters:
            os.write(master, b'x')
        assert wait_all(renderers, 20), 'renderers stayed stuck after the shell recovered'
        assert [p.returncode for p in renderers] == [0, 0], [p.returncode for p in renderers]
        assert closed(stub) and 'system-lock' in calls(stub), calls(stub)

        # Without a terminal: bounded exit, lock never confirmed, others left up.
        assert wait_all([lone], 120 - (time.monotonic() - lone_start)), 'renderer without a terminal never gave up'
        assert lone.returncode == 1, lone.returncode
        assert not closed(lone_stub), calls(lone_stub)
        assert 'system-lock' in calls(lone_stub), calls(lone_stub)
        lone_seconds = time.monotonic() - lone_start
    finally:
        for process in started:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        subprocess.run(['pkill', '-KILL', '-f', root], check=False)  # stalled stand-ins in timeout's own groups
print(f'Screensaver wake passed: stalled shell bounded, closed only once secure, '
      f'no-terminal renderer gave up after {lone_seconds:.0f}s without closing the others')
