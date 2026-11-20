# Look & Feel handoff: 0.3.7, themed screensaver diagnosis and release

Date: 2026-11-20 (America/Phoenix).

## Authority and publication

Repository: `/home/si/Projects/Omarchy_Plugins/Look_and_Feel`, branch `main`.
Installed plugin: `/home/si/.config/omarchy/plugins/si.omarchy-look-and-feel`,
a symlink to this repository. Remote: `https://github.com/conree/Omarchy_Look_and_Feel.git`.

After confirming the screensaver worked live, the owner asked for this handoff,
a commit, a push, and a Marketplace revision. Both the GitHub release and the
Marketplace request must have a "New in this Release" section. The parent
release is `v0.3.6`. Six commits were already on main after that tag: the
November 14 security fix (`c951632`) and the MailCraft adapter series
(`3f6f618`..`72196ee`). This release adds the themed screensaver, which was
still uncommitted, and the 0.3.7 version bump. The release revision is
`23b58776fd37247a0b19bd3da73c0d41709a8cc2`, identified by the annotated tag:

```sh
git rev-parse 'v0.3.7^{commit}'
```

(This handoff was changed in later commits, so `git log -- <this file>` does not
find the release.)

## Session problem and diagnosis

The owner left the machine idle for 15 minutes and the plugin's screensaver
(On, Matrix, 10 minutes) did not start.

- **Cause:** Omarchy's Stay Awake indicator was on. The file
  `~/.local/state/omarchy/indicators/stay-awake` had existed since 05:33:17.
  Omarchy's idle service logged `stay-awake: enabled state-file` and
  `idle-cycle-cancel: stay-awake`. `screensaver/launch idle` exits before
  opening any window when that file exists. This is intended and documented
  ("Stay Awake pauses it").
- **Evidence:** A `bash -x` trace of the real launcher in idle mode exited at
  the `[[ -f …/indicators/stay-awake ]]` check. The trace has to run from a
  script file. When the command line itself contains `org.omarchy.screensaver`,
  the launcher's `pgrep -f '[o]rg.omarchy.screensaver'` matches the calling
  shell and exits early, which gives a false "already running" result.
- **Unknown:** what turned Stay Awake on. It came on while the screen was
  locked, and nothing in the logs or key bindings identifies the source.
- **Settings were correct:** `~/.config/omarchy-look-and-feel/screensaver.json`
  = `{"effect":"matrix","enabled":true,"holdsOmarchyToggle":true,"idleSeconds":600}`,
  and Omarchy's `toggles/screensaver-off` was held by the plugin.
  `hypridle.conf`'s old Matrix listener was retired at 04:40 (backup:
  `~/.config/hypr/hypridle.conf.before-look-and-feel-screensaver`).
- **Resolution:** the owner turned Stay Awake off and confirmed the screensaver
  started after the idle time. No code change was needed for the miss.
- **Gap:** the launcher doesn't log anything, so there is no record of the
  plugin's IdleMonitor firing during the failed 15 minutes. A launch log line
  would make the next diagnosis faster. Not done; not requested.

## Release contents (0.3.7)

- Themed screensaver: `screensaver.py`, `screensaver/launch`,
  `screensaver/render`, `tests/check_screensaver.py`, plus wiring in
  `BarWidget.qml` (settings FileView, IdleMonitor via Variants, Preview) and
  `Panel.qml` (Appearance > Screensaver), and `controller.py` subcommands
  `set-screensaver on|off <seconds> <effect>` and `screensaver-status`. README
  section "Screensaver".
- MailCraft appearance-file adapter (already committed).
- Marketplace security-review fixes from 14 November (already committed; see
  [/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-11-14_SECURITY_REVIEW.md](/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-11-14_SECURITY_REVIEW.md)).
