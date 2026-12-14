# Look & Feel handoff — 13 December 2026: boot recovery fix (marketplace #18019) reviewed and sent

Follows `OMARCHY_LOOK_AND_FEEL_HANDOFF_2026-12-12_QT612_COLOR_FIX.md`. The same session's MailCraft
work is in
`/home/si/Projects/Email_Client/00_Project_Admin/Handoffs/OMACLIENT_HANDOFF_2026-12-13_GRAMMAR_954_AND_LT1_SKIP_RULE.md`.

## RESUME HERE

- **Waiting on the marketplace reviewer (HANCORE-linux)** to recheck #18019. The answer was posted
  at https://github.com/omacom/omarchy-plugin-marketplace/issues/18019#issuecomment-7683861139
  (as conree, with the owner's go-ahead).
- **Optional follow-ups**, not requested by the owner: findings 1–3 below. They are low severity
  and are not needed for the marketplace.

## What changed

- The reviewer (comment 7664051328) found a problem with native Omarchy splash. The plugin hid a
  pending Plymouth receipt and refused Recover before the helper could check the journal.
- **Codex's fix:** `bfbe026` "Keep interrupted boot recovery available with native splash", on
  branch `recover-native-splash-18019`.
  - Under splash, Recover now shows for a root-owned, schema-2, pending receipt and reaches the
    pkexec helper.
  - Apply and Undo still refuse.
  - When the boot files changed independently, the helper refusal names the journal folder for
    manual recovery.
- **Release:** `main` was fast-forwarded `5658a62 → bfbe026` and pushed to `origin`, with the
  owner's authorization. (The 12 Dec `qt612-unqualified-color` commit `f8a67e3` was already
  on `origin`.)

## Independent review

- **Review file:** `/home/si/Projects/Omarchy_Plugins/Look_and_Feel_18019_REVIEW_2026-12-13.md`.
  It used fixtures only; the host's boot files and the installed plugin were not touched.
- **Verdict:** ready.
- **Codex's own checks:**
  - `python3 -B tests/check_boot_unlock.py` passes on both the fix and the base.
  - Codex's harness gave `pending=true picker=false splash=true`, then `clear=true`. That harness
    used a stub controller.
- **My checks, using the real `controller.py`:**

  | Case | Result |
  |---|---|
  | Splash on, pending receipt | `recover=true picker=false splash=true undo=false` |
  | Recover, helper succeeds | the control clears |
  | Recover, helper refuses (drift) | the control stays and the receipt is untouched; the guidance appears only under Details |
  | Splash off, committed receipt | ordinary Plymouth controls |
  | Splash off, pending receipt | as before the fix |

- **Findings, all low:**
  1. **A stale or refused receipt leaves "Recover boot artwork" visible for good.** The cause is
     `boot_unlock_helper.py:404` and `:391`. Fix: when there is no pending journal, rewrite the
     receipt to `state: none`; offer a root-checked "mark recovered manually".
  2. **The manual-recovery guidance is hidden behind Details, and the wording is generic.** Fix:
     show it inline for `kind: "unlock"`.
  3. **(Nit)** There is no caption next to Recover under native splash.
- **Not tested:** a real reboot through native splash after recovery.
