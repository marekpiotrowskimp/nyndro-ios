//
//  CounterView.swift
//  Nyndro
//
//  Full-screen counter mode for practice
//

import SwiftUI
import SwiftData

struct CounterView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var settings: [UserSettings]
    
    @Bindable var practice: Practice
    
    @State private var sessionCount: Int = 0
    @State private var sessionStartTime: Date = Date()
    @State private var resumedDuration: TimeInterval = 0
    @State private var showingResumeQuestion = false
    @State private var showingExitConfirmation = false
    @State private var tapIncrement: Int = 1
    @State private var showingIncrementPicker = false
    @State private var currentMilestone: MilestoneAchievement?
    @State private var showingDedication = false
    
    private let sessionStore = CounterSessionStore()
    
    /// Beads on a traditional mala
    private let malaBeadCount = 108
    
    /// Calm, warm off-white used for text on the dark counter background
    private let textColor = Color(hex: "#F3ECDF")
    
    /// The counter background is always dark, so use the practice color's dark-mode variant for contrast
    private var glowColor: Color {
        practice.practiceColor.dark
    }
    
    /// Progress with this session included. The practice itself changes only when the session is saved.
    private var displayedProgress: Int {
        showingDedication ? practice.progress : practice.progress + sessionCount
    }
    
    private var displayedProgressFraction: Double {
        guard practice.maxRepetition > 0 else { return 0 }
        return min(Double(displayedProgress) / Double(practice.maxRepetition), 1)
    }
    
    private var sessionDuration: TimeInterval {
        resumedDuration + Date().timeIntervalSince(sessionStartTime)
    }
    
    private var userSettings: UserSettings {
        settings.first ?? UserSettings.default
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background - dark and calm, lit softly by the practice color
                background
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        incrementCounter()
                    }
                
                VStack {
                    // Header
                    header
                    
                    Spacer()
                    
                    // Main counter display - purely visual, taps fall through to the background
                    counterDisplay
                        .allowsHitTesting(false)
                    
                    Spacer()
                    
                    // Bottom controls
                    bottomControls
                }
                .padding(Spacing.screenHorizontal)
                
                // Milestone alert overlay
                if let milestone = currentMilestone {
                    MilestoneAlertView(achievement: milestone) {
                        currentMilestone = nil
                    }
                }
                
                // Dedication of merit after saving the session
                if showingDedication {
                    DedicationView(color: glowColor, count: sessionCount) {
                        dismiss()
                    }
                    .transition(.opacity)
                }
            }
        }
        .statusBar(hidden: true)
        .persistentSystemOverlays(.hidden)
        .onAppear {
            applyScreenSettings()
            tapIncrement = practice.defaultRepetition
            resumeUnfinishedSession()
            #if DEBUG
            if ScreenshotMode.isActive { sessionCount = 72 }
            #endif
        }
        .onDisappear {
            resetScreenSettings()
        }
        .alert(L10n.Counter.Resume.title, isPresented: $showingResumeQuestion) {
            Button(L10n.Common.continue) {
                sessionStartTime = Date()
            }
            
            Button(L10n.Counter.discard, role: .destructive) {
                startNewSession()
            }
        } message: {
            Text(String(format: L10n.Counter.Resume.message, "\(sessionCount)"))
        }
        .confirmationDialog(
            L10n.Counter.Exit.title,
            isPresented: $showingExitConfirmation,
            titleVisibility: .visible
        ) {
            Button(L10n.Counter.saveExit) {
                saveAndExit()
            }
            
            Button(L10n.Counter.discard, role: .destructive) {
                discardAndExit()
            }
            
            Button(L10n.Common.cancel, role: .cancel) { }
        } message: {
            Text(String(format: L10n.Counter.Exit.message, "\(sessionCount)"))
        }
        .sheet(isPresented: $showingIncrementPicker) {
            IncrementPickerSheet(
                selectedIncrement: $tapIncrement,
                defaultValue: practice.defaultRepetition
            )
        }
    }
    
    // MARK: - Background
    
    private var background: some View {
        ZStack {
            Color(hex: "#14111A")
            
            RadialGradient(
                colors: [glowColor.opacity(0.35), glowColor.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: 420
            )
        }
    }
    
    // MARK: - Header
    
    private var header: some View {
        HStack {
            // Close button
            Button(action: { handleExit() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(textColor.opacity(0.6))
            }
            
            Spacer()
            
            // Practice name
            VStack(spacing: Spacing.xxs) {
                Text(practice.name)
                    .font(Typography.title3)
                    .foregroundColor(textColor)
                
                Text(String(format: L10n.Counter.sessionCount, "\(sessionCount)"))
                    .font(Typography.caption)
                    .foregroundColor(textColor.opacity(0.6))
            }
            .allowsHitTesting(false)
            
            Spacer()
            
            // Settings button
            Button(action: { showingIncrementPicker = true }) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 22))
                    .foregroundColor(textColor.opacity(0.6))
            }
        }
        .padding(.top, Spacing.md)
    }
    
    // MARK: - Counter Display
    
    /// Beads lit on the mala ring: the position within the current round of 108
    private var litBeads: Int {
        guard sessionCount > 0 else { return 0 }
        let remainder = sessionCount % malaBeadCount
        return remainder == 0 ? malaBeadCount : remainder
    }
    
    private var completedMalas: Int {
        sessionCount / malaBeadCount
    }
    
    private var counterDisplay: some View {
        VStack(spacing: Spacing.xl) {
            ZStack {
                MalaRing(
                    beadCount: malaBeadCount,
                    litBeads: litBeads,
                    color: glowColor,
                    emptyColor: textColor.opacity(0.15)
                )
                .frame(width: 280, height: 280)
                .animation(.easeOut(duration: 0.25), value: litBeads)
                
                VStack(spacing: Spacing.xs) {
                    // Total progress
                    Text(displayedProgress.formatted())
                        .font(.system(size: 52, weight: .light, design: .serif))
                        .foregroundColor(textColor)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.3), value: displayedProgress)
                    
                    Text("/ \(practice.maxRepetition.formatted())")
                        .font(Typography.callout)
                        .foregroundColor(textColor.opacity(0.6))
                    
                    if completedMalas > 0 {
                        Text(String(format: L10n.Counter.malas, completedMalas.formatted()))
                            .font(Typography.caption)
                            .foregroundColor(glowColor)
                            .padding(.top, Spacing.xxs)
                    }
                }
                .frame(width: 200)
            }
            
            // Overall progress
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(textColor.opacity(0.12))
                    
                    Capsule()
                        .fill(glowColor)
                        .frame(width: geometry.size.width * displayedProgressFraction)
                        .animation(.spring(response: 0.3), value: displayedProgressFraction)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, Spacing.huge)
            
            // Tap instruction
            Text(L10n.Counter.tapAnywhere)
                .font(Typography.caption)
                .foregroundColor(textColor.opacity(0.45))
        }
    }
    
    // MARK: - Bottom Controls
    
    private var bottomControls: some View {
        HStack(spacing: Spacing.xl) {
            // Subtract button
            CounterControlButton(
                icon: "minus",
                label: "-\(tapIncrement)",
                tint: textColor
            ) {
                decrementCounter()
            }
            
            // Center - shows current increment
            VStack(spacing: Spacing.xxs) {
                Text("+\(tapIncrement)")
                    .font(.system(size: 34, weight: .light, design: .serif))
                    .foregroundColor(textColor)
                
                Text(L10n.Counter.perTap)
                    .font(Typography.caption)
                    .foregroundColor(textColor.opacity(0.5))
            }
            .frame(minWidth: 100)
            .allowsHitTesting(false)
            
            // Quick increment buttons
            CounterControlButton(
                icon: "plus",
                label: "+\(tapIncrement)",
                tint: textColor
            ) {
                incrementCounter()
            }
        }
        .padding(.bottom, Spacing.lg)
    }
    
    // MARK: - Actions
    
    private func incrementCounter() {
        let previousProgress = displayedProgress
        sessionCount += tapIncrement
        rememberSession()
        
        // Check for milestones
        checkMilestone(previousProgress: previousProgress)
        
        // Feedback
        playSound()
        triggerHaptic()
    }
    
    private func decrementCounter() {
        guard sessionCount >= tapIncrement else { return }
        sessionCount -= tapIncrement
        rememberSession()
        triggerHaptic()
    }
    
    private func handleExit() {
        if sessionCount > 0 {
            showingExitConfirmation = true
        } else {
            dismiss()
        }
    }
    
    private func saveAndExit() {
        _ = practice.addRepetitions(sessionCount, sessionDuration: sessionDuration)
        try? modelContext.save()
        sessionStore.remove(for: practice.id)
        
        // Close the session by dedicating its merit
        if userSettings.counterSound != .none {
            SoundService.shared.play(sound: .singingBowl)
        }
        withAnimation(.easeInOut(duration: 0.4)) {
            showingDedication = true
        }
    }
    
    private func discardAndExit() {
        sessionStore.remove(for: practice.id)
        dismiss()
    }
    
    // MARK: - Unfinished Session
    
    private func rememberSession() {
        sessionStore.save(CounterSession(count: sessionCount, duration: sessionDuration), for: practice.id)
    }
    
    private func resumeUnfinishedSession() {
        guard let session = sessionStore.session(for: practice.id) else { return }
        sessionCount = session.count
        resumedDuration = session.duration
        showingResumeQuestion = true
    }
    
    private func startNewSession() {
        sessionStore.remove(for: practice.id)
        sessionCount = 0
        resumedDuration = 0
        sessionStartTime = Date()
    }
    
    private func checkMilestone(previousProgress: Int) {
        let newProgress = displayedProgress
        let maxRep = practice.maxRepetition
        
        // Check percentage milestones (25, 50, 75, 90, 100)
        let milestones: [(percentage: Int, type: MilestoneType)] = [
            (25, .progress25),
            (50, .progress50),
            (75, .progress75),
            (90, .progress90),
            (100, .completed)
        ]
        
        for (percentage, type) in milestones {
            let threshold = Int(Double(maxRep) * Double(percentage) / 100.0)
            if previousProgress < threshold && newProgress >= threshold {
                withAnimation {
                    currentMilestone = MilestoneAchievement(
                        type: type,
                        practice: practice,
                        achievedAt: Date(),
                        value: percentage
                    )
                }
                
                // Trigger celebration feedback
                HapticService.shared.milestoneReached(level: type.celebrationLevel)
                break
            }
        }
    }
    
    // MARK: - Audio & Haptics
    
    private func playSound() {
        SoundService.shared.play(sound: userSettings.counterSound)
    }
    
    private func triggerHaptic() {
        switch userSettings.hapticStyle {
        case .none: break
        case .light:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .heavy:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
    }
    
    private func applyScreenSettings() {
        if userSettings.keepScreenAwake {
            UIApplication.shared.isIdleTimerDisabled = true
        }
    }
    
    private func resetScreenSettings() {
        UIApplication.shared.isIdleTimerDisabled = false
    }
}

