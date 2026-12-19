pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "FontActionResult.js" as FontActionResult

Panel {
  id: root
  moduleName: "si.omarchy-look-and-feel"
  ipcTarget: ""
  manageIpc: false

  readonly property color popupForeground: Commons.Color.popups.text
  readonly property color popupBackground: Commons.Color.popups.background

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root
  readonly property string fontFamily: "Montserrat"
  readonly property int selectorHeight: Math.round(Style.font.body * 1.95)
  // Style.font values are logical pixels throughout this panel. Using
  // pointSize here scaled controls larger than adjacent text and widened
  // the action rows enough to squeeze their explanatory text.
  readonly property int controlFontPixelSize: Math.round(Style.font.body)
  // Match the start of the dark theme column; use the full width when stacked.
  readonly property real textColumnWidth: content.width < 620 ? content.width : (content.width + 20) / 2
  // Appearance-tab explanations end at the right edge of the screensaver Effect
  // selector (it sits in a row starting at the page's left edge).
  readonly property real appearanceTextWidth: screensaverEffectPicker.width > 0
    ? Math.min(content.width, screensaverEffectPicker.x + screensaverEffectPicker.width) : textColumnWidth
  property var fonts: []
  property bool onlyMonospacedTerminalFonts: false
  readonly property var terminalFonts: onlyMonospacedTerminalFonts
    ? fonts.filter(function(entry) { return entry.monospace === true }) : fonts
  property var themes: []
  property var unlockDesigns: []
  property var backgrounds: []
  property var icons: []
  property var themeModes: [
    { id: "automatic", name: "Automatic" },
    { id: "light", name: "Light all day" },
    { id: "dark", name: "Dark all day" }
  ]
  property var fontSizes: [
    { id: 8, name: "8 pt" }, { id: 9, name: "9 pt" },
    { id: 10, name: "10 pt" }, { id: 11, name: "11 pt" },
    { id: 12, name: "12 pt" }, { id: 13, name: "13 pt" },
    { id: 14, name: "14 pt" }, { id: 16, name: "16 pt" },
    { id: 18, name: "18 pt" }, { id: 20, name: "20 pt" },
    { id: 24, name: "24 pt" }, { id: 28, name: "28 pt" },
    { id: 32, name: "32 pt" }, { id: 36, name: "36 pt" },
    { id: 48, name: "48 pt" }
  ]
  property string selectedSystemFontId: ""
  property string selectedTerminalFontId: ""
  property int selectedSystemSize: 12
  property int selectedTerminalSize: 12
  property string selectedThemeMode: "automatic"
  property int selectedOpacity: -1
  property int selectedFleaOpacity: -1
  property string selectedBlur: "keep"
  // Mirrors screensaver.CHOICES and IDLE_CHOICES; the controller validates.
  property var screensaverEffectChoices: [
    { id: "matrix", name: "Matrix" },
    { id: "random", name: "Random effect" },
    { id: "beams", name: "Beams" },
    { id: "binarypath", name: "Binary path" },
    { id: "blackhole", name: "Black hole" },
    { id: "bouncyballs", name: "Bouncy balls" },
    { id: "bubbles", name: "Bubbles" },
    { id: "burn", name: "Burn" },
    { id: "colorshift", name: "Colour shift" },
    { id: "crumble", name: "Crumble" },
    { id: "decrypt", name: "Decrypt" },
    { id: "errorcorrect", name: "Error correct" },
    { id: "expand", name: "Expand" },
    { id: "fireworks", name: "Fireworks" },
    { id: "highlight", name: "Highlight" },
    { id: "laseretch", name: "Laser etch" },
    { id: "middleout", name: "Middle out" },
    { id: "orbittingvolley", name: "Orbiting volley" },
    { id: "overflow", name: "Overflow" },
    { id: "pour", name: "Pour" },
    { id: "print", name: "Print" },
    { id: "rain", name: "Rain" },
    { id: "randomsequence", name: "Random sequence" },
    { id: "rings", name: "Rings" },
    { id: "scattered", name: "Scattered" },
    { id: "slice", name: "Slice" },
    { id: "slide", name: "Slide" },
    { id: "smoke", name: "Smoke" },
    { id: "spotlights", name: "Spotlights" },
    { id: "spray", name: "Spray" },
    { id: "swarm", name: "Swarm" },
    { id: "sweep", name: "Sweep" },
    { id: "synthgrid", name: "Synth grid" },
    { id: "thunderstorm", name: "Thunderstorm" },
    { id: "unstable", name: "Unstable" },
    { id: "vhstape", name: "VHS tape" },
    { id: "waves", name: "Waves" },
    { id: "wipe", name: "Wipe" }]
  property var screensaverIdleChoices: [
    { id: 60, name: "After 1 minute idle" },
    { id: 120, name: "After 2 minutes idle" },
    { id: 300, name: "After 5 minutes idle" },
    { id: 600, name: "After 10 minutes idle" },
    { id: 900, name: "After 15 minutes idle" },
    { id: 1200, name: "After 20 minutes idle" },
    { id: 1800, name: "After 30 minutes idle" },
    { id: 3600, name: "After 1 hour idle" }]
  property var blurChoices: [{ id: "keep", name: "Keep current settings" },
    { id: "off", name: "Off" }, { id: "on", name: "On" }]
  property var opacityChoices: [{ id: -1, name: "Keep current settings" }].concat(
    Array.from({ length: 21 }, function(_, index) {
      var percent = index * 5
      return { id: percent, name: percent + "%" + (percent === 100 ? " (opaque)" : "") }
    }))
  property string lastAppliedTheme: ""
  property string observedTheme: ""
  property bool lastAppliedThemeSetThisSession: false
  property string selectedLightThemeId: ""
  property string selectedDarkThemeId: ""
  property string selectedUnlockId: ""
  property string selectedUnlockPreview: ""
  property bool unlockSelectionChanged: false
  property string selectedBackgroundId: ""
  property string selectedIconId: ""
  property bool inventoryLoaded: false
  property bool previewCacheLoaded: false
  readonly property string previewCachePath: {
    var configured = Quickshell.env("XDG_CACHE_HOME")
    return (configured && configured.charAt(0) === "/" ? configured : Quickshell.env("HOME") + "/.cache")
      + "/omarchy-look-and-feel/panel-previews.json"
  }
  property string manualAppQuery: ""
  property string manualAppStatus: ""
  property bool manualAppActionRunning: false
  property bool manualAuditClearRunning: false
  property bool noticeDismissRunning: false
  property string fontActionStatus: ""
  property bool fontActionRunning: false
  property bool fontUndoAvailable: false
  property bool fontActionNeedsAttention: false
  property bool themeActionNeedsAttention: false
  property bool opacityActionNeedsAttention: false
  property bool fleaOpacityActionNeedsAttention: false
  readonly property bool unlockApplyAvailable: root.inventoryLoaded && !!(root.appearanceActionStatuses.unlock || {}).applyAvailable
  readonly property bool omarchySplashActive: !!(root.appearanceActionStatuses.unlock || {}).omarchySplash
  property bool globalApplyRunning: false
  property string globalApplyStatus: ""
  property var globalApplySteps: []
  property int globalApplyStepIndex: 0
  property string globalApplyCurrentStep: ""
  property bool globalApplyStepSucceeded: false
  property string appearanceAuditStatus: ""
  property bool appearanceAuditRunning: false
  property bool appearanceActionRunning: false
  property string appearanceActionKind: ""
  property var appearanceActionStatuses: ({})
  property var appearanceActionMessages: ({ theme: "", background: "", icons: "", unlock: "" })

  property int activeTab: 0
  property string inventoryError: ""
  property bool refreshFontSelection: false
  property bool applyFailed: false
  property var sectionResults: ({})
  property var pendingBySection: ({ fonts: [], theme: [], opacity: [] })
  property var restartApplications: []
  readonly property bool busy: globalApplyRunning || appearanceActionRunning || fontActionRunning || manualAppActionRunning || manualAuditClearRunning
  readonly property var attentionItems: collectAttention()
  readonly property var activePreview: (themes.find(function(entry) { return entry.name === root.observedTheme }) || {}).preview || ({})
  readonly property color surfaceColor: Qt.tint(popupBackground, Qt.rgba(popupForeground.r, popupForeground.g, popupForeground.b, 0.035))
  readonly property color lineColor: Qt.tint(popupBackground, Qt.rgba(popupForeground.r, popupForeground.g, popupForeground.b, 0.24))
  readonly property color rawLabelColor: (activePreview.swatches || [])[5] || Commons.Color.accent
  readonly property color rawBrandColor: (activePreview.swatches || [])[4] || Commons.Color.accent
  readonly property color accentColor: readable(Commons.Color.accent)
  readonly property color labelColor: readable(rawLabelColor)
  readonly property color brandColor: readable(rawBrandColor)
  readonly property color mutedColor: readable(Qt.tint(popupBackground, Qt.rgba(popupForeground.r, popupForeground.g, popupForeground.b, 0.72)))
  readonly property color warningColor: readable(popupBackground.hslLightness < 0.5 ? "#f5c66a" : "#805200")

  function readable(candidate) {
    var c = Qt.color(candidate)
    function luminance(color) {
      function channel(v) { return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4) }
      return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b)
    }
    var b = luminance(root.popupBackground)
    // Keep the theme's hue where possible instead of turning all light-theme
    // accents into the same gray. The extra margin covers lightly tinted rows.
    for (var step = 0; step <= 20; step++) {
      var amount = step / 20
      var adjusted = Qt.rgba(c.r + (root.popupForeground.r - c.r) * amount,
                             c.g + (root.popupForeground.g - c.g) * amount,
                             c.b + (root.popupForeground.b - c.b) * amount, 1)
      var a = luminance(adjusted)
      if ((Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05) >= 4.8) return adjusted
    }
    return root.popupForeground
  }

  function selectTab(index) {
    if (index < 0 || index > 2) return
    root.activeTab = index
    contentViewport.contentY = 0
  }

  function revealControl(control) {
    // Layout may settle after focus changes. Header/footer controls are outside
    // this content tree and must not move the scrolling page.
    Qt.callLater(function() {
      if (!control || !control.activeFocus) return
      var ancestor = control
      while (ancestor && ancestor !== content) ancestor = ancestor.parent
      if (!ancestor || contentViewport.height <= 0) return
      var top = control.mapToItem(content, 0, 0).y
      var bottom = top + control.height
      var position = contentViewport.contentY
      var padding = 8
      if (control.height + padding * 2 >= contentViewport.height || top - padding < position)
        position = top - padding
      else if (bottom + padding > position + contentViewport.height)
        position = bottom + padding - contentViewport.height
      contentViewport.contentY = Math.max(0, Math.min(position, Math.max(0, contentViewport.contentHeight - contentViewport.height)))
    })
  }

  function entryFor(records, id) { return records.find(function(entry) { return entry.id === id }) || ({}) }

  function fileUrl(path) { return path ? "file://" + String(path).split("/").map(encodeURIComponent).join("/") : "" }

  function adoptObservedThemeName(raw) {
    var name = String(raw || "").trim().toLowerCase()
    root.observedTheme = /^[a-z0-9][a-z0-9_-]*$/.test(name) ? name : ""
  }

  function setSectionResult(kind, state, detail) {
    var results = Object.assign({}, root.sectionResults)
    results[kind] = { state: state, detail: detail || "" }
    root.sectionResults = results
  }

  function updatePending(kind, data) {
    root.updateRestartApplications(data)
    var pending = (data.pendingApplications || []).slice()
    var reload = data.terminalReload || ((data.runtimeRefresh || {}).terminalReload) || ({})
    ;(reload.failed || []).forEach(function(app) { pending.push({ app: app, action: "reload", reason: "Settings saved. Reopen the application to see the changes." }) })
    var groups = Object.assign({}, root.pendingBySection)
    groups[kind] = pending
    root.pendingBySection = groups
  }

  function updateRestartApplications(data) {
    if (!Array.isArray(data.restartApplications)) return
    root.restartApplications = data.restartApplications
    if (root.hostWidget) root.hostWidget.restartApplications = data.restartApplications
  }

  // "Got it" on a notice about something Look & Feel can't change: it is
  // remembered (controller.py dismiss-notice), and not shown again until what
  // it describes changes.
  function dismissNotice(fingerprint) {
    if (root.noticeDismissRunning || !fingerprint) return
    root.noticeDismissRunning = true
    noticeDismissProcess.fingerprint = fingerprint
    noticeDismissProcess.command = ["/usr/bin/python3", "-B", localPath(Qt.resolvedUrl("controller.py")), "dismiss-notice", fingerprint]
    noticeDismissProcess.running = true
  }

  function finishNoticeDismiss() {
    var process = noticeDismissProcess
    if (process.handled || !process.exitSeen || !process.stdoutFinished || !process.stderrFinished) return
    process.handled = true
    root.noticeDismissRunning = false
    if (process.resultExitCode !== 0) return
    var fingerprint = process.fingerprint
    function keep(item) { return item.notice !== fingerprint }
    var groups = Object.assign({}, root.pendingBySection)
    Object.keys(groups).forEach(function(key) { groups[key] = (groups[key] || []).filter(keep) })
    root.pendingBySection = groups
    root.themeActionNeedsAttention = (groups.theme || []).length > 0
    if (root.hostWidget)
      root.hostWidget.reconciliationPending = (root.hostWidget.reconciliationPending || []).filter(keep)
    if (root.globalApplyStatus === "Settings saved. Some applications need attention; see Applications."
        && !root.fontActionNeedsAttention && !root.themeActionNeedsAttention && !root.opacityActionNeedsAttention && !root.fleaOpacityActionNeedsAttention)
      root.globalApplyStatus = "Settings saved."
  }

  function clearAuditAttention(recordsCleared) {
    function keep(item) {
      return !(item.app === "Audited applications" && item.action === "review")
          && !(item.app === "Fonts" && item.action === "manual-audit")
    }
    var groups = Object.assign({}, root.pendingBySection)
    Object.keys(groups).forEach(function(key) { groups[key] = (groups[key] || []).filter(keep) })
    root.pendingBySection = groups
    if (root.hostWidget)
      root.hostWidget.reconciliationPending = (root.hostWidget.reconciliationPending || []).filter(keep)
    try {
      var previous = JSON.parse(globalFontProcess.outputText)
      if (previous.blocked && previous.unsupportedManualCount > 0 && (root.sectionResults.fonts || {}).state === "error") {
        root.fontActionStatus = recordsCleared ? "The audit records were cleared. Apply fonts again to save the selected settings."
          : "The audit was updated. Apply fonts again to save the selected settings."
        root.fontActionNeedsAttention = false
        root.setSectionResult("fonts", "", "")
        if (root.globalApplyCurrentStep === "fonts" && root.globalApplyStatus.indexOf("Apply stopped at Fonts.") === 0) {
          root.globalApplyStatus = recordsCleared ? "The audit records were cleared. Click APPLY CHANGES again to save your selections."
            : "The audit was updated. Click APPLY CHANGES again to save your selections."
          root.applyFailed = false
        }
      }
      if (Array.isArray(previous.pendingApplications) && previous.pendingApplications.some(function(item) { return !keep(item) })) {
        previous.pendingApplications = previous.pendingApplications.filter(keep)
        var updated = FontActionResult.evaluate(JSON.stringify(previous), globalFontProcess.errorText, globalFontProcess.resultExitCode)
        if (updated.success) {
          root.fontActionStatus = updated.message
          root.fontActionNeedsAttention = !!updated.needsAction
          root.setSectionResult("fonts", updated.needsAction ? "pending" : "saved", updated.message)
        }
      }
    } catch (e) { /* No previous font result to update. */ }
    if (root.globalApplyStatus === "Settings saved. Some applications need attention; see Applications."
        && !root.fontActionNeedsAttention && !root.themeActionNeedsAttention && !root.opacityActionNeedsAttention && !root.fleaOpacityActionNeedsAttention)
      root.globalApplyStatus = "Settings saved."
  }

  function collectAttention() {
    var items = [], seen = ({})
    var pending = (root.pendingBySection.fonts || []).concat(root.pendingBySection.theme || [], root.pendingBySection.opacity || [], root.pendingBySection.fleaOpacity || [])
    if (root.hostWidget) pending = pending.concat(root.hostWidget.reconciliationPending || [])
    pending = pending.concat((root.hostWidget ? root.hostWidget.restartApplications : root.restartApplications) || [])
    pending.forEach(function(item) {
      var key = item.app + ":" + item.action + ":" + item.reason
      if (!seen[key]) { seen[key] = true; items.push(item) }
    })
    Object.keys(root.sectionResults).forEach(function(kind) {
      var result = root.sectionResults[kind]
      if (result.state === "error") items.push({ app: root.globalApplyStepName(kind), action: "error", reason: result.detail })
    })
    if (root.inventoryError) items.push({ app: "Catalog", action: "error", reason: root.inventoryError })
    if (root.hostWidget && root.hostWidget.reconciliationFailed)
      items.push({ app: "Appearance check", action: "error", reason: root.hostWidget.reconciliationMessage })
    return items
  }

  function actionTitle(action) {
    if (action === "login") return "Sign out and back in"
    if (action === "close-and-apply" || action === "apply-when-closed") return "Close, then click APPLY CHANGES"
    if (action === "reopen" || action === "reload") return "Reopen to see changes"
    if (action === "apply-integration") return "Click APPLY CHANGES to enable integration"
    if (action === "qt-overridden") return "Your Qt theme is overridden"
    if (action === "move-lines") return "Move the lines, then click APPLY CHANGES"
    return "Needs attention"
  }

  function auditResultMessage(result) {
    if (result.status === "not-found")
      return "No matching installed application was found. Try a different name."
    var findings = Array.isArray(result.findings) ? result.findings : []
    if (findings.length === 1 && findings[0].framework === "ambiguous or package-only result")
      return result.status === "installed-item-found-no-launcher"
        ? "An installed item was found, but its application font control could not be identified. Try a specific launcher."
        : "Multiple applications matched. Search for a specific launcher to audit one application."
    return findings.length === 1 && findings[0].fontStatus === "registered"
      ? "Shared font control detected. The rendered font has not been verified."
      : "No supported shared font control was identified. The rendered font has not been verified."
  }

  function runAppearanceAction(kind, args, fromGlobalApply) {
    if (!root.inventoryLoaded || root.appearanceActionRunning || root.fontActionRunning || root.manualAppActionRunning || root.manualAuditClearRunning
        || (root.globalApplyRunning && !fromGlobalApply)) return false
    root.appearanceActionKind = kind
    root.setSectionResult(kind, "working", "Saving settings…")
    var messages = Object.assign({}, root.appearanceActionMessages)
    messages[kind] = "Applying selected " + kind + "…"
    root.appearanceActionMessages = messages
    root.appearanceActionRunning = true
    appearanceActionProcess.command = ["/usr/bin/python3", "-B", localPath(Qt.resolvedUrl("controller.py"))].concat(args)
    appearanceActionProcess.running = true
    return true
  }

  function applySelectedTheme(fromGlobalApply) {
    if (!root.selectedLightThemeId || !root.selectedDarkThemeId) return false
    return root.runAppearanceAction("theme", ["apply-theme", root.selectedThemeMode,
      root.catalogName(root.themes, root.selectedLightThemeId),
      root.catalogName(root.themes, root.selectedDarkThemeId)], fromGlobalApply)
  }

  function applySelectedOpacity(fromGlobalApply) {
    return root.runAppearanceAction("opacity", ["apply-opacity", String(root.selectedOpacity)], fromGlobalApply)
  }

  function applySelectedFleaOpacity(fromGlobalApply) {
    return root.runAppearanceAction("fleaOpacity", ["apply-flea-opacity", String(root.selectedFleaOpacity)], fromGlobalApply)
  }

  function applySelectedBlur(fromGlobalApply) {
    return root.runAppearanceAction("blur", ["apply-blur", root.selectedBlur], fromGlobalApply)
  }

  function applySelectedIcons(fromGlobalApply) {
    if (!root.selectedIconId) return false
    return root.runAppearanceAction("icons", ["apply-catalog-action", "icons", root.selectedIconId], fromGlobalApply)
  }

  function adoptIconSelection(savedId, observedName, resetSelection) {
    var requested = resetSelection ? String(savedId || "") : root.selectedIconId
    if (resetSelection && !requested) {
      var observed = root.icons.find(function(entry) { return entry.name === observedName })
      requested = observed ? observed.id : ""
    }
    if (requested && !root.icons.some(function(entry) { return entry.id === requested })) {
      root.selectedIconId = ""
      root.appearanceActionMessages = Object.assign({}, root.appearanceActionMessages,
        { icons: "The previous icon selection is unavailable. Choose an installed icon theme to include icons in Apply." })
    } else {
      root.selectedIconId = requested
    }
  }

  function applySelectedBackground(fromGlobalApply) {
    if (!root.selectedBackgroundId) return false
    return root.runAppearanceAction("background", ["apply-catalog-action", "background", root.selectedBackgroundId], fromGlobalApply)
  }

  function launchUnlockCommand(args, expectedSlug, operation, fromGlobalApply) {
    if (!root.unlockApplyAvailable) return false
    return root.runAppearanceAction("unlock", args, fromGlobalApply)
  }

  function applySelectedUnlock(fromGlobalApply) {
    if (!root.selectedUnlockId) return false
    var slug = root.catalogName(root.unlockDesigns, root.selectedUnlockId).toLowerCase().replace(/ /g, "-")
    return root.launchUnlockCommand(["apply-catalog-action", "unlock", root.selectedUnlockId], slug, "apply", fromGlobalApply)
  }

  function undoAppearanceAction(kind) {
    if (kind === "unlock") {
      var previous = String((root.appearanceActionStatuses.unlock || {}).previousValue || "")
      if (!previous) return
      root.launchUnlockCommand(["rollback-appearance", "unlock"], previous, "undo")
      return
    }
    root.runAppearanceAction(kind, ["rollback-appearance", kind])
  }

  function open() {
    root.controller.show()
    refreshInventory()
  }

  function close() {
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.open()
  }

  function localPath(url) {
    var value = String(url)
    if (value.indexOf("file://") === 0) value = value.substring(7)
    return decodeURIComponent(value)
  }

  function refreshInventory() {
    if (inventoryProcess.running) return
    inventoryProcess.command = ["/usr/bin/python3", "-B", localPath(Qt.resolvedUrl("controller.py")), "panel-inventory"]
    inventoryProcess.running = true
  }

  function applyGlobalFonts(fromGlobalApply) {
    if (!root.inventoryLoaded || root.fontActionRunning || root.appearanceActionRunning || root.manualAppActionRunning || root.manualAuditClearRunning
        || (root.globalApplyRunning && !fromGlobalApply) || !root.selectedSystemFontId || !root.selectedTerminalFontId) return false
    root.setSectionResult("fonts", "working", "Saving font settings…")
    root.fontActionStatus = "Applying the selected global font settings…"
    root.fontActionRunning = true
    globalFontProcess.command = ["/usr/bin/python3", "-B", localPath(Qt.resolvedUrl("controller.py")),
      "apply-global-fonts", root.selectedSystemFontId, String(root.selectedSystemSize),
      root.selectedTerminalFontId, String(root.selectedTerminalSize)]
    globalFontProcess.running = true
    return true
  }

  function globalApplyStepName(step) {
    if (step === "fonts") return "Fonts"
    if (step === "theme") return "Theme"
    if (step === "opacity") return "Terminal opacity"
    if (step === "fleaOpacity") return "App opacity"
    if (step === "blur") return "Terminal blur"
    if (step === "background") return "Background"
    if (step === "icons") return "Icons"
    if (step === "unlock") return "Boot unlock"
    return "Settings"
  }

  function finishGlobalFontAction() {
    if (!globalFontProcess.exitSeen || !globalFontProcess.stdoutFinished
        || !globalFontProcess.stderrFinished || globalFontProcess.handled) return
    globalFontProcess.handled = true
    var result = FontActionResult.evaluate(globalFontProcess.outputText,
      globalFontProcess.errorText, globalFontProcess.resultExitCode)
    root.fontActionRunning = false
    root.globalApplyStepSucceeded = result.success
    root.fontActionStatus = result.message
    root.fontActionNeedsAttention = !!result.needsAction
    if (result.undoAvailable !== undefined) root.fontUndoAvailable = result.undoAvailable
    if (result.success) {
      root.updatePending("fonts", JSON.parse(globalFontProcess.outputText))
      if (root.hostWidget && typeof root.hostWidget.sectionApplied === "function") root.hostWidget.sectionApplied("fonts")
    }
    root.setSectionResult("fonts", result.success ? (result.needsAction ? "pending" : "saved") : "error", result.message)
    if (result.refreshInventory) { root.refreshFontSelection = true; root.refreshInventory() }
    if (root.globalApplyRunning && root.globalApplyCurrentStep === "fonts")
      Qt.callLater(function() { root.finishGlobalApplyStep(result.success, result.message) })
  }

  function applyAllSelectedSettings() {
    if (!root.inventoryLoaded || root.globalApplyRunning || root.appearanceActionRunning || root.fontActionRunning
        || root.manualAppActionRunning || root.manualAuditClearRunning) return
    if (!root.selectedSystemFontId || !root.selectedTerminalFontId
        || !root.selectedLightThemeId || !root.selectedDarkThemeId || !root.selectedBackgroundId) {
      root.applyFailed = true
      root.globalApplyCurrentStep = ""
      root.globalApplyStatus = "Select both fonts, both themes, and a background before applying."
      return
    }
    root.applyFailed = false
    root.globalApplySteps = ["theme", "fonts", "background"]
    if (root.selectedOpacity >= 0) root.globalApplySteps.splice(1, 0, "opacity")
    if (root.selectedFleaOpacity >= 0) root.globalApplySteps.splice(1, 0, "fleaOpacity")
    if (root.selectedBlur && root.selectedBlur !== "keep")
      root.globalApplySteps.splice(root.globalApplySteps.indexOf("fonts"), 0, "blur")
    if (root.selectedIconId) root.globalApplySteps.push("icons")
    // A deleted wallpaper must be replaced before Theme can preserve it.
    if (!(root.appearanceActionStatuses.background || {}).observedValue) {
      root.globalApplySteps.splice(root.globalApplySteps.indexOf("background"), 1)
      root.globalApplySteps.unshift("background")
    }
    if (root.unlockApplyAvailable && root.unlockSelectionChanged && root.selectedUnlockId) root.globalApplySteps.push("unlock")
    root.globalApplyStepIndex = 0
    root.globalApplyRunning = true
    root.globalApplyStatus = ""
    root.applyNextGlobalStep()
  }

  function applyNextGlobalStep() {
    if (!root.globalApplyRunning) return
    if (root.globalApplyStepIndex >= root.globalApplySteps.length) {
      var includedUnlock = root.globalApplySteps.indexOf("unlock") >= 0
      root.globalApplyRunning = false
      root.globalApplyStatus = (root.fontActionNeedsAttention || root.themeActionNeedsAttention || root.opacityActionNeedsAttention || root.fleaOpacityActionNeedsAttention)
        ? "Settings saved. Some applications need attention; see Applications."
        : (includedUnlock ? "Settings saved, including verified boot artwork." : "Settings saved.")
      return
    }
    var step = root.globalApplySteps[root.globalApplyStepIndex]
    root.globalApplyCurrentStep = step
    root.globalApplyStepSucceeded = false
    root.globalApplyStatus = "Applying " + root.globalApplyStepName(step) + " ("
      + (root.globalApplyStepIndex + 1) + " of " + root.globalApplySteps.length + ")…"
    var started = false
    if (step === "fonts") started = root.applyGlobalFonts(true)
    else if (step === "theme") started = root.applySelectedTheme(true)
    else if (step === "opacity") started = root.applySelectedOpacity(true)
    else if (step === "fleaOpacity") started = root.applySelectedFleaOpacity(true)
    else if (step === "blur") started = root.applySelectedBlur(true)
    else if (step === "background") started = root.applySelectedBackground(true)
    else if (step === "icons") started = root.applySelectedIcons(true)
    else if (step === "unlock") started = root.applySelectedUnlock(true)
    if (!started) root.finishGlobalApplyStep(false, "The selected settings could not be applied.")
  }

  function finishGlobalApplyStep(succeeded, detail) {
    if (!root.globalApplyRunning) return
    var step = root.globalApplyCurrentStep
    if (!succeeded) {
      root.applyFailed = true
      root.setSectionResult(step, "error", detail)
      root.globalApplyRunning = false
      root.globalApplyStatus = "Apply stopped at " + root.globalApplyStepName(step) + ". "
        + (detail || "The step failed.") + " Later steps were not run; completed steps remain applied."
      return
    }
    if (step === "unlock") root.unlockSelectionChanged = false
    root.globalApplyStepIndex += 1
    Qt.callLater(root.applyNextGlobalStep)
  }

  function undoGlobalFonts() {
    if (!root.inventoryLoaded || root.fontActionRunning || root.appearanceActionRunning || root.manualAppActionRunning || root.manualAuditClearRunning || root.globalApplyRunning) return
    root.setSectionResult("fonts", "working", "Restoring font settings…")
    root.fontActionStatus = "Restoring the previous global font settings…"
    root.fontActionRunning = true
    globalFontProcess.command = ["/usr/bin/python3", "-B", localPath(Qt.resolvedUrl("controller.py")), "rollback-global-fonts"]
    globalFontProcess.running = true
  }

  function inspectManualApp() {
    if (root.manualAppActionRunning || root.manualAuditClearRunning || root.fontActionRunning || root.appearanceActionRunning || root.globalApplyRunning || root.manualAppQuery.trim().length < 2) return
    manualAppStatus = "Auditing the entered app and checking verified shared font controls…"
    manualAppActionRunning = true
    manualAppProcess.command = ["/usr/bin/python3", "-B", localPath(Qt.resolvedUrl("controller.py")), "audit-app", root.manualAppQuery.trim()]
    manualAppProcess.running = true
  }

  function clearManualAudit() {
    if (root.manualAuditClearRunning || root.manualAppActionRunning || root.fontActionRunning || root.appearanceActionRunning || root.globalApplyRunning) return
    root.manualAuditClearRunning = true
    manualAuditClearProcess.command = ["/usr/bin/python3", "-B", localPath(Qt.resolvedUrl("controller.py")), "clear-manual-app-audit"]
    manualAuditClearProcess.running = true
  }

  function finishManualAuditProcess(process, clearing) {
    if (process.handled || !process.exitSeen || !process.stdoutFinished || !process.stderrFinished) return
    process.handled = true
    if (process.resultExitCode !== 0) {
      root.manualAppStatus = clearing ? "Saved audits could not be cleared safely." : "The app audit could not be completed."
    } else {
      try {
        var result = JSON.parse(process.outputText)
        if (clearing) {
          if (result.cleared === true) {
            root.manualAppQuery = ""
            manualAppField.clear()
            root.clearAuditAttention(true)
            root.manualAppStatus = "Saved audits cleared."
          } else root.manualAppStatus = "Saved audits could not be cleared."
        } else {
          root.manualAppStatus = root.auditResultMessage(result)
        }
      } catch (e) {
        root.manualAppStatus = clearing ? "Saved audits could not be cleared." : "The app audit could not read its result."
      }
    }
    if (clearing) root.manualAuditClearRunning = false
    else root.manualAppActionRunning = false
    // Even a failed command may have changed the registry before failing.
    if (root.hostWidget && typeof root.hostWidget.auditRegistryChanged === "function")
      root.hostWidget.auditRegistryChanged()
  }

  function catalogName(records, id) {
    var entry = records.find(function(item) { return item.id === id })
    return entry ? entry.name : ""
  }

  function runAppearanceAudit() {
    if (root.appearanceAuditRunning) return
    var expected = {
      systemFont: root.catalogName(root.fonts, root.selectedSystemFontId),
      systemSizePt: root.selectedSystemSize,
      terminalFont: root.catalogName(root.fonts, root.selectedTerminalFontId),
      terminalSizePt: root.selectedTerminalSize,
      themeMode: root.selectedThemeMode,
      lightTheme: root.catalogName(root.themes, root.selectedLightThemeId),
      darkTheme: root.catalogName(root.themes, root.selectedDarkThemeId),
      appliedTheme: root.lastAppliedTheme,
      unlockTheme: root.catalogName(root.unlockDesigns, root.selectedUnlockId),
      background: (root.backgrounds.find(function(entry) { return entry.id === root.selectedBackgroundId }) || {}).source || ""
    }
    appearanceAuditStatus = "Reading current font settings, active theme, background, and Plymouth unlock image…"
    appearanceAuditRunning = true
    appearanceAuditProcess.command = ["/usr/bin/python3", "-B", localPath(Qt.resolvedUrl("controller.py")), "audit-appearance", JSON.stringify(expected)]
    appearanceAuditProcess.running = true
  }

  function adoptAppearanceAudit(raw) {
    try {
      var result = JSON.parse(String(raw || "{}"))
      var candidates = result.applicationCandidateCoverage || ({})
      var sources = candidates.sourceStatus || ({})
      var coverage = result.launcherFrameworkIdentification || ({})
      var lines = [
        "Overall readback: " + (result.overall || "unknown"),
        "Audit classification: " + (candidates.frameworkIdentified || 0) + "/" + (candidates.discovered || 0)
          + " discovered candidate records (" + Number(candidates.percent || 0).toFixed(1) + "%). This is toolkit classification coverage, not proof of font or theme control.",
        "Visible launcher classification: " + (coverage.identified || 0) + "/" + (coverage.denominator || 0)
          + " (" + Number(coverage.percent || 0).toFixed(1) + "%). Package-only and hidden app records use separate audit sources.",
        "Discovery sources — packages: " + (sources.pacman || "unknown") + "; package metadata: " + (sources.pacmanAppstream || "unknown")
          + "; Flatpak: " + (sources.flatpak || "unknown") + "; Snap: " + (sources.snap || "unknown") + "; AppImage: " + (sources.AppImage || "unknown") + ".",
        "Fonts: " + (result.summary.font || "not checked"),
        "Theme: " + (result.summary.theme || "not checked"),
        "Background: " + (result.summary.background || "not checked"),
        "Boot unlock: " + (result.summary.unlock || "not checked")
      ]
      var issues = (result.checks || []).filter(function(check) {
        return check.state === "mismatched" || check.state === "pending-restart" || check.state === "unobservable"
      })
      if (issues.length) {
        var byGroup = { font: 0, terminal: 0, theme: 0, background: 0, unlock: 0 }
        issues.forEach(function(check) {
          if (Object.prototype.hasOwnProperty.call(byGroup, check.group)) byGroup[check.group] += 1
        })
        lines.push(issues.length + " readback item(s) need attention: fonts " + byGroup.font + ", terminals " + byGroup.terminal
          + ", theme " + byGroup.theme + ", background " + byGroup.background + ", unlock " + byGroup.unlock + ".")
      }
      lines.push("Readback checks current settings and installed state; it does not prove rendered appearance or that the plugin caused those values.")
      appearanceAuditStatus = lines.filter(function(line) { return line !== "" }).join("\n")
    } catch (e) {
      appearanceAuditStatus = "The appearance audit returned an unreadable result."
    }
  }

  function adoptPreviewCache(raw) {
    if (root.inventoryLoaded || root.previewCacheLoaded || String(raw).length > 8 * 1024 * 1024) return
    try {
      var cached = JSON.parse(String(raw || "{}"))
      if (cached.schemaVersion !== 1 || !cached.inventory) return
      root.adoptInventory(JSON.stringify(cached.inventory), true)
    } catch (e) {} // Missing/obsolete cache falls back to live discovery.
  }

  function adoptInventory(raw, previewOnly) {
    if (previewOnly && root.inventoryLoaded) return
    try {
      var data = JSON.parse(String(raw || "{}"))
      if (!data || !data.catalog_entries || !Array.isArray(data.catalog_entries.fonts) || !Array.isArray(data.catalog_entries.themes)) throw new Error("Invalid inventory")
      var entries = data.catalog_entries
      if (!["unlocks", "backgrounds", "icons"].every(function(kind) { return !entries[kind] || Array.isArray(entries[kind]) })) throw new Error("Invalid catalog")
      var statuses = data.appearance_action_status || ({})
      if (!previewOnly) {
        root.inventoryError = ""
      }
      fonts = entries.fonts || []
      themes = (entries.themes || []).filter(function(entry) { return entry.selectable })
      unlockDesigns = (entries.unlocks || []).filter(function(entry) { return entry.selectable })
      backgrounds = (entries.backgrounds || []).filter(function(entry) { return entry.selectable }).map(function(entry) {
        var copy = Object.assign({}, entry)
        var source = String(entry.source || "")
        var themeName = source.match(/\/themes\/([^/]+)\/backgrounds\//)
        var userThemeName = source.match(/\/omarchy\/backgrounds\/([^/]+)\//)
        var collection = themeName ? themeName[1] : (userThemeName ? userThemeName[1] : "")
        if (collection) collection = collection.replace(/[-_]+/g, " ").replace(/\b\w/g, function(letter) { return letter.toUpperCase() })
        copy.label = entry.name + (collection ? " — " + collection : "")
        return copy
      })
      icons = (entries.icons || []).filter(function(entry) { return entry.selectable })
      var resetIconSelection = !inventoryLoaded
      if (!previewOnly) {
        appearanceActionStatuses = statuses
        root.observedTheme = String((statuses.theme || {}).observedValue || "")
        fontUndoAvailable = data.global_font_undo_available === true
        if (!lastAppliedThemeSetThisSession && statuses.theme && statuses.theme.expectedValue)
          lastAppliedTheme = String(statuses.theme.expectedValue)
      }

      function idFor(records, name) {
        var entry = records.find(function(item) { return item.name === name })
        return entry ? entry.id : ""
      }

      if (!inventoryLoaded) {
        selectedSystemFontId = (data.preferences && data.preferences.systemFontId) || (fonts.length ? fonts[0].id : "")
        selectedTerminalFontId = (data.preferences && data.preferences.terminalFontId)
          || (fonts.length ? fonts[0].id : "")
        selectedSystemSize = 12
        selectedTerminalSize = 12
        if (data.preferences && Number.isInteger(data.preferences.systemFontSizePt)
            && data.preferences.systemFontSizePt >= 6 && data.preferences.systemFontSizePt <= 48)
          selectedSystemSize = data.preferences.systemFontSizePt
        if (data.preferences && Number.isInteger(data.preferences.terminalFontSizePt)
            && data.preferences.terminalFontSizePt >= 6 && data.preferences.terminalFontSizePt <= 48)
          selectedTerminalSize = data.preferences.terminalFontSizePt
        selectedThemeMode = "automatic"
        selectedOpacity = data.desiredAppearance && Number.isInteger(data.desiredAppearance.opacity)
          ? data.desiredAppearance.opacity : -1
        selectedFleaOpacity = data.desiredAppearance && Number.isInteger(data.desiredAppearance.fleaOpacity)
          ? data.desiredAppearance.fleaOpacity : -1
        var savedBlur = data.desiredAppearance && data.desiredAppearance.blur
        selectedBlur = typeof savedBlur === "boolean" ? (savedBlur ? "on" : "off") : "keep"
        var savedTheme = data.desiredAppearance && data.desiredAppearance.theme
        if (savedTheme) {
          selectedThemeMode = savedTheme.mode
          selectedLightThemeId = idFor(themes, savedTheme.light)
          selectedDarkThemeId = idFor(themes, savedTheme.dark)
        } else {
          var activeTheme = (statuses.theme || {}).observedValue
          selectedLightThemeId = idFor(themes, activeTheme) || (themes.length ? themes[0].id : "")
          selectedDarkThemeId = selectedLightThemeId
        }
        var activeUnlock = (statuses.unlock || {}).observedValue
        var initialUnlock = unlockDesigns.find(function(entry) { return entry.name === activeUnlock }) || unlockDesigns[0]
        selectedUnlockId = initialUnlock ? initialUnlock.id : ""
        selectedUnlockPreview = initialUnlock ? initialUnlock.preview || "" : ""
        var activeBackground = (statuses.background || {}).observedValue
        var preferredBackground = backgrounds.find(function(entry) { return entry.source === activeBackground })
        selectedBackgroundId = preferredBackground ? preferredBackground.id : (backgrounds.length ? backgrounds[0].id : "")
        if (!previewOnly) inventoryLoaded = true
      }
      if (!previewOnly && root.refreshFontSelection) {
        selectedSystemFontId = (data.preferences || {}).systemFontId || selectedSystemFontId
        selectedTerminalFontId = (data.preferences || {}).terminalFontId || selectedTerminalFontId
        selectedSystemSize = (data.preferences || {}).systemFontSizePt || selectedSystemSize
        selectedTerminalSize = (data.preferences || {}).terminalFontSizePt || selectedTerminalSize
        root.refreshFontSelection = false
      }
      root.adoptIconSelection(data.desiredAppearance && data.desiredAppearance.icons,
        (statuses.icons || {}).observedValue, resetIconSelection)
      if (previewOnly) root.previewCacheLoaded = true
    } catch (e) {
      if (!previewOnly) root.inventoryError = "Could not refresh the catalog. Your selections are kept; try opening the panel again."
    }
  }

  component Caption: Text {
    color: root.popupForeground
    font.family: root.fontFamily
    font.pixelSize: root.controlFontPixelSize
    wrapMode: Text.Wrap
    textFormat: Text.PlainText
  }
  component FieldLabel: Caption { color: root.labelColor; font.weight: Font.Medium; font.pixelSize: root.controlFontPixelSize + 2 }
  component Divider: Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: root.lineColor }
  component ActionButton: Controls.Button {
    id: action
    property bool selected: false
    property bool primary: false
    property bool quiet: false
    property bool round: false
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    onActiveFocusChanged: if (activeFocus) root.revealControl(action)
    implicitHeight: root.selectorHeight + 6
    implicitWidth: Math.max(round ? implicitHeight : 72, contentItem.implicitWidth + 24)
    leftPadding: 12; rightPadding: 12
    Accessible.name: text
    contentItem: Text {
      text: action.text; textFormat: Text.PlainText
      font.family: root.fontFamily; font.pixelSize: root.controlFontPixelSize
      font.weight: action.primary || action.selected ? Font.DemiBold : Font.Normal
      color: action.primary ? root.popupBackground : root.popupForeground
      opacity: action.enabled ? 1 : 0.5
      horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
      elide: Text.ElideRight
    }
    background: Rectangle {
      radius: action.round ? height / 2 : 3
      color: action.primary ? root.accentColor : (action.selected || action.hovered || action.down ? Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.09)) : "transparent")
      border.width: action.activeFocus ? 2 : 1
      border.color: action.activeFocus || action.selected ? root.accentColor : (action.quiet && !action.hovered ? "transparent" : root.lineColor)
      opacity: action.enabled ? 1 : 0.45
    }
  }
  component Picker: Controls.ComboBox {
    id: picker
    Layout.fillWidth: true
    implicitHeight: root.selectorHeight + 6
    font.family: root.fontFamily; font.pixelSize: root.controlFontPixelSize
    textRole: "name"; valueRole: "id"
    focusPolicy: Qt.StrongFocus
    onActiveFocusChanged: if (activeFocus) root.revealControl(picker)
    hoverEnabled: true
    leftPadding: 12; rightPadding: 32
    Accessible.name: accessibleLabel
    property string accessibleLabel: "Selection"
    background: Rectangle {
      color: root.surfaceColor; radius: 3
      border.color: picker.activeFocus || picker.hovered ? root.accentColor : root.lineColor
      border.width: picker.activeFocus ? 2 : 1
      opacity: picker.enabled ? 1 : 0.45
    }
    contentItem: Text {
      text: picker.displayText; textFormat: Text.PlainText
      color: root.popupForeground; opacity: picker.enabled ? 1 : 0.5
      font: picker.font; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
    }
    indicator: Text {
      x: picker.width - width - 12; y: (picker.height - height) / 2
      text: "⌄"; color: root.mutedColor; font.family: root.fontFamily; font.pixelSize: root.controlFontPixelSize
    }
    delegate: Controls.ItemDelegate {
      required property var modelData
      required property int index
      width: picker.width
      text: String(modelData[picker.textRole] || "")
      font: picker.font
      highlighted: picker.highlightedIndex === index
      contentItem: Text {
        text: parent.text; textFormat: Text.PlainText; font: picker.font
        color: root.popupForeground; elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter
      }
      background: Rectangle { color: parent.highlighted ? Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.12)) : root.popupBackground }
    }
    popup: Controls.Popup {
      y: picker.height + 4; width: picker.width
      height: Math.min(contentItem.implicitHeight + 8, Math.max(100, Math.min(300, panel.availableCardHeight - 100)))
      padding: 4
      background: Rectangle { color: root.popupBackground; border.color: root.lineColor; radius: 3 }
      contentItem: ListView {
        implicitHeight: contentHeight
        clip: true; model: picker.popup.visible ? picker.delegateModel : null
        currentIndex: picker.highlightedIndex
        Controls.ScrollIndicator.vertical: Controls.ScrollIndicator {}
      }
    }
  }
  // Native TextInput/TextField subscribes to Wayland clipboard changes even
  // when hidden. Use key events and plain display text; never access clipboard.
  component SearchField: Controls.Control {
    id: input
    property string text: ""
    property string placeholderText: ""
    property int cursorPosition: text.length
    property bool allSelected: false
    signal textEdited()
    signal accepted()
    function clear() { text = ""; cursorPosition = 0; allSelected = false }
    function edit(value, position) {
      text = value
      cursorPosition = position
      allSelected = false
      textEdited()
    }
    onTextChanged: { cursorPosition = Math.min(cursorPosition, text.length); allSelected = false }
    onActiveFocusChanged: if (activeFocus) root.revealControl(input)
    implicitHeight: root.selectorHeight + 6
    focusPolicy: Qt.StrongFocus
    font.family: root.fontFamily; font.pixelSize: root.controlFontPixelSize
    leftPadding: 12; rightPadding: 12
    Accessible.role: Accessible.EditableText
    Accessible.description: "Type an application name. Clipboard paste is unavailable. Control+A selects all."
    background: Rectangle { color: input.allSelected ? root.accentColor : root.surfaceColor; radius: 3; border.color: input.activeFocus ? root.accentColor : root.lineColor; border.width: input.activeFocus ? 2 : 1 }
    contentItem: Item {
      clip: true
      TextMetrics { id: prefix; font: input.font; text: input.text.slice(0, input.cursorPosition) }
      Text {
        id: display
        x: -Math.max(0, prefix.advanceWidth - parent.width + 3)
        height: parent.height
        textFormat: Text.PlainText
        text: input.text || input.placeholderText
        font: input.font
        color: input.allSelected ? root.popupBackground : (input.text ? root.popupForeground : root.mutedColor)
        verticalAlignment: Text.AlignVCenter
      }
      Rectangle {
        x: display.x + prefix.advanceWidth
        anchors.verticalCenter: parent.verticalCenter
        width: 1; height: input.font.pixelSize + 3
        visible: input.activeFocus && !input.allSelected
        color: root.popupForeground
      }
    }
    MouseArea { anchors.fill: parent; onClicked: { input.forceActiveFocus(); input.cursorPosition = input.text.length } }
    Keys.onPressed: function(event) {
      if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab || event.key === Qt.Key_Escape) { event.accepted = false; return }
      event.accepted = true
      if (event.modifiers & Qt.ControlModifier) {
        if (event.key === Qt.Key_A) input.allSelected = true
        return
      }
      if (event.modifiers & (Qt.AltModifier | Qt.MetaModifier)) return
      if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { input.accepted(); return }
      if (event.key === Qt.Key_Home) { input.cursorPosition = 0; input.allSelected = false; return }
      if (event.key === Qt.Key_End) { input.cursorPosition = input.text.length; input.allSelected = false; return }
      if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
        input.cursorPosition = Math.max(0, Math.min(input.text.length, input.cursorPosition + (event.key === Qt.Key_Left ? -1 : 1)))
        input.allSelected = false; return
      }
      var before = input.allSelected ? "" : input.text.slice(0, input.cursorPosition)
      var after = input.allSelected ? "" : input.text.slice(input.cursorPosition)
      if (event.key === Qt.Key_Backspace) { input.edit(before.slice(0, -1) + after, Math.max(0, before.length - 1)); return }
      if (event.key === Qt.Key_Delete) { input.edit(before + (input.allSelected ? "" : after.slice(1)), before.length); return }
      if (event.text && !/[\x00-\x1f\x7f]/.test(event.text) && before.length + after.length + event.text.length <= 256)
        input.edit(before + event.text + after, before.length + event.text.length)
    }
  }
  component ResultNotice: ColumnLayout {
    id: notice
    property string kind: ""
    property var result: root.sectionResults[kind] || ({})
    property bool expanded: false
    visible: !!result.state && result.state !== "saved"
    spacing: 4
    RowLayout {
      Layout.fillWidth: true
      Caption {
        Layout.fillWidth: true; Layout.maximumWidth: root.textColumnWidth
        text: notice.result.state === "working" ? "Saving settings…" : notice.result.state === "error" ? "Last action: could not complete" : notice.result.state === "pending" ? "Last action: saved · attention needed" : "Last action: settings saved"
        color: notice.result.state === "error" || notice.result.state === "pending" ? root.warningColor : root.mutedColor
        font.pixelSize: Math.max(11, root.controlFontPixelSize - 1)
      }
      ActionButton { quiet: true; text: notice.expanded ? "Hide details" : "Details"; onClicked: notice.expanded = !notice.expanded }
    }
    Caption { Layout.fillWidth: true; Layout.maximumWidth: root.textColumnWidth; visible: notice.expanded; text: notice.result.detail || ""; color: root.mutedColor; font.pixelSize: Math.max(11, root.controlFontPixelSize - 1) }
  }
  component ThemeSampleText: Text {
    required property var sample
    color: sample.foreground
    font.family: sample.systemFamily
    font.pixelSize: sample.sampleSize
    textFormat: Text.PlainText
    elide: Text.ElideRight
  }
  component ThemeExample: Rectangle {
    id: example
    property bool terminal: false
    property var preview: ({})
    readonly property color foreground: preview.foreground || root.popupForeground
    readonly property color background: preview.background || root.surfaceColor
    readonly property color accent: preview.accent || foreground
    readonly property color chrome: Qt.tint(background, Qt.rgba(foreground.r, foreground.g, foreground.b, 0.07))
    readonly property color rule: Qt.tint(background, Qt.rgba(foreground.r, foreground.g, foreground.b, 0.18))
    readonly property int sampleSize: Math.max(11, Math.round(root.controlFontPixelSize * 0.8))
    readonly property string systemFamily: root.entryFor(root.fonts, root.selectedSystemFontId).name || root.fontFamily
    readonly property string terminalFamily: root.entryFor(root.fonts, root.selectedTerminalFontId).name || "monospace"
    Layout.fillWidth: true
    implicitHeight: exampleContent.implicitHeight + 2
    color: background; border.color: rule; radius: 3; clip: true
    Accessible.role: Accessible.Graphic
    Accessible.name: terminal ? "Terminal theme example" : "Application theme example"

    ColumnLayout {
      id: exampleContent
      anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
      anchors.margins: 1; spacing: 0
      Rectangle {
        Layout.fillWidth: true; implicitHeight: example.sampleSize + 16
        color: example.chrome
        RowLayout {
          anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8
          ThemeSampleText { sample: example; Layout.fillWidth: true; text: example.terminal ? "Terminal" : "Application"; font.weight: Font.Medium }
          ThemeSampleText { sample: example; text: "−  □  ×" }
        }
      }
      ColumnLayout {
        Layout.fillWidth: true; spacing: 0; visible: !example.terminal && !!example.preview.background
        ThemeSampleText { sample: example; Layout.fillWidth: true; Layout.margins: 8; text: "File    Edit    View    Go    Help" }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: example.rule }
        RowLayout {
          Layout.fillWidth: true; Layout.leftMargin: 8; Layout.rightMargin: 8; Layout.topMargin: 6; Layout.bottomMargin: 6; spacing: 10
          Rectangle {
            implicitWidth: tabLabel.implicitWidth + 18; implicitHeight: tabLabel.implicitHeight + 10
            color: example.chrome; radius: 2
            ThemeSampleText { id: tabLabel; sample: example; anchors.centerIn: parent; text: "Projects  ×" }
            Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 2; color: example.accent }
          }
          ThemeSampleText { sample: example; Layout.fillWidth: true; text: "‹  ›    ~/Projects" }
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: example.rule }
        RowLayout {
          Layout.fillWidth: true; spacing: 0
          ColumnLayout {
            Layout.preferredWidth: example.width * 0.35; Layout.margins: 8; spacing: 5
            ThemeSampleText { sample: example; Layout.fillWidth: true; text: "Places"; font.weight: Font.DemiBold }
            ThemeSampleText { sample: example; Layout.fillWidth: true; text: "Home Folder" }
            ThemeSampleText { sample: example; Layout.fillWidth: true; text: "Documents" }
          }
          Rectangle { Layout.fillHeight: true; implicitWidth: 1; color: example.rule }
          ColumnLayout {
            Layout.fillWidth: true; Layout.margins: 8; spacing: 5
            ThemeSampleText { sample: example; Layout.fillWidth: true; text: "Name"; font.weight: Font.DemiBold }
            ThemeSampleText { sample: example; Layout.fillWidth: true; text: "src/" }
            ThemeSampleText { sample: example; Layout.fillWidth: true; text: "preview.py" }
          }
        }
      }
      Text {
        Layout.fillWidth: true; Layout.margins: 10
        visible: example.terminal && !!example.preview.background
        font.family: example.terminalFamily; font.pixelSize: example.sampleSize
        color: example.foreground; textFormat: Text.RichText
        wrapMode: Text.NoWrap; clip: true
        text: "<font color='" + example.accent + "'>~/Projects</font> $ python"
          + "<br>&gt;&gt;&gt; theme = <font color='" + ((example.preview.swatches || [])[2] || example.foreground) + "'>&quot;My desktop&quot;</font>"
          + "<br>&gt;&gt;&gt; <font color='" + ((example.preview.swatches || [])[4] || example.foreground) + "'>preview</font>(theme)"
          + "<br>My desktop"
          + "<br>&gt;&gt;&gt; ▌"
      }
      ThemeSampleText {
        sample: example
        Layout.fillWidth: true; Layout.margins: 10
        visible: !example.preview.background; text: "Preview unavailable"
      }
    }
  }
  component ThemeChoice: ColumnLayout {
    id: choice
    property string heading: ""
    property bool light: false
    property string selectedId: light ? root.selectedLightThemeId : root.selectedDarkThemeId
    readonly property var entry: root.entryFor(root.themes, selectedId)
    readonly property var preview: entry.preview || ({})
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: 8
    RowLayout {
      Layout.fillWidth: true
      FieldLabel { text: choice.heading; Layout.fillWidth: true }
      Caption { objectName: choice.light ? "lightThemeActiveBadge" : "darkThemeActiveBadge"; text: "Active now"; visible: !!choice.entry.name && choice.entry.name === root.observedTheme; color: root.mutedColor; font.pixelSize: Math.max(11, root.controlFontPixelSize - 2) }
    }
    Picker {
      accessibleLabel: choice.heading; model: root.themes; textRole: "displayName"
      currentIndex: root.themes.findIndex(function(entry) { return entry.id === choice.selectedId })
      displayText: currentIndex >= 0 ? currentText : "Select theme"
      onActivated: function(index) { if (choice.light) root.selectedLightThemeId = root.themes[index].id; else root.selectedDarkThemeId = root.themes[index].id }
    }
    ColumnLayout {
      objectName: choice.light ? "lightThemePreview" : "darkThemePreview"
      Layout.fillWidth: true; spacing: 8
      ThemeExample {
        objectName: choice.light ? "lightApplicationThemePreview" : "darkApplicationThemePreview"
        preview: choice.preview
      }
      ThemeExample {
        objectName: choice.light ? "lightTerminalThemePreview" : "darkTerminalThemePreview"
        terminal: true; preview: choice.preview
      }
    }
  }
  component FontChoice: ColumnLayout {
    id: choice
    property bool terminal: false
    readonly property string selectedId: terminal ? root.selectedTerminalFontId : root.selectedSystemFontId
    readonly property int selectedSize: terminal ? root.selectedTerminalSize : root.selectedSystemSize
    readonly property string selectedFamily: root.catalogName(root.fonts, selectedId)
    Layout.fillWidth: true; Layout.alignment: Qt.AlignTop; spacing: 12
    FieldLabel { text: choice.terminal ? "Terminals" : "System applications" }
    Picker {
      objectName: choice.terminal ? "terminalFontPicker" : "systemFontPicker"
      accessibleLabel: choice.terminal ? "Terminal font family" : "System font family"
      model: choice.terminal ? root.terminalFonts : root.fonts
      currentIndex: model.findIndex(function(entry) { return entry.id === choice.selectedId })
      displayText: currentIndex >= 0 ? currentText : choice.selectedFamily || "Select font"
      onActivated: function(index) { if (choice.terminal) root.selectedTerminalFontId = model[index].id; else root.selectedSystemFontId = model[index].id }
    }
    RowLayout {
      Layout.fillWidth: true
      Caption { text: "Size"; color: root.mutedColor; Layout.fillWidth: true }
      Picker {
        objectName: choice.terminal ? "terminalSizePicker" : "systemSizePicker"
        accessibleLabel: choice.terminal ? "Terminal font size" : "System font size"
        Layout.fillWidth: false; Layout.preferredWidth: 110
        model: root.fontSizes
        currentIndex: root.fontSizes.findIndex(function(entry) { return entry.id === choice.selectedSize })
        displayText: choice.selectedSize + " pt"
        onActivated: function(index) { if (choice.terminal) root.selectedTerminalSize = root.fontSizes[index].id; else root.selectedSystemSize = root.fontSizes[index].id }
      }
    }
    Rectangle {
      Layout.fillWidth: true; implicitHeight: Math.max(158, choice.selectedSize * 96 / 72 * 2.6 + 48)
      color: root.surfaceColor; border.color: root.lineColor; radius: 3; clip: true
      ColumnLayout {
        anchors.fill: parent; anchors.margins: 16; spacing: 8
        Text {
          objectName: choice.terminal ? "terminalFontPreview" : "systemFontPreview"
          Layout.fillWidth: true
          text: choice.terminal ? "> Hello, world!\n0123456789  {} []" : "A place for everything.\nAa Bb Cc  0123456789"
          font.family: choice.selectedFamily || root.fontFamily
          font.pointSize: choice.selectedSize
          color: root.popupForeground; elide: Text.ElideRight
          maximumLineCount: 2; wrapMode: Text.Wrap
        }
        Item { Layout.fillHeight: true }
        Caption { Layout.fillWidth: true; text: choice.selectedFamily ? choice.selectedFamily + " · " + choice.selectedSize + " pt" : "Choose a font"; color: root.mutedColor; font.pixelSize: Math.max(11, root.controlFontPixelSize - 2); elide: Text.ElideRight; maximumLineCount: 1 }
      }
    }
    ColumnLayout {
      Layout.fillWidth: true; visible: choice.terminal
    Controls.CheckBox {
      id: monoFilter
      Layout.fillWidth: true; Layout.minimumWidth: 0
      objectName: choice.terminal ? "monospaceFilter" : "systemMonospaceFilter"
      onActiveFocusChanged: if (activeFocus) root.revealControl(monoFilter)
      visible: choice.terminal
      text: "Only show monospaced fonts"
      checked: root.onlyMonospacedTerminalFonts
      onToggled: root.onlyMonospacedTerminalFonts = checked
      font.family: root.fontFamily; font.pixelSize: root.controlFontPixelSize - 1
      indicator: Rectangle {
        x: monoFilter.leftPadding
        y: (monoFilter.height - height) / 2
        width: 18; height: 18; radius: 2
        color: monoFilter.checked ? root.accentColor : root.surfaceColor
        border.color: monoFilter.activeFocus || monoFilter.checked ? root.accentColor : root.mutedColor
        border.width: monoFilter.activeFocus ? 2 : 1
        Text { anchors.centerIn: parent; text: "✓"; visible: monoFilter.checked; color: root.popupBackground; font.family: root.fontFamily; font.pixelSize: 14; font.bold: true }
      }
      contentItem: Text { text: parent.text; font: parent.font; color: root.popupForeground; leftPadding: parent.indicator.width + 8; verticalAlignment: Text.AlignVCenter; wrapMode: Text.Wrap }
    }
      ActionButton { objectName: "undoFontsButton"; text: "Undo fonts"; quiet: true; Layout.alignment: Qt.AlignRight; visible: root.fontUndoAvailable; onClicked: root.undoGlobalFonts() }
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: true
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(840)
    contentHeight: panel.fittedContentHeight(Math.max(600, root.controlFontPixelSize * 45))

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      // This panel uses native controls, rather than the shell's cursor-driven
      // navigation signals. Leave Tab, arrows and typing to those controls.
      blocked: true
      Keys.onEscapePressed: function(event) { root.close(); event.accepted = true }

      Controls.Pane {
        anchors.fill: parent
        padding: 0
        background: null
        palette.window: root.popupBackground
        palette.base: root.popupBackground
        palette.alternateBase: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.06))
        palette.button: root.popupBackground
        palette.windowText: root.popupForeground
        palette.text: root.popupForeground
        palette.buttonText: root.popupForeground
        palette.placeholderText: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.75))
        palette.brightText: root.popupBackground
        palette.highlight: root.popupForeground
        palette.highlightedText: root.popupBackground
        palette.light: Qt.lighter(root.popupBackground, 1.1)
        palette.midlight: Qt.lighter(root.popupBackground, 1.05)
        palette.mid: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.3))
        palette.dark: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.5))
        palette.shadow: root.popupForeground
        palette.disabled.windowText: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.65))
        palette.disabled.text: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.65))
        palette.disabled.buttonText: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.65))

      ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 14
        RowLayout {
          Layout.fillWidth: true; spacing: 8
          ColumnLayout {
            spacing: 4
            RowLayout {
              spacing: 6
              Text { text: "Look"; color: root.brandColor; font.family: root.fontFamily; font.pixelSize: root.controlFontPixelSize * 1.65; font.weight: Font.DemiBold }
              Text { text: "& Feel"; color: root.accentColor; font.family: root.fontFamily; font.pixelSize: root.controlFontPixelSize * 1.65; font.weight: Font.DemiBold }
              Caption { text: "v0.3.8"; color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 2; Layout.alignment: Qt.AlignBottom; Layout.bottomMargin: 3 }
            }
            Caption { text: "Your desktop, in one place"; color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1 }
          }
          Item { Layout.fillWidth: true }
          ActionButton { text: "?"; round: true; implicitWidth: implicitHeight; Accessible.name: "Look and Feel help"; onClicked: helpDialog.open() }
        }
        RowLayout {
          Layout.fillWidth: true; spacing: 8; uniformCellSizes: true
          ActionButton { objectName: "tabAppearance"; text: "Appearance"; selected: root.activeTab === 0; Layout.fillWidth: true; onClicked: root.selectTab(0) }
          ActionButton { objectName: "tabFonts"; text: "Fonts"; selected: root.activeTab === 1; Layout.fillWidth: true; onClicked: root.selectTab(1) }
          ActionButton { objectName: "tabApplications"; text: "Applications" + (root.attentionItems.length ? " · " + root.attentionItems.length : ""); selected: root.activeTab === 2; Layout.fillWidth: true; onClicked: root.selectTab(2) }
        }
        Divider {}
        Flickable {
          id: contentViewport
          objectName: "contentViewport"
          Layout.fillWidth: true; Layout.fillHeight: true
          contentWidth: width; contentHeight: content.implicitHeight
          clip: true; boundsBehavior: Flickable.StopAtBounds
          interactive: contentHeight > height
          Controls.ScrollBar.vertical: Controls.ScrollBar { policy: contentViewport.contentHeight > contentViewport.height ? Controls.ScrollBar.AlwaysOn : Controls.ScrollBar.AlwaysOff }
          Column {
            id: content
            width: contentViewport.width - 12
            spacing: 16
            ColumnLayout {
              objectName: "appearancePage"
              width: parent.width; visible: root.activeTab === 0
              enabled: root.inventoryLoaded && !root.busy; spacing: 16
              RowLayout {
                Layout.fillWidth: true; spacing: 6
                ActionButton { objectName: "undoThemeButton"; text: contentViewport.width < 620 ? "Undo" : "Undo theme"; Accessible.name: "Undo theme"; quiet: true; visible: !!(root.appearanceActionStatuses.theme || {}).undoAvailable; onClicked: root.undoAppearanceAction("theme") }
                Item { Layout.fillWidth: true }
                FieldLabel { text: "Mode"; Layout.rightMargin: 8 }
                Repeater {
                  model: ["Automatic", "Light", "Dark"]
                  ActionButton {
                    required property int index; required property string modelData
                    text: modelData; selected: root.selectedThemeMode === ["automatic", "light", "dark"][index]
                    onClicked: root.selectedThemeMode = ["automatic", "light", "dark"][index]
                  }
                }
              }
              GridLayout {
                Layout.fillWidth: true; columns: width < 620 ? 1 : 2
                columnSpacing: 20; rowSpacing: 18; uniformCellWidths: true
                ThemeChoice { light: true; heading: "Light theme" }
                ThemeChoice { light: false; heading: "Dark theme" }
              }
              Caption { Layout.fillWidth: true; Layout.maximumWidth: root.appearanceTextWidth; text: "Automatic follows sunrise and sunset at the place set in Omarchy's Weather settings, while automatic repair is on. Choose your town there; automatic location detection is not saved."; color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1; visible: root.selectedThemeMode === "automatic" }
              RowLayout {
                Layout.fillWidth: true
                FieldLabel { text: "Automatic repair"; Layout.fillWidth: true }
                ActionButton { objectName: "repairToggle"; text: root.hostWidget && root.hostWidget.repairEnabled ? "On" : "Off"; selected: root.hostWidget && root.hostWidget.repairEnabled; enabled: !!root.hostWidget && root.hostWidget.repairSettingLoaded; Accessible.name: "Toggle automatic repair"; onClicked: root.hostWidget.setRepairEnabled(!root.hostWidget.repairEnabled) }
              }
              Caption { Layout.fillWidth: true; Layout.maximumWidth: root.appearanceTextWidth; text: "On: repair managed settings and follow sunrise/sunset. Off: pause repair and day/night switching; the shell font binding stays active. Background status checks also pause."; color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1 }
              Caption { Layout.fillWidth: true; Layout.maximumWidth: root.appearanceTextWidth; visible: !!root.hostWidget && !!root.hostWidget.repairSettingError; text: root.hostWidget ? root.hostWidget.repairSettingError : ""; color: root.warningColor }
              ColumnLayout {
                id: screensaverControls
                objectName: "screensaverControls"
                Layout.fillWidth: true; spacing: 8
                readonly property var host: root.hostWidget
                readonly property bool ready: !!host && host.screensaverLoaded
                RowLayout {
                  Layout.fillWidth: true
                  FieldLabel { text: "Screensaver"; Layout.fillWidth: true }
                  ActionButton { objectName: "screensaverToggle"; text: screensaverControls.ready && screensaverControls.host.screensaverEnabled ? "On" : "Off"; selected: screensaverControls.ready && screensaverControls.host.screensaverEnabled; enabled: screensaverControls.ready; Accessible.name: "Toggle themed screensaver"; onClicked: screensaverControls.host.setScreensaver(!screensaverControls.host.screensaverEnabled, screensaverControls.host.screensaverIdleSeconds, screensaverControls.host.screensaverEffect) }
                }
                RowLayout {
                  Layout.fillWidth: true; spacing: 12
                  Picker {
                    objectName: "screensaverIdlePicker"
                    Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.maximumWidth: 260
                    accessibleLabel: "Screensaver starts after"
                    enabled: screensaverControls.ready
                    model: root.screensaverIdleChoices
                    currentIndex: screensaverControls.ready ? root.screensaverIdleChoices.findIndex(function(entry) { return entry.id === screensaverControls.host.screensaverIdleSeconds }) : -1
                    onActivated: function(index) { screensaverControls.host.setScreensaver(screensaverControls.host.screensaverEnabled, root.screensaverIdleChoices[index].id, screensaverControls.host.screensaverEffect) }
                  }
                  Picker {
                    id: screensaverEffectPicker
                    objectName: "screensaverEffectPicker"
                    Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.maximumWidth: 220
                    accessibleLabel: "Screensaver effect"
                    enabled: screensaverControls.ready
                    model: root.screensaverEffectChoices
                    currentIndex: screensaverControls.ready ? root.screensaverEffectChoices.findIndex(function(entry) { return entry.id === screensaverControls.host.screensaverEffect }) : -1
                    onActivated: function(index) { screensaverControls.host.setScreensaver(screensaverControls.host.screensaverEnabled, screensaverControls.host.screensaverIdleSeconds, root.screensaverEffectChoices[index].id) }
                  }
                  ActionButton { objectName: "screensaverPreview"; text: "Preview"; quiet: true; enabled: screensaverControls.ready; Accessible.name: "Preview screensaver"; onClicked: screensaverControls.host.previewScreensaver(screensaverEffectPicker.currentValue || screensaverControls.host.screensaverEffect) }
                }
                Caption { Layout.fillWidth: true; Layout.maximumWidth: root.appearanceTextWidth; text: "Starts when you have been idle for the chosen time, in colours from the active theme. Waking it locks the screen; Preview just closes. On also turns off Omarchy's own screensaver; Off restores it if the plugin turned it off. Stay Awake pauses it. Omarchy's idle lock is separate: if it locks first, the screensaver does not start."; color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1 }
                Caption { Layout.fillWidth: true; Layout.maximumWidth: root.appearanceTextWidth; visible: !!screensaverControls.host && !!screensaverControls.host.screensaverError; text: screensaverControls.host ? screensaverControls.host.screensaverError : ""; color: root.warningColor }
              }
              ColumnLayout {
                Layout.fillWidth: true; spacing: 8
                GridLayout {
                  id: terminalControlsGrid
                  Layout.fillWidth: true; Layout.maximumWidth: 492; Layout.alignment: Qt.AlignLeft
                  columns: width < 480 ? 1 : 2; columnSpacing: 12; rowSpacing: 12
                  ColumnLayout {
                    Layout.fillWidth: true; spacing: 8
                    RowLayout {
                      Layout.fillWidth: true
                      FieldLabel { text: "Terminal opacity"; Layout.fillWidth: true }
                      ActionButton { objectName: "undoOpacityButton"; text: "Undo"; Accessible.name: "Undo opacity"; quiet: true; visible: !!(root.appearanceActionStatuses.opacity || {}).undoAvailable; onClicked: root.undoAppearanceAction("opacity") }
                    }
                    Picker {
                      id: terminalOpacityPicker
                      objectName: "terminalOpacityPicker"
                      Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.maximumWidth: 240
                      accessibleLabel: "Terminal opacity"
                      model: root.opacityChoices
                      currentIndex: root.opacityChoices.findIndex(function(entry) { return entry.id === root.selectedOpacity })
                      onActivated: function(index) { root.selectedOpacity = root.opacityChoices[index].id }
                    }
                  }
                  ColumnLayout {
                    id: terminalBlurColumn
                    Layout.fillWidth: true; spacing: 8
                    RowLayout {
                      Layout.fillWidth: true
                      FieldLabel { text: "Terminal blur"; Layout.fillWidth: true }
                      ActionButton { objectName: "undoBlurButton"; text: "Undo"; Accessible.name: "Undo blur"; quiet: true; visible: !!(root.appearanceActionStatuses.blur || {}).undoAvailable; onClicked: root.undoAppearanceAction("blur") }
                    }
                    Picker {
                      id: terminalBlurPicker
                      objectName: "terminalBlurPicker"
                      Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.maximumWidth: 240
                      accessibleLabel: "Terminal blur"
                      model: root.blurChoices
                      currentIndex: root.blurChoices.findIndex(function(entry) { return entry.id === root.selectedBlur })
                      onActivated: function(index) { root.selectedBlur = root.blurChoices[index].id }
                    }
                  }
                }
                Caption {
                  Layout.fillWidth: true
                  Layout.maximumWidth: root.appearanceTextWidth
                  Layout.alignment: Qt.AlignLeft
                  color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1
                  text: "70% opacity means 30% transparency. Blur softens the background behind terminals. Coloured prompt backgrounds stay opaque."
                }
                ResultNotice { Layout.fillWidth: true; kind: "opacity" }
                ResultNotice { Layout.fillWidth: true; kind: "blur" }
                RowLayout {
                  Layout.fillWidth: true; Layout.maximumWidth: 492; spacing: 12
                  ColumnLayout {
                    Layout.fillWidth: true; spacing: 8
                    RowLayout {
                      Layout.fillWidth: true
                      FieldLabel { text: "App opacity"; Layout.fillWidth: true }
                      ActionButton { objectName: "undoFleaOpacityButton"; text: "Undo"; Accessible.name: "Undo App opacity"; quiet: true; visible: !!(root.appearanceActionStatuses.fleaOpacity || {}).undoAvailable; onClicked: root.undoAppearanceAction("fleaOpacity") }
                    }
                    Picker {
                      id: fleaOpacityPicker
                      objectName: "fleaOpacityPicker"
                      Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.maximumWidth: 240
                      accessibleLabel: "App opacity"
                      model: root.opacityChoices
                      currentIndex: root.opacityChoices.findIndex(function(entry) { return entry.id === root.selectedFleaOpacity })
                      onActivated: function(index) { root.selectedFleaOpacity = root.opacityChoices[index].id }
                    }
                  }
                }
                Caption {
                  Layout.fillWidth: true; Layout.maximumWidth: root.appearanceTextWidth
                  color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1
                  text: "For apps without an opacity setting of their own: Flea, and MailCraft while its theme follows the appearance file. Backgrounds only; text and icons stay opaque. A window opened before transparency was set may need reopening."
                }
                ResultNotice { Layout.fillWidth: true; kind: "fleaOpacity" }
              }
              ResultNotice { Layout.fillWidth: true; kind: "theme" }
              Divider {}
              GridLayout {
                Layout.fillWidth: true; columns: width < 620 ? 1 : 2
                columnSpacing: 20; rowSpacing: 18; uniformCellWidths: true
                ColumnLayout {
                  Layout.fillWidth: true; spacing: 8
                  RowLayout { Layout.fillWidth: true; FieldLabel { text: "Background"; Layout.fillWidth: true } ActionButton { text: "Undo"; quiet: true; visible: !!(root.appearanceActionStatuses.background || {}).undoAvailable; Accessible.name: "Undo background"; onClicked: root.undoAppearanceAction("background") } }
                  Picker { accessibleLabel: "Background"; model: root.backgrounds; textRole: "label"; currentIndex: root.backgrounds.findIndex(function(entry) { return entry.id === root.selectedBackgroundId }); displayText: currentIndex >= 0 ? currentText : "Select background"; onActivated: function(index) { root.selectedBackgroundId = root.backgrounds[index].id } }
                  Rectangle {
                    objectName: "wallpaperPreview"
                    Layout.fillWidth: true; implicitHeight: 110; color: root.surfaceColor; border.color: root.lineColor; radius: 3; clip: true
                    Image {
                      id: wallpaperImage
                      anchors.fill: parent; anchors.margins: 1
                      source: root.fileUrl(root.entryFor(root.backgrounds, root.selectedBackgroundId).source)
                      sourceSize.width: 600; sourceSize.height: 240
                      asynchronous: true; fillMode: Image.PreserveAspectCrop
                    }
                    Caption { anchors.centerIn: parent; text: "Preview unavailable"; visible: wallpaperImage.status === Image.Error || wallpaperImage.status === Image.Null; color: root.mutedColor }
                  }
                  ResultNotice { Layout.fillWidth: true; kind: "background" }
                }
                ColumnLayout {
                  Layout.fillWidth: true; Layout.alignment: Qt.AlignTop; spacing: 8
                  RowLayout { Layout.fillWidth: true; FieldLabel { text: "Icons"; Layout.fillWidth: true } ActionButton { text: "Undo"; quiet: true; visible: !!(root.appearanceActionStatuses.icons || {}).undoAvailable; Accessible.name: "Undo icons"; onClicked: root.undoAppearanceAction("icons") } }
                  Picker { accessibleLabel: "Icon theme"; model: root.icons; textRole: "displayName"; currentIndex: root.icons.findIndex(function(entry) { return entry.id === root.selectedIconId }); displayText: currentIndex >= 0 ? currentText : "Keep current icons"; onActivated: function(index) { root.selectedIconId = root.icons[index].id } }
                  Rectangle {
                    objectName: "iconPreview"
                    Layout.fillWidth: true; implicitHeight: 110; color: root.surfaceColor; border.color: root.lineColor; radius: 3
                    readonly property var samples: root.entryFor(root.icons, root.selectedIconId).previewIcons || []
                    Row {
                      anchors.centerIn: parent; spacing: 24
                      Repeater { model: parent.parent.samples; Image { required property var modelData; width: 40; height: 40; sourceSize.width: 64; sourceSize.height: 64; source: root.fileUrl(modelData.source); fillMode: Image.PreserveAspectFit; asynchronous: true } }
                    }
                    Caption { anchors.centerIn: parent; text: "No icon samples available"; visible: parent.samples.length === 0; color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1 }
                  }
                  ResultNotice { Layout.fillWidth: true; kind: "icons" }
                }
              }
              Divider {}
              RowLayout {
                Layout.fillWidth: true
                FieldLabel { text: "Boot unlock artwork"; Layout.fillWidth: true }
                ActionButton { objectName: "undoBootArtworkButton"; text: "Undo"; Accessible.name: "Undo boot artwork"; quiet: true; visible: !root.omarchySplashActive && !!(root.appearanceActionStatuses.unlock || {}).undoAvailable; onClicked: root.undoAppearanceAction("unlock") }
              }
              Caption {
                objectName: "omarchySplashNotice"
                Layout.fillWidth: true; Layout.maximumWidth: root.appearanceTextWidth
                visible: root.omarchySplashActive
                text: "Omarchy now draws the boot unlock screen itself and colours it from the active theme. Look & Feel updates those colours when it applies a theme; it no longer changes the boot artwork."
                color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1
              }
              ColumnLayout {
                objectName: "unlockExamples"
                visible: !root.omarchySplashActive
                Layout.fillWidth: true; spacing: 8
                Picker {
                  objectName: "unlockDesignPicker"
                  accessibleLabel: "Boot unlock artwork"; model: root.unlockDesigns; textRole: "displayName"
                  currentIndex: root.unlockDesigns.findIndex(function(entry) { return entry.id === root.selectedUnlockId })
                  displayText: currentIndex >= 0 ? currentText : "No design selected"
                  enabled: root.unlockDesigns.length > 0
                  onActivated: function(index) { root.selectedUnlockId = root.unlockDesigns[index].id; root.selectedUnlockPreview = root.unlockDesigns[index].preview || ""; root.unlockSelectionChanged = true }
                }
                Rectangle {
                  objectName: "unlockPreviewCard"
                  Layout.fillWidth: true; implicitHeight: Math.max(140, Math.min(220, width * 9 / 16))
                  color: root.entryFor(root.unlockDesigns, root.selectedUnlockId).backgroundColor || root.surfaceColor; border.color: root.lineColor; radius: 3; clip: true
                  Image {
                    id: unlockImage
                    objectName: "unlockDesignPreview"
                    anchors.centerIn: parent; width: parent.width * 0.72; height: parent.height * 0.65
                    source: root.fileUrl(root.selectedUnlockPreview)
                    sourceSize.width: 960; sourceSize.height: 540
                    fillMode: Image.PreserveAspectFit; asynchronous: true; cache: true
                    Accessible.role: Accessible.Graphic
                    Accessible.name: "Boot unlock artwork example"
                  }
                  Caption {
                    anchors.centerIn: parent; width: parent.width - 24
                    horizontalAlignment: Text.AlignHCenter; color: root.mutedColor
                    visible: unlockImage.status !== Image.Ready
                    text: !root.unlockDesigns.length ? "No unlock artwork available" : unlockImage.status === Image.Loading ? "Loading artwork…" : "Preview unavailable"
                  }
                }
                Caption { Layout.fillWidth: true; Layout.maximumWidth: root.appearanceTextWidth; text: "Applying or undoing boot artwork requires administrator approval."; color: root.mutedColor }
              }
              RowLayout {
                Layout.fillWidth: true
                visible: !!(root.appearanceActionStatuses.unlock || {}).recoveryAvailable
                ActionButton {
                  objectName: "recoverBootArtworkButton"
                  text: "Recover boot artwork"
                  quiet: true
                  onClicked: root.runAppearanceAction("unlock", ["recover-unlock"])
                }
              }
              ResultNotice { Layout.fillWidth: true; kind: "unlock" }
            }
            ColumnLayout {
              objectName: "fontsPage"
              width: parent.width; visible: root.activeTab === 1; enabled: root.inventoryLoaded && !root.busy; spacing: 18
              Caption { Layout.fillWidth: true; Layout.maximumWidth: root.textColumnWidth; text: "Two fonts. One consistent desktop."; color: root.mutedColor }
              GridLayout { Layout.fillWidth: true; columns: width < 620 ? 1 : 2; uniformCellWidths: true; columnSpacing: 24; rowSpacing: 24; FontChoice { terminal: false } FontChoice { terminal: true } }
              Divider {}
              ResultNotice { Layout.fillWidth: true; kind: "fonts" }
            }
            ColumnLayout {
              objectName: "applicationsPage"
              width: parent.width; visible: root.activeTab === 2; spacing: 16
              FieldLabel { Layout.fillWidth: true; Layout.maximumWidth: root.textColumnWidth; text: "Audit Applications not Automatically Configured by the Plugin" }
              RowLayout {
                Layout.fillWidth: true
                SearchField { id: manualAppField; Layout.fillWidth: true; enabled: !root.busy; placeholderText: "Type app name, launcher, or package"; text: root.manualAppQuery; onTextEdited: { root.manualAppQuery = text; root.manualAppStatus = "" } onAccepted: root.inspectManualApp(); Accessible.name: "Application to audit" }
                ActionButton { text: root.manualAppActionRunning ? "Auditing…" : "Audit app"; enabled: !root.busy && root.manualAppQuery.trim().length >= 2; onClicked: root.inspectManualApp() }
              }
              Caption { Layout.fillWidth: true; Layout.maximumWidth: root.textColumnWidth; visible: !!root.manualAppStatus; text: root.manualAppStatus; color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1 }
              ActionButton { text: "Clear Audits"; quiet: true; enabled: !root.busy; onClicked: root.clearManualAudit() }
              Divider {}
              FieldLabel { text: root.attentionItems.length ? "Needs your attention" : "Application settings" }
              Caption { Layout.fillWidth: true; Layout.maximumWidth: root.textColumnWidth; visible: !root.attentionItems.length; text: "No pending actions reported. Saved settings do not verify each application's appearance."; color: root.mutedColor }
              Repeater {
                model: root.attentionItems
                Rectangle {
                  required property var modelData
                  Layout.fillWidth: true; implicitHeight: attentionRow.implicitHeight + 20
                  color: root.surfaceColor; border.color: root.lineColor; radius: 3
                  ColumnLayout {
                    id: attentionRow; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 10; spacing: 5
                    Caption { Layout.fillWidth: true; Layout.maximumWidth: Math.max(0, root.textColumnWidth - 10); text: modelData.app + " · " + root.actionTitle(modelData.action); color: root.warningColor; font.weight: Font.Medium }
                    Caption { Layout.fillWidth: true; Layout.maximumWidth: Math.max(0, root.textColumnWidth - 10); text: modelData.reason; color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1 }
                    ActionButton { objectName: "noticeGotIt"; text: "Got it"; quiet: true; visible: !!modelData.notice; enabled: !root.noticeDismissRunning; onClicked: root.dismissNotice(modelData.notice) }
                  }
                }
              }
              Caption { Layout.fillWidth: true; Layout.maximumWidth: root.textColumnWidth; visible: !!root.globalApplyStatus; text: root.globalApplyStatus; color: root.applyFailed ? root.warningColor : root.mutedColor; font.pixelSize: root.controlFontPixelSize - 1 }
            }
          }
        }
        Divider {}
        RowLayout {
          id: footer
          objectName: "panelFooter"
          Layout.fillWidth: true; spacing: 12
          ColumnLayout {
            id: footerStatus
            Layout.preferredWidth: root.textColumnWidth; Layout.minimumWidth: 0; Layout.maximumWidth: root.textColumnWidth; spacing: 4
            Caption {
              Layout.fillWidth: true
              visible: text.length > 0
              text: !root.inventoryLoaded && !root.inventoryError ? "Loading settings…" : root.globalApplyRunning ? root.globalApplyStatus : root.applyFailed ? (root.globalApplyCurrentStep ? "Apply stopped at " + root.globalApplyStepName(root.globalApplyCurrentStep) : "Choose the missing settings") : root.attentionItems.length ? root.attentionItems.length + " action" + (root.attentionItems.length === 1 ? " needs" : "s need") + " attention" : ""
              color: root.applyFailed || root.attentionItems.length ? root.warningColor : root.popupForeground
              font.pixelSize: root.controlFontPixelSize - 1
            }
            Caption { Layout.fillWidth: true; text: root.globalApplyRunning ? "Completed steps remain saved if a later step stops." : "Save your work and close all open applications before applying changes. APPLY CHANGES saves your selections from all three tabs."; color: root.mutedColor; font.pixelSize: root.controlFontPixelSize - 2 }
          }
          Item { Layout.fillWidth: true }
          ActionButton { text: "Review"; quiet: true; visible: root.attentionItems.length > 0 || root.applyFailed; onClicked: root.selectTab(2) }
          ActionButton { objectName: "applyChangesButton"; text: root.globalApplyRunning ? "Applying…" : "APPLY CHANGES"; primary: true; enabled: !root.busy && root.inventoryLoaded; onClicked: root.applyAllSelectedSettings() }
        }
      }

      Controls.Dialog {
        font.family: root.fontFamily
        palette.window: root.popupBackground
        palette.base: root.popupBackground
        palette.alternateBase: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.06))
        palette.button: root.popupBackground
        palette.windowText: root.popupForeground
        palette.text: root.popupForeground
        palette.buttonText: root.popupForeground
        palette.placeholderText: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.75))
        palette.brightText: root.popupBackground
        palette.highlight: root.popupForeground
        palette.highlightedText: root.popupBackground
        palette.light: Qt.lighter(root.popupBackground, 1.1)
        palette.midlight: Qt.lighter(root.popupBackground, 1.05)
        palette.mid: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.3))
        palette.dark: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.5))
        palette.shadow: root.popupForeground
        palette.disabled.windowText: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.65))
        palette.disabled.text: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.65))
        palette.disabled.buttonText: Qt.tint(root.popupBackground, Qt.rgba(root.popupForeground.r, root.popupForeground.g, root.popupForeground.b, 0.65))

        id: helpDialog
        title: "Look & Feel help"
        modal: true
        anchors.centerIn: parent
        width: Math.min(660, panel.availableCardWidth - 40)
        height: Math.min(620, panel.availableCardHeight - 40)
        standardButtons: Controls.Dialog.Close
        contentItem: Controls.ScrollView {
          clip: true
          Column {
            width: parent.width
            spacing: 12
            Text {
              width: parent.width
              text: "APPLY CHANGES"
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              font.weight: Font.DemiBold
            }
            Text {
              width: parent.width
              text: "Save your work before applying. For “Close, then click APPLY CHANGES”, fully close the application, click APPLY CHANGES while it remains closed, and reopen it only after the settings are saved. Do not rely on restarting the app alone to complete the pending profile update. For “Reopen to see changes”, the settings are already saved: fully quit and reopen the application. Qt integration may require signing out and back in. Check Applications for pending actions. Switching tabs keeps your draft selections. APPLY CHANGES uses selections from every tab. Changed boot artwork is applied last and requests administrator approval. If a step fails, later steps stop; completed steps remain applied and can be undone with their section's Undo control. Section results describe the last action; Details expands the full message."
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              wrapMode: Text.Wrap
            }
            Text {
              width: parent.width
              text: "FONTS"
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              font.weight: Font.DemiBold
            }
            Text {
              width: parent.width
              text: "System font family and size set the shared GTK and Omarchy shell font targets. Terminal font family and size set detected terminal configurations with verified adapters; discovery is not exhaustive. Only show monospaced fonts filters the terminal menu using installed font spacing metadata. It starts unchecked and keeps your current font selected until you choose another, even if that font is absent from the filtered menu. APPLY CHANGES uses both selections; Undo fonts restores the previous plugin font transaction. Supported running terminals receive a reload request. Some applications, including Betterbird when its interface and composition fonts need updating, must be fully closed before clicking APPLY CHANGES and kept closed until it finishes. Reopen them afterward. Other applications only need reopening after settings are saved; check Applications for the required action. Saving configuration does not verify every application's rendered fonts. Unresolved audits do not block other font changes."
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              wrapMode: Text.Wrap
            }
            Text {
              width: parent.width
              text: "THEME"
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              font.weight: Font.DemiBold
            }
            Text {
              width: parent.width
              text: "Choose Automatic, Light or Dark mode on the Appearance tab. With automatic repair on, Automatic follows local sunrise and sunset. Terminal opacity applies separately to installed Ghostty, Alacritty, Kitty, Foot and WezTerm. 100% is opaque; 70% is 30% transparent. Coloured prompt backgrounds remain opaque. Foot and Kitty may need to be fully quit and reopened. Automatic repair checks managed settings on startup and every 15 seconds, even with the panel closed, and may overwrite hand edits. Turning it off pauses repair, sunrise/sunset switching and background status checks; the shell font binding stays active. Undo theme restores the previous detected theme."
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              wrapMode: Text.Wrap
            }
            Text {
              width: parent.width
              text: "BOOT UNLOCK PREVIEW"
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              font.weight: Font.DemiBold
            }
            Text {
              width: parent.width
              text: "Boot unlock artwork is shown directly on the Appearance tab. Select a design to update the example. Changing the boot artwork requires administrator approval. Each current boot image is built and inspected before publication. Undo restores the saved boot files; it refuses if a system update or other change has replaced them. Boot colours are preserved. Signed/Secure Boot and custom boot layouts are currently unsupported. On Omarchy 4.6 and later, Omarchy draws the boot unlock screen itself (omarchy-splash): the artwork choice is hidden, and applying a theme updates the colours of the boot, login and shutdown screens instead."
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              wrapMode: Text.Wrap
            }
            Text {
              width: parent.width
              text: "BACKGROUND"
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              font.weight: Font.DemiBold
            }
            Text {
              width: parent.width
              text: "Choose a background on the Appearance tab. APPLY CHANGES applies the selection; its Undo control restores the previous background."
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              wrapMode: Text.Wrap
            }
            Text {
              width: parent.width
              text: "ICON THEME"
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              font.weight: Font.DemiBold
            }
            Text {
              width: parent.width
              text: "Icons use the selected installed theme across desktop, GTK and available Qt integrations. Undo icons restores the previous managed icon settings; unrelated font and palette edits are preserved. Applications with their own icon sets may not inherit desktop icons."
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              wrapMode: Text.Wrap
            }
            Text {
              width: parent.width
              text: "APPLICATION AUDIT"
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              font.weight: Font.DemiBold
            }
            Text {
              width: parent.width
              text: "Enter an application name, launcher, or package and select Audit app. The audit searches installed launchers and packages, then saves its result. A shared font control match identifies an existing GTK, Qt, or supported terminal font control; it does not verify the rendered font, apply fonts, add a new adapter, or register app-specific theme controls. A search may find multiple applications, an installed item without an identifiable launcher, no match, or no supported shared control. Unresolved audits do not block changes to supported targets. A more specific audit does not remove an earlier ambiguous result. Clear Audits removes all saved manual audit records, including supported ones, without undoing settings or removing automatic support. A search with no match saves no new record."
              color: root.popupForeground
              font.family: root.fontFamily
              font.pixelSize: root.controlFontPixelSize
              wrapMode: Text.Wrap
            }
          }
        }
      }
      }
    }
  }

  Component.onCompleted: root.refreshInventory()

  FileView {
    id: cachedPreviews
    path: root.previewCachePath
    printErrors: false
    onLoaded: root.adoptPreviewCache(text())
  }

  // The current theme can change through Automatic mode or outside this panel.
  // Watch the same readback file as appearance_actions; never infer current
  // state from the saved draft or the last transaction's expected value.
  FileView {
    id: observedThemeName
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme.name"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.adoptObservedThemeName(text())
    onLoadFailed: root.observedTheme = ""
  }

  BoundedProcess {
    id: inventoryProcess
    onCompleted: {
      if (resultExitCode === 0) root.adoptInventory(outputText)
      else root.inventoryError = "Could not refresh the catalog. Your selections are kept; try again."
    }
  }

  function finishAppearanceAction() {
    if (appearanceActionProcess.handled || !appearanceActionProcess.exitSeen
        || !appearanceActionProcess.stdoutFinished || !appearanceActionProcess.stderrFinished) return
    appearanceActionProcess.handled = true
    var code = appearanceActionProcess.resultExitCode
    if (code === 0) {
      var kind = root.appearanceActionKind
      try {
        var result = JSON.parse(String(appearanceActionProcess.outputText || "{}"))
        root.globalApplyStepSucceeded = (typeof result.rolledBack === "string" && result.rolledBack.length > 0)
          || (result.state === "already-current" && typeof result.after === "string" && result.after.length > 0)
          || (result.state === "committed" && typeof result.readback === "string" && result.readback.length > 0)
        if (!root.globalApplyStepSucceeded) throw new Error("Unrecognized appearance result")
        var message
        if (result.rolledBack) {
          if (kind === "theme") {
            root.lastAppliedTheme = String(result.restored || "")
            root.observedTheme = String(result.readback || result.restored || "")
            root.lastAppliedThemeSetThisSession = true
          }
          message = "Restored the previous " + (kind === "fleaOpacity" ? "App opacity" : kind) + " setting."
          if (kind === "theme") {
            var restoredTheme = String(result.restored || "").toLowerCase().replace(/_/g, "-")
            var restoredThemeEntry = root.themes.find(function(entry) { return String(entry.name).toLowerCase().replace(/_/g, "-") === restoredTheme })
            if (restoredThemeEntry) {
              root.selectedLightThemeId = restoredThemeEntry.id
              root.selectedDarkThemeId = restoredThemeEntry.id
            }
          } else if (kind === "background") {
            var restoredBackground = root.backgrounds.find(function(entry) { return entry.source === result.restored })
            if (restoredBackground) root.selectedBackgroundId = restoredBackground.id
          } else if (kind === "icons") {
            var restoredIcon = root.icons.find(function(entry) { return entry.name === result.restored })
            root.selectedIconId = restoredIcon ? restoredIcon.id : ""
          } else if (kind === "opacity") {
            root.selectedOpacity = Number.isInteger(result.savedPercent) ? result.savedPercent : -1
          } else if (kind === "fleaOpacity") {
            root.selectedFleaOpacity = Number.isInteger(result.savedPercent) ? result.savedPercent : -1
          } else if (kind === "blur") {
            root.selectedBlur = typeof result.savedBlur === "boolean" ? (result.savedBlur ? "on" : "off") : "keep"
          } else {
            var restoredUnlock = root.unlockDesigns.find(function(entry) { return String(entry.name).toLowerCase().replace(/_/g, "-") === String(result.restored || "").toLowerCase().replace(/_/g, "-") })
            if (restoredUnlock) { root.selectedUnlockId = restoredUnlock.id; root.selectedUnlockPreview = restoredUnlock.preview || "" }
          }
        } else if (result.state === "already-current") {
          if (kind === "theme") {
            root.lastAppliedTheme = String(result.after || "")
            root.observedTheme = String(result.after || "")
            root.lastAppliedThemeSetThisSession = true
          }
          message = kind === "theme" && result.applicationTransaction
            ? "The desktop theme was already active; application settings were reconciled."
            : "The selected " + kind + " is already active; no change was needed."
        } else if (kind === "theme") {
          root.lastAppliedTheme = String(result.readback || "")
          root.observedTheme = String(result.readback || "")
          root.lastAppliedThemeSetThisSession = true
          message = "Desktop theme changed; application configuration was saved and read back."
        } else if (kind === "icons") {
          message = "Icon settings saved and read back for desktop, GTK and available Qt integrations."
        } else if (kind === "opacity") {
          message = "Terminal opacity saved at " + result.opacityPercent + "%."
        } else if (kind === "fleaOpacity") {
          message = "Flea background opacity saved at " + result.opacityPercent + "%."
        } else if (kind === "blur") {
          message = "Terminal blur is " + (result.blurEnabled ? "On" : "Off") + "."
        } else if (kind === "background") {
          message = "Applied and verified the selected background."
        } else {
          message = "Applied and verified the selected boot unlock design."
        }
        if (kind === "theme") {
          var pending = (result.pendingApplications || []).slice()
          var failedReloads = ((result.runtimeRefresh || {}).terminalReload || {}).failed || []
          failedReloads.forEach(function(name) {
            if (!pending.some(function(item) { return item.app === name && item.action === "reload" }))
              pending.push({ app: name, action: "reload", reason: "Settings saved, but its running window could not be refreshed; reopen it." })
          })
          root.themeActionNeedsAttention = pending.length > 0
          if (pending.length) message += " " + pending.map(function(item) { return item.app + ": " + item.reason }).join(" ")
        }
        var messages = Object.assign({}, root.appearanceActionMessages)
        messages[kind] = message
        root.appearanceActionMessages = messages
        root.updateRestartApplications(result)
        if (kind === "theme") root.updatePending("theme", result)
        if (kind === "opacity") {
          root.updatePending("opacity", result)
          root.opacityActionNeedsAttention = (result.pendingApplications || []).length > 0
          if ((result.pendingApplications || []).length) message += " " + result.pendingApplications.map(function(item) { return item.app + ": " + item.reason }).join(" ")
        }
        if (kind === "fleaOpacity") {
          root.updatePending("fleaOpacity", result)
          root.fleaOpacityActionNeedsAttention = (result.pendingApplications || []).length > 0
          if (root.fleaOpacityActionNeedsAttention) message += " " + result.pendingApplications.map(function(item) { return item.app + ": " + item.reason }).join(" ")
        }
        if ((kind === "theme" || kind === "opacity" || kind === "icons" || kind === "blur" || kind === "fleaOpacity")
            && root.hostWidget && typeof root.hostWidget.sectionApplied === "function") root.hostWidget.sectionApplied(kind)
        root.setSectionResult(kind, (kind === "theme" && root.themeActionNeedsAttention) || (kind === "opacity" && root.opacityActionNeedsAttention) || (kind === "fleaOpacity" && root.fleaOpacityActionNeedsAttention) ? "pending" : "saved", message)
        if (kind === "unlock") root.unlockSelectionChanged = false
        root.appearanceAuditStatus = ""
        root.refreshInventory()
        Qt.callLater(root.runAppearanceAudit)
      } catch (e) {
        root.globalApplyStepSucceeded = false
        var errors = Object.assign({}, root.appearanceActionMessages)
        errors[kind] = "Appearance action completed, but its result could not be read."
        root.appearanceActionMessages = errors
      }
    } else {
      root.globalApplyStepSucceeded = false
      var errors = Object.assign({}, root.appearanceActionMessages)
      errors[root.appearanceActionKind] = appearanceActionProcess.errorText.trim()
        || "Appearance action failed."
      root.appearanceActionMessages = errors
    }
    if (code !== 0 || !root.globalApplyStepSucceeded)
      root.setSectionResult(root.appearanceActionKind, "error", root.appearanceActionMessages[root.appearanceActionKind])
    if (!root.globalApplyStepSucceeded && root.appearanceActionKind === "unlock") root.refreshInventory()
    root.appearanceActionRunning = false
    if (root.globalApplyRunning && root.globalApplyCurrentStep === root.appearanceActionKind) {
      var succeeded = code === 0 && root.globalApplyStepSucceeded
      var detail = root.appearanceActionMessages[root.appearanceActionKind]
      Qt.callLater(function() { root.finishGlobalApplyStep(succeeded, detail) })
    }
  }

  BoundedProcess {
    id: appearanceActionProcess
    // Authentication and boot rebuilds already allow 40 minutes in the helper.
    timeoutMs: root.appearanceActionKind === "unlock" ? 2430000 : 120000
    onCompleted: root.finishAppearanceAction()
  }

  BoundedProcess {
    id: globalFontProcess
    onCompleted: root.finishGlobalFontAction()
  }

  BoundedProcess {
    id: manualAppProcess
    onCompleted: root.finishManualAuditProcess(manualAppProcess, false)
  }

  BoundedProcess {
    id: noticeDismissProcess
    property string fingerprint: ""
    onCompleted: root.finishNoticeDismiss()
  }

  BoundedProcess {
    id: manualAuditClearProcess
    onCompleted: root.finishManualAuditProcess(manualAuditClearProcess, true)
  }

  BoundedProcess {
    id: appearanceAuditProcess
    onCompleted: {
      if (resultExitCode === 0) root.adoptAppearanceAudit(outputText)
      else root.appearanceAuditStatus = "The appearance audit could not be completed."
      root.appearanceAuditRunning = false
    }
  }
}
