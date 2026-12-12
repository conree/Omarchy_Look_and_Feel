# Look & Feel handoff — 12 December 2026 (afternoon): qt612-unqualified-color fix

Follows `OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-12-12_V0.3.8_IDLE_LOCK.md` (same day, morning). This
machine's own idle settings changed again in this session; they are recorded in the system handoff
`/home/si/Documents/Hand-off_Documents/HANDOFF_2026-12-12_FLEA_TRASH_GREYCARD_IDLE_LOCK.md`
(section 4, update dated 12 December afternoon).

## RESUME HERE

- **Committed locally, not pushed:** `f8a67e3` "Panel: qualify Color as Commons.Color for Qt 6.12
  (marketplace qt612-unqualified-color)". `main` is 1 ahead of `origin/main`.
- **Marketplace #18019** still targets v0.3.8 (`d0eb83c`) and is waiting for HANCORE-linux or a
  maintainer's `approved-and-verified`. Owner decision: leave it alone for now. The fix only reaches
  the marketplace through a 0.3.9 release and a new or updated verify request.
- **Next:** when the owner wants it shipped — version bump to 0.3.9 (manifest, Panel caption, README),
  release notes, push, tag, GitHub release, verify request. None of that is started.

## The warning

The #18019 update validation reported `qt612-unqualified-color` (informational, non-blocking).
The marketplace's static check (`site/assets/js/compat-check.js` in
`omacom/omarchy-plugin-marketplace`) flags a bare `Color.<palette key>` in QML, because Qt 6.12
(Omarchy 4.5/4.6+) has its own `QtQuick.Color` type that can shadow it. Its advice: add
`import qs.Commons as Commons` and use `Commons.Color.*`.

## The fix (`Panel.qml` only)

- Added `import qs.Commons as Commons` under the existing `import qs.Commons` (the same pair
  Omarchy's own `/usr/share/omarchy/shell/startup-cover.qml` uses).
- Changed the five bare references: `Color.popups.text`, `Color.popups.background` (lines 18–19) and
  `Color.accent` ×3 (lines 178–180) to `Commons.Color.…`. No other file had a bare reference.

## Verification

- **The check's rule:** its regex, reimplemented in Python from the published source, flags the old
  `Panel.qml` at line 18 and nothing in any tracked QML file after the change. Running the
  marketplace's own JavaScript locally was not permitted, so this is a copy of the rule, not their tool.
- `omarchy agent look plugin` rendered the bar widget with no QML errors.
- Tests passing: `tests/check_panel_keyboard.py`, `tests/check_panel_design.js`,
  `tests/check_icon_panel.js`. These use stand-in colours, so they do not prove `Commons.Color`
  resolves in the real shell. The full 45-program suite was not rerun.
- **Live:** the installed plugin (`~/.config/omarchy/plugins/si.omarchy-look-and-feel`) is a symlink to
  this repository, so the running shell had the change. **Owner opened the panel: "The plugin looks
  fine."** The main shell log showed no QML errors from the plugin afterwards.

## Idle settings on this machine (for context)

Earlier in the session Claude set `idle.lock` to `0` to get a 15-minute screensaver showing, without
having read the morning handoff. That repeated the configuration HANCORE-linux flagged as unsafe.
It was found while reading this repository and corrected the same afternoon: `idle.lock` is now
**1200** (20 minutes) with the screensaver's Start after at **900** (15 minutes), owner's choice. Not
watched through a full idle cycle.

## Open, not decided (unchanged from the morning handoff)

- The plugin's default Start after (600 s) is longer than Omarchy's default idle lock (300 s), so with
  default settings the screensaver never shows before the lock. Changing the default is a candidate;
  the owner has not decided.
- `RELEASE_NOTES_0.3.7.md` still contains the withdrawn `idle.lock = 0` advice (left as history).