// MARK: - Counter Control Button

struct CounterControlButton: View {
    let icon: String
    let label: String
    var tint: Color = .white
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .light))
                
                Text(label)
                    .font(Typography.caption)
            }
            .foregroundColor(tint.opacity(0.85))
            .frame(width: 70, height: 70)
            .background(Circle().fill(tint.opacity(0.08)))
            .overlay(Circle().strokeBorder(tint.opacity(0.2), lineWidth: 1))
        }
    }
}

// MARK: - Mala Ring

/// A ring of beads with a larger guru bead at the top. Beads light up as the session progresses.
struct MalaRing: View {
    let beadCount: Int
    let litBeads: Int
    let color: Color
    let emptyColor: Color
    
    private let guruBeadColor = Color(hex: "#C9A25A")
    
    var body: some View {
        Canvas { context, size in
            draw(in: &context, size: size)
        }
    }
    
    private func draw(in context: inout GraphicsContext, size: CGSize) {
        let radius: CGFloat = min(size.width, size.height) / 2 - 8
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let spacing: CGFloat = .pi * radius / CGFloat(beadCount)
        let beadRadius: CGFloat = min(3.4, spacing * 0.8)
        
        // Thread
        let threadRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        context.stroke(Path(ellipseIn: threadRect), with: .color(emptyColor), lineWidth: 0.5)
        
        for index in 0..<beadCount {
            // Start just right of the guru bead and go clockwise
            let fraction: Double = Double(index + 1) / Double(beadCount + 1)
            let angle: Double = -Double.pi / 2 + fraction * 2 * Double.pi
            let x: CGFloat = center.x + radius * CGFloat(cos(angle))
            let y: CGFloat = center.y + radius * CGFloat(sin(angle))
            let rect = CGRect(x: x - beadRadius, y: y - beadRadius, width: beadRadius * 2, height: beadRadius * 2)
            let fill: Color = index < litBeads ? color : emptyColor
            context.fill(Path(ellipseIn: rect), with: .color(fill))
        }
        
        // Guru bead
        let guruRadius: CGFloat = beadRadius * 2
        let guruRect = CGRect(x: center.x - guruRadius, y: center.y - radius - guruRadius, width: guruRadius * 2, height: guruRadius * 2)
        let guruFill: Color = litBeads >= beadCount ? color : guruBeadColor
        context.fill(Path(ellipseIn: guruRect), with: .color(guruFill))
    }
}

