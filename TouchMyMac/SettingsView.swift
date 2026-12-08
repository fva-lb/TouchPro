//
//  SettingsView.swift
//  TouchMyMac
//
//  Created by Sebastian Hueber on 03.02.23.
//

import SwiftUI
import TouchUpCore

private enum SettingsPane: String, CaseIterable, Identifiable {
    case general
    case gestures
    case tuning
    case diagnostics

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: return L("General")
        case .gestures: return L("Gestures")
        case .tuning: return L("Tuning")
        case .diagnostics: return L("Diagnostics")
        }
    }

    var subtitle: String {
        switch self {
        case .general: return L("Input and screen routing")
        case .gestures: return L("Gesture actions and mappings")
        case .tuning: return L("Thresholds and scrolling")
        case .diagnostics: return L("Debug and live status")
        }
    }

    var symbol: String {
        switch self {
        case .general: return "gearshape"
        case .gestures: return "hand.tap"
        case .tuning: return "slider.horizontal.3"
        case .diagnostics: return "stethoscope"
        }
    }
}

struct SettingsView: View {

    @ObservedObject var model: TouchMyMac
    @State private var selectedPane: SettingsPane = .general
    /// Which rows with sub-options are open (remembered between visits).
    @AppStorage("expandedSettingRows") private var expandedRowsRaw = ""

