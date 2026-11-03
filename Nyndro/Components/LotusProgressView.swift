//
//  LotusProgressView.swift
//  Nyndro
//
//  Lotus progress visualization: petals open one by one as the practice ripens,
//  surrounded by a thin aura ring. The lotus uses the same drawing as the app's lotus icon.
//

import SwiftUI

struct LotusProgressView: View {
    let progress: Double
    let color: Color
    var animate: Bool = false
    
    @State private var animatedProgress: Double = 0
    @State private var showPulse: Bool = false
    @State private var glowOpacity: Double = 0.25
    
    private var isComplete: Bool { animatedProgress >= 1.0 }
    
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            
            ZStack {
                progressAura(size: size)
                
                // Soft inner light
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [color.opacity(isComplete ? 0.22 : 0.10), color.opacity(0)],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.42
                        )
                    )
                    .frame(width: size * 0.84, height: size * 0.84)
                
                lotus(size: size)
                    .frame(width: size * 0.5, height: size * 0.5)
                    .offset(y: -size * 0.07)
                    .scaleEffect(showPulse ? 1.04 : 1.0)
                
                Text("\(Int(animatedProgress * 100))%")
                    .font(.system(size: size * 0.085, weight: .regular, design: .serif))
                    .foregroundColor(color)
                    .contentTransition(.numericText())
                    .offset(y: size * 0.25)
            }
            .frame(width: size, height: size)
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
        .onAppear {
            if animate {
                withAnimation(.easeOut(duration: 1.0)) {
                    animatedProgress = progress
                }
            } else {
                animatedProgress = progress
            }
            
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                glowOpacity = 0.5
            }
        }
        .onChange(of: progress) { oldValue, newValue in
            withAnimation(.easeOut(duration: 0.6)) {
                animatedProgress = newValue
            }
            
            if newValue > oldValue {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showPulse = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        showPulse = false
                    }
                }
            }
        }
    }
    
    // MARK: - Progress Aura
    
    private func progressAura(size: CGFloat) -> some View {
        let lineWidth = size * 0.035
        let auraSize = size * 0.92
        
        return ZStack {
            Circle()
                .stroke(Color.theme.progressEmpty.opacity(0.6), lineWidth: lineWidth)
                .frame(width: auraSize, height: auraSize)
            
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: auraSize, height: auraSize)
                .shadow(color: color.opacity(glowOpacity), radius: 6)
        }
    }
    
    // MARK: - Lotus
    
    private func lotus(size: CGFloat) -> some View {
        ZStack {
            ForEach(LotusPetal.allCases, id: \.self) { petal in
                let isOpen = animatedProgress > 0 && animatedProgress >= petal.threshold
                
                petal
                    .fill(
                        isOpen
                            ? AnyShapeStyle(LinearGradient(
                                colors: [color.opacity(0.75), color],
                                startPoint: .top,
                                endPoint: .bottom
                            ))
                            : AnyShapeStyle(Color.theme.progressEmpty.opacity(0.5))
                    )
                    .overlay(
                        petal.stroke(isOpen ? color : color.opacity(0.35), lineWidth: 1)
                    )
                    .animation(.easeInOut(duration: 0.6), value: isOpen)
            }
            
            LotusBase()
                .fill(animatedProgress > 0 ? color.opacity(0.6) : Color.theme.progressEmpty)
        }
    }
}

// MARK: - Petals

/// Lotus petals in a 64×64 grid, matching the `icon_lotus` asset.
/// Petals open from the center outwards; `threshold` is the progress at which a petal fills.
private enum LotusPetal: CaseIterable, Shape {
    case center, innerLeft, innerRight, outerLeft, outerRight
    
    var threshold: Double {
        switch self {
        case .center: return 0
        case .innerLeft: return 0.2
        case .innerRight: return 0.4
        case .outerLeft: return 0.6
        case .outerRight: return 0.8
        }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x / 64 * rect.width, y: rect.minY + y / 64 * rect.height)
        }
        
        switch self {
        case .center:
            path.move(to: p(32, 8))
            path.addCurve(to: p(32, 44), control1: p(39, 17), control2: p(41, 30))
            path.addCurve(to: p(32, 8), control1: p(23, 30), control2: p(25, 17))
        case .innerLeft:
            path.move(to: p(28.5, 46))
            path.addCurve(to: p(15, 21), control1: p(19, 43), control2: p(13.5, 33))
            path.addCurve(to: p(28.5, 46), control1: p(23, 25), control2: p(28.5, 34))
        case .innerRight:
            path.move(to: p(35.5, 46))
            path.addCurve(to: p(49, 21), control1: p(45, 43), control2: p(50.5, 33))
            path.addCurve(to: p(35.5, 46), control1: p(41, 25), control2: p(35.5, 34))
        case .outerLeft:
            path.move(to: p(25, 48.5))
            path.addCurve(to: p(3, 33), control1: p(15, 48.5), control2: p(7, 43))
            path.addCurve(to: p(25, 48.5), control1: p(13, 33), control2: p(20.5, 39.5))
        case .outerRight:
            path.move(to: p(39, 48.5))
            path.addCurve(to: p(61, 33), control1: p(49, 48.5), control2: p(57, 43))
            path.addCurve(to: p(39, 48.5), control1: p(51, 33), control2: p(43.5, 39.5))
        }
        path.closeSubpath()
        return path
    }
}

private struct LotusBase: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x / 64 * rect.width, y: rect.minY + y / 64 * rect.height)
        }
        path.move(to: p(12, 51))
        path.addLine(to: p(52, 51))
        path.addCurve(to: p(12, 51), control1: p(50, 56.5), control2: p(14, 56.5))
        path.closeSubpath()
        return path
    }
}

// MARK: - Preview

#Preview("Lotus Progress") {
    VStack(spacing: 40) {
        HStack(spacing: 20) {
            LotusProgressView(progress: 0.0, color: PracticeColors.refuge.adaptive)
                .frame(width: 110, height: 110)
            LotusProgressView(progress: 0.3, color: PracticeColors.vajrasattva.adaptive)
                .frame(width: 110, height: 110)
            LotusProgressView(progress: 0.5, color: PracticeColors.bodhicitta.adaptive)
                .frame(width: 110, height: 110)
        }
        HStack(spacing: 20) {
            LotusProgressView(progress: 0.75, color: PracticeColors.guruYoga.adaptive)
                .frame(width: 110, height: 110)
            LotusProgressView(progress: 0.9, color: PracticeColors.chenrezig.adaptive)
                .frame(width: 110, height: 110)
            LotusProgressView(progress: 1.0, color: PracticeColors.mandala.adaptive)
                .frame(width: 110, height: 110)
        }
        LotusProgressView(progress: 0.65, color: PracticeColors.amitabha.adaptive, animate: true)
            .frame(width: 200, height: 200)
    }
    .padding()
    .background(Color.theme.background)
}