// MARK: - Dedication

/// Shown after saving a session: the traditional dedication of merit for the benefit of all beings
struct DedicationView: View {
    let color: Color
    let count: Int
    let onFinish: () -> Void
    
    private let textColor = Color(hex: "#F3ECDF")
    
    var body: some View {
        ZStack {
            Color(hex: "#14111A").opacity(0.97)
                .ignoresSafeArea()
            
            VStack(spacing: Spacing.lg) {
                IconImage("icon_lotus", size: 44)
                    .foregroundColor(color)
                
                Text(L10n.Counter.Dedication.title)
                    .font(Typography.title2)
                    .foregroundColor(textColor)
                
                Text(L10n.Counter.Dedication.text)
                    .font(.system(.body, design: .serif).italic())
                    .foregroundColor(textColor.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                
                Text("+\(count.formatted())")
                    .font(Typography.callout)
                    .foregroundColor(color)
                
                Button(action: onFinish) {
                    Text(L10n.Counter.Dedication.confirm)
                        .font(Typography.headline)
                        .foregroundColor(textColor)
                        .padding(.horizontal, Spacing.xxl)
                        .padding(.vertical, Spacing.md)
                        .overlay(Capsule().strokeBorder(color, lineWidth: 1))
                }
                .padding(.top, Spacing.sm)
            }
            .padding(Spacing.xxl)
        }
    }
}

// MARK: - Increment Picker Sheet

struct IncrementPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedIncrement: Int
    let defaultValue: Int
    
