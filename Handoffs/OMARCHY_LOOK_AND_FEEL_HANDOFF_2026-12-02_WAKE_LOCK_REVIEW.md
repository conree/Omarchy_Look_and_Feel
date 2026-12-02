# Look & Feel handoff: screensaver wake-lock review finding (#14718)

Date: 2026-12-02 (America/Phoenix).

Previous handoff:
[/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-11-20_V0.3.7.md](/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-11-20_V0.3.7.md).
Its "Unpushed local commits" section is out of date: `origin/main` was already
at `e97e40c` when this session started, and `main` now tracks `origin/main`.

## What prompted this

Maintainer HANCORE-linux commented on Marketplace issue #14718 on 2026-12-02.
At `e97e40ca83584d925b01c60b36be54345cf0a840` the earlier clipboard and helper
findings are accepted as addressed. One approval prerequisite remained:
`screensaver/render` waited for lock-status and lock-command subprocesses while
holding the shared wake lock, with no limit on a subprocess that never returns,
so a stalled shell IPC call could strand every renderer on wake.

## Fix

Commit `383aa29ff60bd66f5bf62514f8041c16a0c95018`, pushed to `origin/main`
(confirmed with `git ls-remote`). It changes `screensaver/render` and adds
`tests/check_screensaver_wake.py`.

- Every wake-path subprocess runs under `timeout`: lock status 4 s (SIGKILL to
  the process group), `omarchy-shell lock lock` 5 s, `omarchy-system-lock` 10 s,
  cursor restore 2 s each; the last three with `--kill-after=1s`.
- The wake-lock wait is `flock -w 10`. On a terminal, a renderer that cannot get
  the lock stays up and retries on the next wake.
- Fail-closed is kept: a timeout, non-zero exit or missing command reads as
  "not secure". In idle mode the screensavers close only after lock status
  reported `secure == true`.
- Stricter than before: a renderer whose terminal is gone and whose lock is
  never confirmed now exits alone (status 1). Before, it closed every monitor's
  screensaver after its fallback deadline.
- Child commands and `ttfx` no longer inherit the wake-lock descriptor
  (`9>&-`). Found during testing: a child left over from a timed-out call kept
  the lock held after its renderer closed and stranded the other renderer.

## Verification

- `tests/check_screensaver_wake.py` (about 60 s) runs the real script against
  stand-in `omarchy-shell`, `omarchy-system-lock`, `hyprctl`, `pkill`, `pgrep`
  and `ttfx`. The stand-in shell never returns and ignores SIGTERM. Cases: two
  renderers on terminals, one without a terminal, and one facing a wake lock
  that is never released. It passes on `383aa29`, and fails on the previous
  script and on a copy with the lock wait unbounded.
- `tests/check_screensaver.py` passes. The rest of the suite was not rerun.
- Independent review by a separate agent found no path that blocks forever or
  closes without a confirmed lock. Its two low-severity findings (a "Killed"
  notice drawn on the screensaver; a 2 s status limit tighter than
  `omarchy-shell`'s own) were fixed afterwards and retested, but not re-reviewed.
- Live, by the owner, on two monitors: idle start, wake and lock all work.

Gaps:

- No test case where lock status keeps answering "not secure" promptly for a
  renderer without a terminal; that branch is covered only through the stalled
  variant.
- The main loop's wake detection (`hyprctl activewindow`, `hyprctl cursorpos`,
  `pgrep`, the `python3` args call) is still not time-limited. It runs without
  the wake lock held and was outside the cited lines.

## Marketplace status

- Reply posted on #14718, naming `383aa29`:
  https://github.com/omacom/omarchy-plugin-marketplace/issues/14718#issuecomment-7348721604
  A first attempt by email reply collapsed the lists, showed the Markdown
  unrendered, and appended the quoted notification with its
  notification/unsubscribe token links. That comment was deleted, with its edit
  history, and the clean text posted as a new comment.
- #14718 (0.3.6 request) and #15457 (0.3.7 request, target `23b5877`) are both
  open with labels `validated`, `security-review-required`, `plugin-update`.
  Neither is approved or published.
- `383aa29` is after the `v0.3.7` tag; `manifest.json` still says 0.3.7. Which
  commit the Marketplace will verify (and whether a new tag or request is
  needed) is the maintainer's and owner's call; not decided in this session.

## Owner instruction for GitHub work

Stated by the owner on 2026-12-02, after the email-reply problem above: they are
not familiar with GitHub's web interface, and instructions must be explicit and
correct.

- Offer to carry out GitHub actions (comment, edit, delete, issue form) directly
  and wait for a yes, rather than handing them over as manual steps.
- Do not suggest replying to a GitHub notification by email for formatted text.
- If the owner must act on a page: one link, numbered steps, the exact label and
  position of each control, the expected result, and what not to click. Give
  only steps that have been verified for the case at hand; say so beforehand if
  a step is unverified.
- After posting or editing on GitHub, check the rendered result, not only the
  stored text.

## Next steps

1. Watch #14718 for HANCORE-linux's answer to the reply.
2. If the maintainer wants the fix in a published revision, decide with the
   owner whether to cut 0.3.8 (it would also carry `81e0559`, the OmaClient
   adapter change) and file or update the Marketplace request with that commit.
3. Do not claim publication until the bot reports `Updated and verified` and
   the listing shows the new version.
4. Optional, not requested: time-limit the main loop's Hyprland polls.
