# Look & Feel handoff: generic-font false alarm fixed; light-theme trial reverted

Date: 2026-12-06 (America/Phoenix).

Previous handoff:
[/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-12-02_WAKE_LOCK_REVIEW.md](/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-12-02_WAKE_LOCK_REVIEW.md).

Version stays 0.3.7: the owner said this change is too small for a new version.

## 1. Fix: "1 action needs attention" false alarm for Generic fonts

Symptom: after choosing Montserrat Medium, the panel reported "1 action needs
attention": Generic fonts, "Fontconfig did not resolve both generic families to
the saved choices." Fontconfig was in fact correct: `fc-match sans-serif`
returned `Montserrat-Medium.ttf`.

Cause: `generic_fonts.status()` compared only `fc-match`'s first family name
(`%{family[0]}`). `Montserrat-Medium.ttf` lists two names, "Montserrat" and
"Montserrat Medium", and the plugin offers every alias as its own choice, so a
saved "Montserrat Medium" never matched "Montserrat". Any font whose weight is
part of a family name was affected; the number of words in the name was not the
cause.

Fix (`generic_fonts.py`): list every family name of the matched font, one per
line, with `fc-match -f '%{[]family{%{family}\n}}'`, and accept the saved name if
it equals any of them, ignoring case. Both generics are still required; the
exception handling is unchanged.

Checked:
- `python3 -B tests/check_generic_fonts.py` passes.
- Live `status()` calls: "Montserrat Medium", "Montserrat" and "montserrat
  medium" pass; Liberation Sans (system) and JetBrainsMono Nerd Font (terminal)
  are still flagged.
- The next live reconciliation (10:47:55) reported no pending applications.
- An independent reviewer agent confirmed the format prints one name per line,
  including names of 3–4 words and names containing a comma, and found no
  defects.
- Gap: the test file still samples families with `%{family[0]}`, so it never
  exercises a font's second name. The fixed case is covered only by the live
  calls above.

## 2. Light-theme trial (all reverted)

The owner tried Dracula Pro Alucard, a green-tinted copy of it, and Catppuccin
Latte. Making the copy readable needed changes to fish, bat, fastfetch and
Ghostty's minimum contrast. The owner then asked for everything to be reverted
and the trial files deleted, because themes should not need per-app changes.
Done and checked: the restored files match their originals byte for byte, and no
trial colour remains in any touched config. The Light theme is
`dracula-pro-alucard` again, mode Automatic, dark theme Sakura Mochi.

Findings and next questions are recorded for later work in
[/home/si/Projects/Omarchy_Plugins/Look_and_Feel/docs/SUBPROJECT_Light_Theme_That_Doesnt_Suck.md](/home/si/Projects/Omarchy_Plugins/Look_and_Feel/docs/SUBPROJECT_Light_Theme_That_Doesnt_Suck.md)
(subproject "Light_Theme_That_Doesn't_Suck", not started).

Plugin limitation found (not fixed): APPLY CHANGES and the 15-second repair
compare theme names only (`appearance_actions.apply_action` returns
`already-current`), so editing a theme's colours under the same name does not
regenerate it.

## 3. Other notes

- Automatic mode needs coordinates in
  `~/.local/state/omarchy/settings/weather.json`. The file was missing, so
  Automatic stopped at the Theme step; the owner set a location in Omarchy's
  Weather panel and Automatic now works. Fixed in `dbd8215`: the Appearance
  caption and README tell users to choose a town in Weather settings, and a
  missing location gets its own error message. Live check of the caption in
  the open panel is left to the owner.
- Chrome: only its frame (GTK mode) follows the theme; page colours are the
  site's own.

## 4. Boot unlock on Omarchy 4.6: splash colours follow the theme

Symptom: after switching back to Dracula Pro Nosferatu, APPLY CHANGES stopped
at the Boot unlock step.

Cause: Omarchy 4.6.0 replaced Plymouth with omarchy-splash (sway and
Quickshell in the initramfs). It has no custom artwork, so the plugin's
Boot unlock artwork can no longer be applied. Its colours come from
`/boot/loader/credentials/omarchy-splash.cred` and
`/var/lib/omarchy/login/colors`, written by `omarchy-theme-set-splash`. The
plugin applies themes with `OMARCHY_THEME_HEADLESS=1`, which skips that step,
so the boot and login screens kept the previous theme's colours.

Fix:
- `boot_unlock.py`: `omarchy_splash_active()` (the splash hook exists and
  sway, seatd-launch and quickshell are installed). When it is true,
  `capability()` reports unavailable with `omarchySplash: True`, and
  `status()` returns early with no Undo or recovery.
- `theme_runtime.py`: `update_splash_colors()` runs `omarchy-theme-set-splash`
  after each theme apply, only when Omarchy's passwordless sudoers rule for
  `omarchy-theme-set-splash-colors` is present (`sudo -n -l` probe), with stdin
  closed and a 60 s timeout. Result: written, unsupported (tool missing or
  user not in wheel), needs-permission or failed. Stored in
  `LAST_REFRESH['splashColors']`.
- `appearance_policy.py`: failed or needs-permission adds a review item,
  "Boot, login and shutdown screens".
- `Panel.qml`: when the splash is active, the artwork examples and Undo are
  hidden and a note (`omarchySplashNotice`) explains the change; help text
  updated. README updated.

Checked:
- Live: `controller.py apply-theme dark catppuccin-latte dracula-pro-nosferatu`
  returned "written". Both colour files hold #17191b, #d2d0cb, #b3a6bc and
  #ff7d6c; no prompt; boot images unchanged; the journal shows the write ran
  without a password.
- `check_boot_unlock.py`, `check_theme_runtime.py`, `check_panel_design.js`
  (31 cases), `check_icon_panel.js` pass; qmllint shows no errors.
- An independent reviewer agent found nothing blocking; its two minor points
  (non-wheel users, ValueError) were fixed.

Not seen: the boot and login screens after a reboot, and the panel note on
screen. Gaps: a failed colour write is retried only on the next APPLY CHANGES;
the tests do not cover `update_splash_colors()` yet.

Backups (previous splash files and changed plugin files, with SHA256SUMS):
`/home/si/.local/state/omarchy-look-and-feel/backups/2026-12-06-splash-colours/`.