    @State private var customValue: String = ""
    
    private let commonIncrements = [1, 21, 27, 54, 108, 216]
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(commonIncrements, id: \.self) { value in
                        Button(action: {
                            selectedIncrement = value
                            dismiss()
                        }) {
                            HStack {
                                Text("+\(value)")
                                    .foregroundColor(Color.theme.textPrimary)
                                
                                if value == defaultValue {
                                    Text(L10n.Counter.default)
                                        .foregroundColor(Color.theme.textSecondary)
                                }
                                
                                Spacer()
                                
                                if selectedIncrement == value {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(Color.theme.accent)
                                }
                            }
                        }
                    }
                } header: {
                    Text(L10n.Counter.commonValues)
                }
                
                Section {
                    HStack {
                        TextField(L10n.Counter.customValue, text: $customValue)
                            .keyboardType(.numberPad)
                        
                        if !customValue.isEmpty, let value = Int(customValue), value > 0 {
                            Button(L10n.Common.set) {
                                selectedIncrement = value
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } header: {
                    Text(L10n.Counter.custom)
                }
            }
            .navigationTitle(L10n.Counter.tapValue)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.Common.done) {
                        dismiss()
                    }
                }
            }
            .themedList()
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Preview

#Preview {
    CounterView(practice: Practice(
        name: "Refuge",
        descriptionText: "Taking refuge",
        colorId: "refuge",
        progress: 5000,
        maxRepetition: 111111
    ))
    .modelContainer(for: [Practice.self, HistoryEntry.self, UserSettings.self], inMemory: true)
}