    static let diagnosticsDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .medium
        return formatter
    }()

    private var connectedScreenSelection: Binding<UInt> {
        Binding {
            model.connectedTouchscreen?.id ?? 0
        } set: { value in
            model.assignTouchscreen(toScreenWithID: value)
        }
    }

    private var scrollSpeedBinding: Binding<Double> {
        Binding {
            Double(model.scrollSpeedMultiplier)
        } set: { value in
            model.scrollSpeedMultiplier = CGFloat(value)
        }
    }

    private var pinchZoomSpeedBinding: Binding<Double> {
        Binding {
            Double(model.pinchZoomSpeed)
        } set: { value in
            model.pinchZoomSpeed = CGFloat(value)
        }
    }

    private var inertiaAmountBinding: Binding<Double> {
        Binding {
            Double(model.scrollInertiaVelocityMultiplier)
        } set: { value in
            model.scrollInertiaVelocityMultiplier = CGFloat(value)
        }
    }

    private var inertiaDecayBinding: Binding<Double> {
        Binding {
            Double(model.scrollInertiaDecelerationPerFrame)
        } set: { value in
            model.scrollInertiaDecelerationPerFrame = CGFloat(value)
        }
    }

    private var errorResistanceBinding: Binding<Double> {
        Binding {
            Double(model.errorResistance)
        } set: { value in
            model.errorResistance = NSInteger(Int(value))
        }
    }

    private var doubleClickDistanceBinding: Binding<Double> {
        Binding {
            Double(model.doubleClickDistance)
        } set: { value in
            model.doubleClickDistance = CGFloat(Int(value))
        }
    }

    private var languageBinding: Binding<AppLanguage> {
        Binding {
            model.appLanguage
        } set: { language in
            model.setAppLanguage(language)
        }
    }

    private var opensAtLoginBinding: Binding<Bool> {
        Binding {
            model.opensAtLogin
        } set: { enabled in
            model.setOpensAtLogin(enabled)
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            detailPane
        }
        .frame(minWidth: 780, maxWidth: .infinity, minHeight: 560, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("TouchPro")
                    .font(.title3.weight(.semibold))
                Text("Preferences")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 18)
            .padding(.top, 20)
            .padding(.bottom, 14)

            VStack(spacing: 4) {
                ForEach(SettingsPane.allCases) { pane in
                    paneButton(pane)
                }
            }
            .padding(.horizontal, 10)

            Spacer()
        }
        .frame(width: 210)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.45))
    }

    private func paneButton(_ pane: SettingsPane) -> some View {
        let isSelected = selectedPane == pane

        return Button {
            selectedPane = pane
        } label: {
            HStack(spacing: 10) {
                Image(systemName: pane.symbol)
                    .frame(width: 18)
                    .foregroundStyle(isSelected ? Color.accentColor : Color.primary)

                VStack(alignment: .leading, spacing: 2) {
                    Text(pane.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.primary)
                    Text(pane.subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? Color.accentColor.opacity(0.12) : Color.clear)
            )
            // A plain button only takes clicks on its drawn content; this makes the whole row hit-testable.
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var detailPane: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                pageHeader

                switch selectedPane {
                case .general:
                    generalPane
                case .gestures:
                    gesturesPane
                case .tuning:
                    tuningPane
                case .diagnostics:
                    diagnosticsPane
                }
            }
            .padding(24)
            .frame(maxWidth: 860, alignment: .leading)
        }
    }

    private var pageHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(selectedPane.title)
                .font(.system(size: 29, weight: .bold))
            Text(selectedPane.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var generalPane: some View {
        VStack(alignment: .leading, spacing: 18) {
            if !model.isAccessibilityAccessGranted {
                accessBanner
            }
            if model.isInputMonitoringNeeded {
                inputMonitoringBanner
            }

            SettingsGroup(title: "Input") {
                settingToggleRow(
                    labels: model.uiLabels(for: \.isPublishingMouseEventsEnabled),
                    isOn: $model.isPublishingMouseEventsEnabled
                )

                sectionDivider

                VStack(alignment: .leading, spacing: 8) {
                    SettingText(labels: model.uiLabels(for: \.connectedTouchscreen))

                    if model.connectedScreens.isEmpty {
                        Text("No connected touchscreen detected yet.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("", selection: connectedScreenSelection) {
                            ForEach(model.connectedScreens) { screen in
                                Text(screen.name).tag(screen.id)
                            }
                        }
                        .labelsHidden()
                        .frame(maxWidth: 320, alignment: .leading)
                    }
                }
                .padding(.vertical, 8)
            }

            SettingsGroup(title: "Language") {
                VStack(alignment: .leading, spacing: 8) {
                    SettingText(labels: (L("App Language"), L("The language of TouchPro's menus and settings.")))
                    Picker("", selection: languageBinding) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(language.title).tag(language)
                        }
                    }
                    .labelsHidden()
                    .frame(maxWidth: 320, alignment: .leading)

                    if model.languageNeedsRestart {
                        HStack(spacing: 10) {
                            Text(L("Restart TouchPro to use the new language."))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Button(L("Restart Now")) {
                                model.relaunch()
                            }
                            .controlSize(.small)
                        }
                    }
                }
                .padding(.vertical, 8)
            }

            SettingsGroup(title: "Startup") {
                VStack(alignment: .leading, spacing: 0) {
                    settingToggleRow(labels: model.uiLabels(for: \.opensAtLogin), isOn: opensAtLoginBinding)
                        .disabled(!model.canOpenAtLogin)
                    if let note = model.openAtLoginNote {
                        Text(note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.bottom, 8)
                    }
                }
            }
            .onAppear { model.refreshOpensAtLogin() }

            SettingsGroup(title: "Status") {
                settingValueRow("Accessibility", value: model.isAccessibilityAccessGranted ? L("Granted") : L("Missing"))
                sectionDivider
                settingValueRow("Input Monitoring", value: model.inputMonitoringStatusText)
                sectionDivider
                settingValueRow("Input Publishing", value: model.isPublishingMouseEventsEnabled ? L("Enabled") : L("Disabled"))
                sectionDivider
                settingValueRow("Touchscreen", value: model.connectionState.displayName)
                sectionDivider
                settingValueRow("Assigned Screen", value: model.connectedTouchscreen?.name ?? L("(Auto)"))
            }

            SettingsGroup(title: "About") {
                footer
            }
        }
    }

    /// Secondary click choices combined into one picker: bit 1 = two-finger tap, bit 2 = one-finger hold.
    private var secondaryClickMode: Binding<Int> {
        Binding(get: { (model.isSecondaryClickEnabled && !model.twoFingerTapClicksAtPointer ? 1 : 0) | (model.isLongHoldRightClickEnabled ? 2 : 0) },
                set: { value in
                    // When two fingers click at the pointer, they can't also right-click: only the hold is left.
                    model.isSecondaryClickEnabled = value & 1 != 0 && !model.twoFingerTapClicksAtPointer
                    model.isLongHoldRightClickEnabled = value & 2 != 0
                })
    }

    /// What moving two fingers does: 0 scroll, 1 move the pointer.
    private var twoFingerMoveMode: Binding<Int> {
        Binding(get: { model.twoFingersMovePointer ? 1 : 0 }, set: { model.twoFingersMovePointer = $0 == 1 })
    }

    /// What a two-finger tap does: 0 nothing, 1 right-click, 2 click where the pointer is. Right-click is only
    /// offered while the Mouse Right-Click setting includes the two-finger tap. Choosing the pointer click hands the
    /// right-click over to the one-finger hold.
    private var twoFingerTapMode: Binding<Int> {
        Binding(get: { model.twoFingerTapClicksAtPointer ? 2 : (model.isSecondaryClickEnabled ? 1 : 0) },
                set: { value in
                    model.twoFingerTapClicksAtPointer = value == 2
                    model.isSecondaryClickEnabled = value == 1
                    if value == 2 {
                        model.isLongHoldRightClickEnabled = true
                    }
                })
    }

    private var twoFingerTapOptions: [(Int, String)] {
        model.isSecondaryClickEnabled
            ? [(0, L("Off")), (1, L("Right-Click")), (2, L("Click at the Pointer"))]
            : [(0, L("Off")), (2, L("Click at the Pointer"))]
    }

    private var gesturesPane: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsGroup(title: "Gesture Toggles") {
                settingToggleRow(labels: model.uiLabels(for: \.isMagnificationEnabled), isOn: $model.isMagnificationEnabled)
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.isThreeFingerSwipeEnabled), isOn: $model.isThreeFingerSwipeEnabled)
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.isThreeFingerSwipeSpacesEnabled), isOn: $model.isThreeFingerSwipeSpacesEnabled,
                                 expansion: model.isThreeFingerSwipeSpacesEnabled ? disclosure("threeFingerSpaces") : nil)
                nestedRows(isVisible: model.isThreeFingerSwipeSpacesEnabled && disclosure("threeFingerSpaces").wrappedValue) {
                    sectionDivider
                    settingToggleRow(labels: model.uiLabels(for: \.isThreeFingerSwipeInverted), isOn: $model.isThreeFingerSwipeInverted)
                }
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.isFourFingerSwipeUpKeyboardEnabled), isOn: $model.isFourFingerSwipeUpKeyboardEnabled)
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.isFourFingerPinchAppsEnabled), isOn: $model.isFourFingerPinchAppsEnabled)
            }

            SettingsGroup(title: "Remote Mouse Pointer") {
                pickerRow(labels: model.uiLabels(for: \.twoFingerTapClicksAtPointer),
                          selection: twoFingerTapMode,
                          options: twoFingerTapOptions)
                sectionDivider
                pickerRow(labels: model.uiLabels(for: \.twoFingersMovePointer),
                          selection: twoFingerMoveMode,
                          options: [(0, L("Scroll")), (1, L("Move the Pointer"))])
                sectionDivider
                pickerRow(labels: (L("Mouse Right-Click"),
                                   model.twoFingerTapClicksAtPointer
                                   ? L("How to right-click with a finger: hold one finger still for one second (not on sliders, scroll bars or title bars). Two fingers click at the pointer instead.")
                                   : L("How to right-click with a finger: tap with two fingers at once (like a Mac trackpad), hold one finger still for one second (not on sliders, scroll bars or title bars), or both.")),
                          selection: secondaryClickMode,
                          options: model.twoFingerTapClicksAtPointer
                              ? [(0, L("Off")), (2, L("One-Finger Hold (1 s)"))]
                              : [(0, L("Off")), (1, L("Two-Finger Tap")), (2, L("One-Finger Hold (1 s)")), (3, L("Both"))])
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.isRemoteClickEnabled), isOn: $model.isRemoteClickEnabled,
                                 expansion: model.isRemoteClickEnabled ? disclosure("remoteClick") : nil)
                nestedRows(isVisible: model.isRemoteClickEnabled && disclosure("remoteClick").wrappedValue) {
                    sectionDivider
                    pickerRow(labels: model.uiLabels(for: \.remoteClickKeys), selection: $model.remoteClickKeys,
                              options: [(0, "Control + Option"), (1, "Control + Command"), (2, "Option + Command"),
                                        (3, "Control + Shift"), (4, "Control + Option + Command")])
                }
            }

            SettingsGroup(title: "Shortcut Mapping") {
                pickerRow(labels: model.uiLabels(for: \.pointerToggleFingerCount), selection: $model.pointerToggleFingerCount,
                          options: [(0, L("Off")), (3, L("3 fingers, hold 1 second")), (4, L("4 fingers, hold 1 second")), (5, L("5 fingers, quick hold"))])
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.fiveFingerHoldShortcutSpec),
                                 isOn: model.pointerToggleFingerCount == 5 ? .constant(false) : $model.isFiveFingerHoldShortcutEnabled)
                    .disabled(model.pointerToggleFingerCount == 5)
                if model.pointerToggleFingerCount == 5 {
                    Text(L("Off while five fingers show or hide the pointer. Choose another gesture above to use it."))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                }
                nestedRows(isVisible: model.pointerToggleFingerCount != 5 && model.isFiveFingerHoldShortcutEnabled) {
                    shortcutField(placeholder: "fn", text: $model.fiveFingerHoldShortcutSpec, hint: L("Example: fn or cmd+shift"))
                }
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.fourFingerSwipeLeftSequenceSpec), isOn: $model.isFourFingerSwipeLeftSequenceEnabled)
                nestedRows(isVisible: model.isFourFingerSwipeLeftSequenceEnabled) {
                    shortcutField(placeholder: "cmd+a, delete", text: $model.fourFingerSwipeLeftSequenceSpec, hint: L("Example: cmd+a, delete"))
                }
            }
        }
    }

    private var tuningPane: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsGroup(title: "Touch Timing") {
                sliderRow(
                    labels: model.uiLabels(for: \.holdDuration),
                    value: $model.holdDuration,
                    range: 0.2...1.0,
                    step: 0.05,
                    currentText: { String(format: L("Current %.2f s"), $0) },
                    minText: L("0.20 s"),
                    maxText: L("1.00 s")
                )
                sectionDivider
                sliderRow(
                    labels: model.uiLabels(for: \.doubleClickDistance),
                    value: doubleClickDistanceBinding,
                    range: 0...8,
                    step: 1,
                    currentText: { String(format: L("Current %d mm"), Int($0)) },
                    minText: "0 mm",
                    maxText: "8 mm"
                )
            }

            SettingsGroup(title: "Pointer") {
                settingToggleRow(labels: model.uiLabels(for: \.isDirectDeliveryEnabled), isOn: $model.isDirectDeliveryEnabled,
                                 expansion: !model.isDirectDeliveryEnabled ? disclosure("directTouch") : nil)
                nestedRows(isVisible: !model.isDirectDeliveryEnabled && disclosure("directTouch").wrappedValue) {
                    sectionDivider
                    settingToggleRow(labels: model.uiLabels(for: \.isPointerFollowingWhileScrolling), isOn: $model.isPointerFollowingWhileScrolling,
                                     expansion: model.isPointerFollowingWhileScrolling ? disclosure("pointerFollows") : nil)
                    nestedRows(isVisible: model.isPointerFollowingWhileScrolling && disclosure("pointerFollows").wrappedValue) {
                        sectionDivider
                        settingToggleRow(labels: model.uiLabels(for: \.isPointerHiddenWhenFollowScrolling), isOn: $model.isPointerHiddenWhenFollowScrolling)
                    }
                }
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.isCursorAlwaysHidden), isOn: $model.isCursorAlwaysHidden)
            }

            SettingsGroup(title: "Scroll") {
                sliderRow(
                    labels: model.uiLabels(for: \.scrollSpeedMultiplier),
                    value: scrollSpeedBinding,
                    range: 0.5...3.0,
                    step: 0.1,
                    currentText: { String(format: L("Current %.1fx"), $0) },
                    minText: "0.5x",
                    maxText: "3.0x"
                )
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.isScrollInertiaEnabled), isOn: $model.isScrollInertiaEnabled,
                                 expansion: model.isScrollInertiaEnabled ? disclosure("inertia") : nil)
                nestedRows(isVisible: model.isScrollInertiaEnabled && disclosure("inertia").wrappedValue) {
                    sectionDivider
                    sliderRow(
                        labels: model.uiLabels(for: \.scrollInertiaVelocityMultiplier),
                        value: inertiaAmountBinding,
                        range: 0.5...2.0,
                        step: 0.05,
                        currentText: { String(format: L("Current %.2fx"), $0) },
                        minText: "0.5x",
                        maxText: "2.0x"
                    )
                    sectionDivider
                    sliderRow(
                        labels: model.uiLabels(for: \.scrollInertiaDecelerationPerFrame),
                        value: inertiaDecayBinding,
                        range: 0.85...0.99,
                        step: 0.005,
                        currentText: { String(format: L("Current %.3f"), $0) },
                        minText: "0.850",
                        maxText: "0.990"
                    )
                }
            }

            SettingsGroup(title: "Zoom") {
                sliderRow(
                    labels: model.uiLabels(for: \.pinchZoomSpeed),
                    value: pinchZoomSpeedBinding,
                    range: 1.0...3.0,
                    step: 0.1,
                    currentText: { String(format: L("Current %.1fx"), $0) },
                    minText: "1.0x",
                    maxText: "3.0x",
                    disabled: !model.isMagnificationEnabled,
                    disabledHint: "Turn on Magnification under Gestures to adjust this."
                )
            }

            SettingsGroup(title: "Reliability") {
                sliderRow(
                    labels: model.uiLabels(for: \.errorResistance),
                    value: errorResistanceBinding,
                    range: 0...10,
                    step: 1,
                    currentText: { String(format: L("Current %d"), Int($0)) },
                    minText: "0",
                    maxText: "10"
                )
                sectionDivider
                settingToggleRow(labels: model.uiLabels(for: \.ignoreOriginTouches), isOn: $model.ignoreOriginTouches)
            }
        }
    }

    private var diagnosticsPane: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsGroup(title: "Actions") {
                actionRow(title: "Grant Accessibility Access", action: model.grantAccessibilityAccess)
                sectionDivider
                actionRow(title: "Grant Input Monitoring Access", action: model.grantInputMonitoringAccess)
                sectionDivider
                actionRow(title: "Restart Input Pipeline", action: model.restartInputPipeline)
                sectionDivider
                actionRow(title: "Refresh Touch Connection", action: model.refreshTouchConnection)
                sectionDivider
                actionRow(title: "Reset Diagnostics", action: model.resetDiagnostics)
                sectionDivider
                actionRow(title: "Open Fullscreen Test Environment") {
                    (NSApp.delegate as? AppDelegate)?.showDebugOverlay()
                }
            }

            SettingsGroup(title: "Live Diagnostics") {
                diagnosticsTextLine("Status", model.suggestedBlocker())
                diagnosticsTextLine("Accessibility (Cached)", model.isAccessibilityAccessGranted ? "Granted" : "Missing")
                diagnosticsTextLine("Accessibility (Live)", model.accessibilityTrustedNow ? "Granted" : "Missing")
                diagnosticsTextLine("Input Monitoring", model.inputMonitoringStatusText)
                diagnosticsTextLine("Input Enabled", model.isPublishingMouseEventsEnabled ? "Yes" : "No")
                diagnosticsTextLine("Connection", "\(model.connectionState) · \(model.touchscreenDeviceName ?? "no device")")
                diagnosticsTextLine("Connected Screens", "\(model.connectedScreens.count)")
                diagnosticsTextLine("Assigned Screen", model.connectedTouchscreen?.name ?? "(Auto)")
                diagnosticsTextLine("Touch Reports", "\(model.touchUpdateCount)")
                diagnosticsTextLine("Last Active Touches", "\(model.lastActiveTouchCount)")
                diagnosticsTextLine("Gesture Decisions", "\(model.gestureDecisionCount)")
                diagnosticsTextLine("Current Gesture", model.currentGestureName)
                diagnosticsTextLine("Current Action", model.currentActionName)
                diagnosticsTextLine("Last Gesture -> Action", "\(model.lastGestureName) -> \(model.lastActionName)")
                diagnosticsTextLine("Input Frame", "\(model.inputProcessFrameID)")
                diagnosticsTextLine("Input Active Touches", "\(model.inputActiveTouchCount)")
                diagnosticsTextLine("3F Session", model.threeFingerTracking ? "Active" : "Idle")
                diagnosticsTextLine("3F Triggered", model.threeFingerTriggered ? "Yes" : "No")
                diagnosticsTextLine("3F Touches / Upward", "\(model.threeFingerTouchCount) / \(model.threeFingerUpwardTouchCount)")
                diagnosticsTextLine("3F Travel V / H", String(format: "%.1f / %.1f mm", model.threeFingerVerticalTravelMM, model.threeFingerHorizontalTravelMM))
                diagnosticsTextLine("HID Connect / Disconnect", "\(model.hidConnectCount) / \(model.hidDisconnectCount)")
                diagnosticsTextLine("Last Touch Update", formatDate(model.lastTouchUpdateAt))

                if !model.diagnosticsEvents.isEmpty {
                    sectionDivider
                    eventBlock(title: "Recent Diagnostics", events: Array(model.diagnosticsEvents.prefix(8)))
                }

                if !model.recentGestureEvents.isEmpty {
                    sectionDivider
                    eventBlock(title: "Recent Gesture Stream", events: Array(model.recentGestureEvents.prefix(10)))
                }
            }

        }
    }

    private var accessBanner: some View {
        permissionBanner(
            title: L("Accessibility Access Required"),
            message: L("TouchPro needs Accessibility access before macOS will accept the injected mouse and keyboard events."),
            action: model.grantAccessibilityAccess
        )
    }

    private var inputMonitoringBanner: some View {
        permissionBanner(
            title: L("Input Monitoring Access Required"),
            message: L("macOS won't let TouchPro read this touchscreen without Input Monitoring. Turn it on in System Settings → Privacy & Security → Input Monitoring."),
            action: model.grantInputMonitoringAccess
        )
    }

    private func permissionBanner(title: String, message: String, action: @escaping () -> Void) -> some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("Grant Access", action: action)
                .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
        )
    }

    /// The open/closed state of a row's sub-options, kept by name.
    private func disclosure(_ key: String) -> Binding<Bool> {
        Binding(
            get: { Set(expandedRowsRaw.split(separator: ",").map(String.init)).contains(key) },
            set: { open in
                var keys = Set(expandedRowsRaw.split(separator: ",").map(String.init))
                if open { keys.insert(key) } else { keys.remove(key) }
                expandedRowsRaw = keys.sorted().joined(separator: ",")
            }
        )
    }

    /// The little arrow in front of a row that has sub-options, like a disclosure triangle.
    @ViewBuilder
    private func disclosureArrow(_ expansion: Binding<Bool>?) -> some View {
        if let expansion {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) { expansion.wrappedValue.toggle() }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .rotationEffect(.degrees(expansion.wrappedValue ? 90 : 0))
                    .frame(width: 14, height: 18)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(expansion.wrappedValue ? L("Hide options") : L("Show options"))
        }
    }

    private func settingToggleRow(labels: (title: String, description: String), isOn: Binding<Bool>, expansion: Binding<Bool>? = nil) -> some View {
        HStack(alignment: .top, spacing: 14) {
            SettingText(labels: labels)
            Spacer(minLength: 12)
            Toggle("", isOn: isOn)
                .labelsHidden()
        }
        .padding(.vertical, 8)
        .overlay(alignment: .topLeading) { disclosureArrow(expansion).offset(x: -15, y: 10) }
    }

    /// Options that only make sense inside another one: indented under it, with a line on the left, shown only while it applies.
    @ViewBuilder
    private func nestedRows<Content: View>(isVisible: Bool, @ViewBuilder content: () -> Content) -> some View {
        if isVisible {
            VStack(alignment: .leading, spacing: 0) {
                content()
            }
            .padding(.leading, 16)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color.accentColor.opacity(0.35))
                    .frame(width: 3)
                    .padding(.vertical, 6)
            }
        }
    }

    private func pickerRow(labels: (title: String, description: String), selection: Binding<Int>, options: [(Int, String)], expansion: Binding<Bool>? = nil) -> some View {
        HStack(alignment: .top, spacing: 14) {
            SettingText(labels: labels)
            Spacer(minLength: 12)
            Picker("", selection: selection) {
                ForEach(options, id: \.0) { option in
                    Text(option.1).tag(option.0)
                }
            }
            .labelsHidden()
            .frame(width: 190)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .topLeading) { disclosureArrow(expansion).offset(x: -15, y: 10) }
    }

    /// Just the text field and its hint, for rows whose title sits on a switch above.
    private func shortcutField(placeholder: String, text: Binding<String>, hint: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField(placeholder, text: text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 12, weight: .regular, design: .monospaced))
            Text(hint)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }

    private func shortcutFieldRow(labels: (title: String, description: String), placeholder: String, text: Binding<String>, hint: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SettingText(labels: labels)
            TextField(placeholder, text: text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 12, weight: .regular, design: .monospaced))
            Text(hint)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }

    private func sliderRow(labels: (title: String, description: String), value: Binding<Double>, range: ClosedRange<Double>, step: Double, currentText: @escaping (Double) -> String, minText: String, maxText: String, disabled: Bool = false,
                           disabledHint: String = "Enable Scroll Inertia to adjust this.") -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SettingText(labels: labels)

            Slider(value: value, in: range, step: step)
                .disabled(disabled)

            HStack {
                Text(minText)
                Spacer()
                Text(currentText(value.wrappedValue))
                Spacer()
                Text(maxText)
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            if disabled {
                Text(L(disabledHint))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
        .opacity(disabled ? 0.55 : 1)
    }

    private func settingValueRow(_ title: String, value: String) -> some View {
        HStack {
            Text(L(title))
                .font(.body)
            Spacer()
            Text(value)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }

    private func actionRow(title: String, action: @escaping () -> Void) -> some View {
        Button(L(title), action: action)
            .buttonStyle(.plain)
            .foregroundStyle(Color.accentColor)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
    }

    @ViewBuilder
    private func diagnosticsTextLine(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text("\(title):")
                .foregroundStyle(.primary)
            Spacer(minLength: 16)
            Text(value)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(.secondary)
        }
        .font(.system(size: 11, weight: .regular, design: .monospaced))
        .padding(.vertical, 2)
    }

    private func eventBlock(title: String, events: [DiagnosticsEvent]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            ForEach(events) { event in
                Text("[\(formatDate(event.time))] \(event.message)")
                    .font(.system(size: 10, weight: .regular, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.vertical, 4)
    }

    private var sectionDivider: some View {
        Divider()
            .overlay(Color(nsColor: .separatorColor))
    }

    private var footer: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if let versionString = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                    Text("TouchPro v\(versionString)")
                        .font(.headline)
                }

                Text("Touch input for macOS")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Link(destination: URL(string: "https://github.com/fva-lb/TouchPro")!) {
                Label("GitHub", systemImage: "link")
            }
        }
        .padding(.vertical, 8)
    }

    func formatDate(_ date: Date?) -> String {
        guard let date else { return "-" }
        return Self.diagnosticsDateFormatter.string(from: date)
    }
}

private struct SettingsGroup<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L(title))
                .font(.headline)

            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(nsColor: .controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
            )
        }
    }
}

private struct SettingText: View {
    let labels: (title: String, description: String)

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(labels.title)
                .font(.body.weight(.medium))
            Text(labels.description)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
