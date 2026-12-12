# Look & Feel 0.3.8 — Screensaver and lock fixes, Chrome webpage fonts, OmaClient

## New in this Release

- **Keep Omarchy's idle lock on.** The advice in the 0.3.7 notes and README to
  set Omarchy's `idle.lock` to `0` is withdrawn. Omarchy's own idle lock still
  locks the screen at its own time if a screensaver window closes before the
  lock requested on wake is confirmed, so keep it on and choose a **Start
  after** time shorter than it to see the screensaver first (1 or 2 minutes
  with the default 5-minute lock). This answers the 2 December Marketplace
  review in omacom/omarchy-plugin-marketplace#14718.
- **Screensaver wake is bounded.** Every call made while waking (lock status,
  the lock request, `omarchy-system-lock`, the cursor restore) runs under a
  time limit, and the shared wake-lock wait is limited to 10 seconds. A call
  that times out counts as "not secure", so in idle mode the screensavers still
  close only after the lock is confirmed. A renderer whose terminal is gone and
  whose lock is never confirmed now exits alone instead of closing every
  monitor's screensaver. Child commands no longer inherit the wake lock.
- **Screensaver works after Omarchy removed its terminal screensaver.** The
  plugin now ships the Alacritty, Ghostty and foot screensaver settings it used
  from Omarchy, and starts each terminal floating and fullscreen. Before this,
  Ghostty opened a "Configuration Errors" window and the screensaver showed as
  a small tiled square.
- **Google Chrome webpage fonts** are managed like Brave's: the same
  closed-browser write, stale-lock diagnosis, profile check, journal and Undo.
  Automatic repair still never writes a browser profile.
- **OmaClient** (a MailCraft-based client) is recognised by the MailCraft
  adapter, and a font Apply now writes the interface font to the appearance
  file straight away instead of waiting for the next theme Apply.
- **Boot unlock follows Omarchy 4.6's splash.** With `omarchy-splash` active,
  the artwork controls are hidden and Omarchy's splash colour step runs after
  each theme Apply, only through its passwordless sudoers rule. A failed write
  becomes a review item.
- **Smaller fixes.** A generic-font preference saved under any of the font's
  family names (for example "Montserrat Medium") is no longer reported as
  needing attention. Automatic mode says it needs a town chosen in Omarchy's
  Weather settings, and a missing location gets its own message.

## Updating

Update the plugin and restart the Omarchy shell. If you set `idle.lock` to `0`
for an earlier version, set it back (Omarchy's default is 300 seconds) and pick
a shorter **Start after** time for the screensaver.

## Verification

44 of 45 test programs in `tests/` pass on the release working tree, including
`check_screensaver.py`, `check_screensaver_wake.py`, `check_browser_fonts.py`,
`check_mailcraft_adapter.py`, `check_generic_fonts.py` and `check_boot_unlock.py`.
The one not run is `check_wayland_clipboard.py`, a live-session harness that
needs `--runtime-dir`, as in 0.3.7.

Live checks recorded with the changes: a screensaver preview covered both
monitors with no error window; the wake-path change was checked on two monitors
(idle start, wake, lock). No live test is recorded for Chrome's webpage fonts (covered by
`check_browser_fonts.py` for Chrome, Brave and both together) and the Omarchy
4.6 splash colour step. The idle-lock change is documentation only. See
[RELEASE_VALIDATION.md](RELEASE_VALIDATION.md).
