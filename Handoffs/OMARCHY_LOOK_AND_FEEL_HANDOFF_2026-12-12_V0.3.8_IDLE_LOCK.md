# Look & Feel handoff — 12 December 2026: v0.3.8, idle-lock review answer

Follows `OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-12-06_GENERIC_FONT_CHECK.md` and
`OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-12-02_WAKE_LOCK_REVIEW.md`. This machine's own settings changed
in the same session; see
`/home/si/Documents/Hand-off_Documents/HANDOFF_2026-12-12_FLEA_TRASH_GREYCARD_IDLE_LOCK.md`.

## RESUME HERE

- **Released:** v0.3.8, commit `d0eb83c` on `main`, with the `v0.3.8` tag and GitHub release, all
  pushed: https://github.com/conree/Omarchy_Look_and_Feel/releases/tag/v0.3.8
- **Marketplace request #18019** targets `d0eb83c`:
  https://github.com/omacom/omarchy-plugin-marketplace/issues/18019
  - The automated update validation passed. It also shows an informational, non-blocking
    warning, `qt612-unqualified-color`.
  - The security baseline asks for manual review of the documented `sudo`/`pkexec` items, the
    same as for 0.3.7.
  - The reply to HANCORE-linux is posted there.
- **Next:** watch #18019 for HANCORE-linux's answer or a maintainer's `approved-and-verified`.
  Nothing else is waiting.

## What happened

- **The review that was missed.** On 2 December, HANCORE-linux confirmed the bounded wake-lock fix
  on #14718 (0.3.6 request). In the same comment they raised a new finding: the README told users
  to set Omarchy's `idle.lock` to `0`. With no native idle lock, a screensaver terminal that closes
  before the lock requested on wake is confirmed leaves the desktop unlocked. The 2 December reply
  covered only the wake-lock fix, and #14718 was closed on 12 December "after seven days without a
  response".
- **Fix (documentation only).** Nothing in the plugin ever writes `idle.lock`. The README
  Screensaver bullet now says to keep Omarchy's idle lock on, because it still locks the screen at
  its own time. To see the screensaver first, choose a shorter Start after: 1 or 2 minutes with the
  default 5-minute lock. It also notes that the plugin's own default Start after, 10 minutes, is
  longer than that lock. `RELEASE_NOTES_0.3.8.md` withdraws the 0.3.7 advice.
- **Release.** 0.3.8 also ships everything on `main` since v0.3.7:
  - `383aa29` bounded wake path
  - `5325174` the screensaver's own terminal settings
  - `74bd747` Chrome webpage fonts
  - `81e0559` OmaClient in the MailCraft adapter
  - `4d8518d` Omarchy 4.6 splash
  - `37a179c` generic-font family names
  - `dbd8215` Automatic-mode location message

  The version is 0.3.8 in `manifest.json`, the Panel.qml caption and the README. `PROJECT_STATUS.md`
  and `RELEASE_VALIDATION.md` are updated.
- **Marketplace.** #18019 was filed with your reply to HANCORE-linux. #15457 (the 0.3.7 request,
  target `23b5877`) got a comment saying 0.3.8 replaces it, and was closed as not planned.

## Verification

- 44 of 45 programs in `tests/` pass on the release tree. Not run: `check_wayland_clipboard.py`,
  the live-session harness that needs `--runtime-dir`, as in 0.3.7.
- An independent read-only reviewer checked the README change against `screensaver/launch`,
  `screensaver/render`, `screensaver.py`, `BarWidget.qml` and Omarchy's idle service. It confirmed
  that no plugin code writes `idle.lock`. Its wording corrections were applied before the commit.
- **Owner confirmed live** with `idle.lock` 300 and Start after 120 s: the screensaver started,
  waking showed the lock, and the password brought the session back.
- No live test is recorded for Chrome's webpage fonts or the Omarchy 4.6 splash colour step.
  The release notes say so.
- Every GitHub post was checked as rendered HTML.

## Open, not decided

- The plugin's default Start after (600 s, `screensaver.py` DEFAULTS) is longer than Omarchy's
  default idle lock (300 s). With default settings, the screensaver never shows before the lock.
  Changing the default to 120 s is a candidate change; the owner has not decided.
- The published `RELEASE_NOTES_0.3.7.md` still contains the old advice. The 0.3.8 notes withdraw
  it, and the 0.3.7 file was left as history.