- Version 0.3.7 in `manifest.json`, the panel label, README ("New in this
  Release (0.3.7)"), `SOURCE_OF_TRUTH.md`, `PROJECT_STATUS.md`,
  `RELEASE_VALIDATION.md` and `RELEASE_NOTES_0.3.7.md`.

Excluded unrelated working-tree files, as in earlier releases:
`APPLICATION_SUPPORT_MATRIX.html`, `APPLY_TRANSACTION.html`,
`Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-10-29_1401.md`, the October 30
competitive-review handoff, the November 4 Flea-system-font handoff, the
`docs/*.eml` Marketplace email, and the owner's cleaned terminal-paste note
`docs/Two commits are still only on your machine … (498caf6).md` (a session
transcript; its "two commits" count is out of date).

## Marketplace update

Listing: `https://plugins.omarchy.org/plugin.html?id=si.omarchy-look-and-feel`.
Procedure, the same as 0.3.6: open the Plugin verification issue form in
`omacom/omarchy-plugin-marketplace`, choose **Verify and publish a newer
upstream commit**, and give the plugin ID `si.omarchy-look-and-feel`, the
repository `https://github.com/conree/Omarchy_Look_and_Feel`, and the full
40-character release commit. Then post the release body ("New in this
Release") as a context comment. The v0.3.7 GitHub release body is
`RELEASE_NOTES_0.3.7.md`.

The 0.3.6 request, issue #14718, is still open. It was blocked by maintainer
HANCORE-linux on 13 November (clipboard denial of service, unbounded process
collectors). The 14 November fixes address that review and ship in 0.3.7, so
the new request should point the maintainer to #14718 and say which findings
were fixed.

Don't claim publication until the bot reports `Updated and verified` and the
listing shows v0.3.7. A write-authorized maintainer must apply
`approved-and-verified`. Expect `security-review-required` again for the same
documented `sudo`/`pkexec`/pacman capabilities. The screensaver adds no
privileged operation.

Filed 2026-11-20: https://github.com/omacom/omarchy-plugin-marketplace/issues/15457
(target `23b58776fd37247a0b19bd3da73c0d41709a8cc2`, tag `v0.3.7`), with the
"New in this Release" comment. GitHub release:
https://github.com/conree/Omarchy_Look_and_Feel/releases/tag/v0.3.7. This
record and everything after it are held back from the push until the Marketplace
approves (bot reports `Updated and verified`), so that remote HEAD stays at the
target meanwhile. Owner's choice, 2026-11-20.

Status at end of session (2026-11-20):

- The bot validated `23b5877`: source, plugin ID and Quattro compatibility passed.
  The security baseline reported `review-required` for the same README
  `sudo pacman`/`sudo install` lines, `boot_unlock.py`'s `pkexec` check, and the
  pacman wording in `font_application_inventory.py`. Nothing new.
- The owner asked for a maintainer review request. It was posted, tagging
  HANCORE-linux and listing how 0.3.7 fixes the 13 November findings:
  https://github.com/omacom/omarchy-plugin-marketplace/issues/15457#issuecomment-7042248391
- Not yet approved or published.

## Unpushed local commits

`main` has no upstream configured. These commits are local only, held back so
that the remote HEAD stays at the Marketplace target `23b5877` until approval:

- `b0f9492` Handoff: record v0.3.7 Marketplace request #15457
- `498caf6` Tests: repair appearance-result and icon-panel fixtures
- the commit that contains this end-of-session update
- `81e0559` MailCraft adapter: recognise OmaClient (`io.github.conree.omaclient.desktop`)
  and write the interface font on a font Apply (before, only a theme Apply
  wrote it). Regression in `tests/check_fontconfig_policy.py` fails without it;
  independent review in two rounds. Not in v0.3.7; candidate for 0.3.8.
- the commit recording this list
- the commit with the end-of-day handoff corrections (cross-reference to the
  OmaClient handoff, release-identification command, this list)

A dry run of `git -C ~/Projects/Omarchy_Plugins/Look_and_Feel push` showed it
pushes all of them to `origin/main` and sets the upstream. Run it only after the
bot reports `Updated and verified`. The owner runs it themselves.

The installed plugin (`~/.config/omarchy/plugins/si.omarchy-look-and-feel`) is a
symlink to this repository, so these commits are already what this machine runs
(a shell reload may be needed). Pushing only publishes them for other users.

## Test fixture repair (after the tag)

- `check_appearance_result.js` ended its slice of `finishAppearanceAction` at
  `\n  Process {`. `c951632` renamed that to `BoundedProcess {`, so the slice ran
  to the end of the file and failed to parse. It now ends at the next top-level
  member (two-space indent). The completion-order checks run again.
- `check_icon_panel.js` lacked `appearanceActionStatuses`, which
  `applyAllSelectedSettings` reads since the background-first change (v0.3.5).
  The fixture now supplies a present-wallpaper status.
- `Panel.qml` is unchanged; both tests pass. A mutation check on a scratch copy
  confirmed each still fails under seeded faults: completion before both streams
  finish, malformed success accepted, the Icons step dropped, and Background
  always moved first. 43 of 44 programs pass; `check_wayland_clipboard.py`
  needs a live session (`--runtime-dir`) and was not rerun.
- The `v0.3.7` tag and the GitHub release predate this repair, so the release
  notes still describe the two fixtures as failing. That is accurate for the
  tagged revision.

## Independent review findings not acted on

- The default **Start after** (600 s) is longer than Omarchy's default idle
  lock (300 s), so on a default system the screensaver never starts until one
  of them is changed. This is documented in the README and release notes. The
  default was not changed, pending the owner's decision.
- Cosmetic caption size and width changes in `Panel.qml` ship with the
  screensaver work and are not listed in the release notes.
- Changing a screensaver setting while it is On re-creates Omarchy's
  `screensaver-off` flag if the user removed it.

## Next steps

1. Watch #15457 for the maintainer's review and answer any findings there.
   When the bot reports `Updated and verified`, confirm the listing shows
   v0.3.7, then push the local commits (see above).
2. Close #14718 as superseded once the maintainer agrees, or when the owner
   decides. It was not closed in this session.
3. Decide whether the screensaver's default **Start after** should be shorter
   than Omarchy's 5-minute idle lock (see review findings above).
4. Optional: add a single log line to `screensaver/launch` for each early exit
   (Stay Awake, locked, already running).

Related project handoff (OmaClient, same day; why the adapter commit exists):
[/home/si/Projects/Email_Client/00_Project_Admin/Handoffs/MAILCRAFT_HANDOFF_2026-11-20_MERGE_WORDING_AND_OUTLOOK_PLAN.md](/home/si/Projects/Email_Client/00_Project_Admin/Handoffs/MAILCRAFT_HANDOFF_2026-11-20_MERGE_WORDING_AND_OUTLOOK_PLAN.md).
`81e0559` is already live here through the symlink. Before the old MailCraft
menu entry is removed, confirm a theme or font Apply still updates
`~/.config/mailcraft/appearance.json` with only the OmaClient entry present.

Previous release context:
[/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-11-11_V0.3.6.md](/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-11-11_V0.3.6.md).
