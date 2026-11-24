# Omarchy Look & Feel — competitive review and v0.3.1 handoff

**Session date:** 2026-10-30 (America/Phoenix)  
**Project:** `/home/si/Projects/Omarchy_Plugins/Look_and_Feel`  
**Published release:** [Omarchy Look & Feel v0.3.1](https://github.com/conree/Omarchy_Look_and_Feel/releases/tag/v0.3.1)  
**Release commit:** `eba0133618fc401a1e6c265dfcbcc7454e856623` on `main`; GitHub tag `v0.3.1` points to that commit.

## Purpose and outcome

The user asked whether Claude's comparison of Omarchy Look & Feel with other
Marketplace plugins was persuasive, what it would take to be competitive,
and whether that work was worthwhile. The agreed direction was to improve
usability and presentation while preserving the plugin's GTK/Qt/app-integration
focus, rather than copy a broad window-effects suite. The resulting changes
were published as v0.3.1, with a GitHub Release and change summary.

This handoff distinguishes Claude's comparison from subsequent independent
checks. Claude reported reading the marketplace registry, manifests, READMEs,
GitHub metadata and the user's screenshot; it did not run competitor plugins
or review their implementation. Its first draft was reportedly corrected by
its own independent reviewer. The figures and claims below are historical
reports from that comparison, not newly verified current marketplace data.

## The comparison as reported on 2026-10-30

The six-plugin comparison used the user's Marketplace screenshot and the
following repositories:

| Plugin | Position in the comparison |
| --- | --- |
| [Omarchy Look & Feel](https://github.com/conree/Omarchy_Look_and_Feel) | The user's plugin: shared appearance and separate system/terminal fonts; GTK and Qt integration; app-specific adapters; themes, icons, backgrounds, terminal opacity/blur and boot artwork. |
| [Omarchy Lacquer](https://github.com/Deunnis/omarchy-lacquer) | Closest broad appearance competitor, according to the README: themes and wallpaper, fonts, icons and pointer, windows/effects and motion, shell/bar, screens and boot. Claude reported sunrise/sunset theme switching and extensive Undo/reset support. |
| [Look'n'Feel](https://github.com/meperdev/omarchy-looknfeel) | Primarily Hyprland window appearance: opacity, rounding, gaps, borders, blur, shadows and animation. More complementary to this plugin than a direct replacement for its app integrations. |
| [Look & Feel Studio](https://github.com/bhjhmkpk-commits/bohar.looknfeel_center) | Claude reported window opacity/blur presets, bar transparency, theme tones, wallpaper rotation and terminal font size. Some overlap, but less of the app-integration focus. |
| [Nordsettings](https://github.com/ekrist1/nordsettings) | Window appearance, motion and input settings; Claude reported Undo/Redo and profiles. Primarily complementary in scope. |
| [Omaland](https://github.com/bobby-nicholas/omaland) | Extensive Hyprland configuration across multiple sections. The comparison described it as especially deep on window controls, without the theme/app integration emphasis. |

The comparison found the user's distinguishing pitch in coordinated GTK and Qt
appearance, separate system and terminal fonts, and adapters for supported
applications including Brave, Typora, OnlyOffice and Betterbird. These are
coverage claims with conditions; a successful Apply is not proof that every
application renders the requested appearance. The claim that no competitor
provides a given integration was based on their README descriptions, not an
exhaustive code or runtime investigation.

Claude reported the following Marketplace snapshot for 2026-10-30. These
figures are retained for historical context only; they change, and the original
screenshots and counts were not independently reproduced in this session.
Marketplace views, command copies and hearts are interactions, **not** counts
of installs, unique users or verified votes.

| Plugin | Version reported | Views | Command copies | Hearts | GitHub stars |
| --- | --- | ---: | ---: | ---: | ---: |
| Look & Feel (user's) | 0.3.0 | 125 | Manual listing | 1 | 0 |
| Look'n'Feel | 1.1.0 | 218 | 70 | 3 | 1 |
| Lacquer | 1.0.1 | 2.9K | 1.2K | 36 | 47 |
| Look & Feel Studio | 1.0.0 | 717 | 170 | 2 | 0 |
| Nordsettings | 1.4.2 | 762 | 95 | 3 | 0 |
| Omaland | 1.0.0 | 17K | 5.8K | 215 | 58 |

The user's listing was newer than the other five, so raw counts were not an
apples-to-apples adoption comparison. Claude also reported different review and
verification states, but those are exact-snapshot and time-sensitive; consult
the current Marketplace rather than carrying those labels forward from the
conversation. The Marketplace's own [repository](https://github.com/omacom/omarchy-plugin-marketplace)
explains its verification and interaction-metric limits.

## Decision on installation and Qt

Claude recommended a one-command install as the largest opportunity and
suggested making PySide6 and Qt integration optional, with graceful degradation.
The user explicitly rejected sacrificing Qt integration to achieve that:
**Qt integration is a key differentiator and must remain a core feature.**
No dependency-removal or reduced-Qt implementation was made in v0.3.1.

The feasibility check found:

- `requirements.py` gates font Apply and Undo on PySide6. Qt's native `QFont`
  handling in `global_font_actions.py` validates serialized font values; merely
  removing the dependency or writing unvalidated strings would lose protection.
- The main Apply sequence includes theme, fonts and background, with optional
  additional steps. A missing font requirement can stop subsequent steps after
  earlier steps have completed. The local check blocked PySide6 imports to
  demonstrate the capability gate; it was **not** a clean-Omarchy live install.
- The installed Omarchy base-package list by itself did not establish exactly
  which of the eight documented packages are available transitively on a clean
  installation. This machine already had the packages installed.
- Marketplace policy says optional feature setup alone does not require a
  manual listing if the standard command yields a functioning plugin; a
  standard-installation change has its own maintainer approval and validation
  process. See [Marketplace verification](https://github.com/omacom/omarchy-plugin-marketplace/blob/main/VERIFICATION.md)
  and [Omarchy shell plugin documentation](https://github.com/omacom/omarchy/blob/quattro/manual/32-shell-plugins.md).
  Neither eligibility nor approval for this particular plugin was established.

The version retains its documented package setup, including PySide6, qt5ct and
qt6ct. Any future installation simplification must preserve the integration
and its validation unless the user explicitly changes that requirement.

## Changes made in response

### Automatic repair

Before this session, the loaded bar widget reconciled saved appearance choices
on startup and every 15 seconds, including replacing supported managed values
changed by hand. The user accepted a control to make this behavior optional.

- Appearance now has **Automatic repair** On/Off; the default preserves the
  prior On behavior. The setting is persisted separately as `repair.json`
  under the plugin's configuration directory.
- Turning it **off pauses both repair and automatic sunrise/sunset theme
  switching**, because the existing reconciliation process drives both. It
  also pauses background status checks. Turning it on resumes that process.
- Explicit Apply and Undo remain available. The existing shell-font binding
  remains active while repair is off, so this is not a promise that absolutely
  every shell font edit is left untouched. Background and boot artwork were
  not part of periodic repair.
- The README, in-panel caption and Help disclose these effects. An independent
  reviewer identified and rechecked a disabled-result handling issue, paused
  status checks, the retained shell binding and documentation consistency.

Implementation: `BarWidget.qml` contains the timer, setting file watcher and
controller process; `controller.py` serializes the setting operation and
skips disabled reconciliation; `appearance_policy.py` reads and writes the
setting. `tests/check_reconciliation_generation.js` covers the
disabled guard and disabled-result handling alongside stale-result behavior.

### Apply guidance

The former blanket instruction to close all open applications was replaced
with guidance to save work and check Applications for specific actions. The
README and Help describe closing requested applications during profile changes,
reopening applications when necessary, and signing out and back in if Qt
integration activation requires it. The plugin continues to report pending
application actions rather than asserting that a saved setting proves rendered
appearance.

### Presentation, fonts and layout

- The Marketplace-facing manifest description now leads with bringing
  supported GTK, Qt and terminal apps together with shared themes and fonts.
  The plugin name remains **Omarchy Look & Feel**; the bar display name remains
  **Look & Feel**.
- The README opens **“One panel to rule them all.”** The user wanted the
  allusion but explicitly decided against an acknowledgement. A later general
  U.S. copyright/trademark discussion did not constitute a comprehensive
  trademark clearance; no legal conclusion or permission was obtained.
- `preview.png` and `docs/screenshots/` were regenerated from production panel
  controls using sample data. The preview shows v0.3.1; it is not a screenshot
  of this user's live application configuration.
- At the user's request the panel requests **Montserrat** for interface text.
  If Montserrat is absent, the system can fall back; the check mark, dropdown
  arrow and bar icon also need glyph fallback with the local Montserrat font.
  Font and terminal samples intentionally use their selected font families so
  they remain meaningful. The user was asked about this exception and did not
  answer; preserving accurate previews was the stated default.
- Long left-aligned descriptions and status text wrap at the left edge of the
  dark-theme example column. When the theme examples stack at a narrow width,
  the text can use the available width. The user supplied a red-line screenshot
  to clarify the desired boundary. The shell was restarted; the live footer was
  then observed wrapping at that column. Narrow-screen live appearance was not
  independently verified.

## Validation, release and limits

- Independent release review checked the actual diff, version and release
  wording. In an isolated HOME it confirmed that repair off/on persisted and
  that reconciliation returned `skipped: disabled` while off. The independent
  reviewer did **not** exercise the switch in the live panel or observe a real
  sunrise/sunset transition.
- Focused checks passed during the work: `check_reconciliation_generation.js`,
  `check_panel_design.js`, `check_operation_lock.py`, `check_requirements.py`,
  `check_reconcile_read.py`, `check_panel_keyboard.py`, and
  `omarchy plugin validate .`. These include isolated, mocked and native Qt
  checks; they are not a substitute for all live acceptance scenarios.
- The user's actual plugin installation is a symlink from
  `/home/si/.config/omarchy/plugins/si.omarchy-look-and-feel` to this project.
  The user reported the plugin looked OK. Live screenshots confirmed the
  corrected footer after shell restart, but not a full interactive test of the
  new repair switch or actual day/night transitions.
- The GitHub Release was independently read back after publication. Remote
  `main` and `v0.3.1` pointed to `eba0133618fc401a1e6c265dfcbcc7454e856623`.
  The previous 0.3.0 was a pushed `main` commit (`9205117`) with its version in
  the manifest; the repository had no previous GitHub Release or remote tag.
  A GitHub release is separate from Marketplace snapshot review/refresh; this
  session did not submit a new Marketplace verification request or verify
  that the Marketplace had refreshed its snapshot or preview.
- Two pre-existing modified handoff files were deliberately excluded from the
  release: [the handoff pointer](/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/HANDOFF.md) and
  [the preceding project handoff](/home/si/Projects/Omarchy_Plugins/Look_and_Feel/Handoffs/OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-10-29_1401.md).
  The pointer still names the preceding handoff. Preserve their existing
  changes and check the worktree before further Git operations. This new
  handoff is local and was created after the release; it was not pushed.

## Future work, only if requested

The principal open acceptance check is to operate Automatic repair On and Off
in the real panel, verify that hand edits remain when off and repair resumes
when on, and separately observe or safely simulate a real day/night transition
in the actual environment. Also verify pending/status notices after toggling
and the layout at narrow panel widths. These are verification gaps, not claims
of known failures. Any Marketplace snapshot update or standard-install request
is a separate external action; follow the user's authorization and the current
Marketplace process. Avoid adding unrelated window-effect controls or weakening
Qt support merely to match competitor feature lists.
