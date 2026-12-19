# Look & Feel handoff — 18 December 2026: v0.3.9, a quieter, clearer Qt check

Follows `OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-12-13_BOOT_RECOVERY_REVIEW.md`. The same session's
MailCraft work is in
`/home/si/Projects/Email_Client/00_Project_Admin/Handoffs/OMACLIENT_HANDOFF_2026-12-18_CLEANROOM_PRS_AND_OMACLIENT_FIRST.md`.

## RESUME HERE

- **Waiting on the marketplace reviewer** for
  https://github.com/omacom/omarchy-plugin-marketplace/issues/18935 (target `bdd039f`, v0.3.9).
  - Update validation passed.
  - The security baseline asks for the usual manual review of the documented `sudo`/`pkexec` items.
    Nothing new was flagged.
  - An "About this release" comment for the reviewer is posted.
- This handoff is committed after `bdd039f`. It changes documentation only; the marketplace target
  stays `bdd039f`.
- The installed plugin is a symlink to this repo, so the desktop already runs 0.3.9.

## Why

- On 18 December the panel showed **"Qt · Needs attention / Qt integration block was edited"**.
- The cause: another Claude session had appended an OmaClient reminder-window rule to the end of
  `~/.config/hypr/hyprland.lua`, below the plugin's Qt block. The plugin's code was untouched. The
  warning text dates from `e65ddb4`, 25 October.
- The owner was rightly upset. The warning named no application and gave no remedy, and it repeated
  every time.
- Their decision: keep the check, but stay silent for harmless lines. Warn only when something
  overrides `QT_QPA_PLATFORMTHEME`, naming the app, and dismiss the warning once seen.
- The OmaClient line stays in `hyprland.lua`, at the owner's word.

## What changed (commits `e10516c`, `42e5384`, `b77990c`; release `bdd039f`)

- **`qt_integration.py`:**
  - `foreign_lines()` finds lines below a valid block.
  - `override_notice()` fires only when those lines mention `QT_QPA_PLATFORMTHEME`. The warning gives
    the date, the app, the value and the line. Its fingerprint is a sha256 of the lines.
  - `blocked_notice()` covers the case where the block itself must change while lines sit below it:
    "move the lines".
  - The app is named by matching each window class against `.desktop` file names and
    `StartupWMClass`, searching `XDG_DATA_HOME` and `XDG_DATA_DIRS` within bounds.
  - Shown lines keep printable characters only and are cut at 120 characters.
  - `hyprland.lua` is never rewritten while lines sit below the block.
- **`seen_notices.py` (new):** keeps the "Got it" fingerprints in
  `$XDG_STATE_HOME/omarchy-look-and-feel/seen-notices.json`: at most 64, written atomically, mode 0600.
- **`controller.py`:** a new action, `dismiss-notice <64 hex characters>`.
- **`application_themes.py`:** `Plan.wait(..., notice=)` carries the fingerprint to the panel.
- **`Panel.qml`:** a **Got it** button, and the titles "Your Qt theme is overridden" and
  "Move the lines, then click APPLY CHANGES". The version caption reads v0.3.9.
- **`tests/check_qt_foreign_lines.py` (new):** covers every case.
- **Release:** version 0.3.9 in `manifest.json`, the panel, the README, `PROJECT_STATUS.md` and
  `RELEASE_VALIDATION.md`, plus `RELEASE_NOTES_0.3.9.md`, used as the GitHub release body.

## Verification

- 45 of 46 test programs pass (39 Python, 6 JS). Not run: `check_wayland_clipboard.py`, which needs
  `--runtime-dir`.
- `qmllint Panel.qml` reports no errors.
- Live, read-only: against the real `hyprland.lua`, `prepare()` returned no pending items and no
  writes.
- The override warning has not been seen live. The test covers it.

## Not done, offered

- Watching other places for a `QT_QPA_PLATFORMTHEME` override: `~/.config/uwsm/env.d/`, `~/.bashrc`
  and app launchers. The owner hasn't asked for this.
