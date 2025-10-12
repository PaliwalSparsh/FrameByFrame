//
//  PulsatingButton.swift
//  FrameByFrame
//
//  Created by Sparsh Paliwal on 10/10/25.
//

import SwiftUI

struct PulsatingButton: View {
    var action: () -> Void
    var color: Color = .blue
    
    var body: some View {
        PhaseAnimator(Phase.allCases) { phase in
            VStack {
                Button {
                    action()
                } label: {
                    Image(systemName: "arrow.right")
                        .font(.headline)
                        .foregroundStyle(color)
                        .blendMode(.plusLighter)
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.borderedProminent)
                .tint(color)
                .controlSize(.large)
                .overlay {
                    GeometryReader { geo in
                        let radius = geo.size.height / 2
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        gradient: Gradient(colors: [.clear, color]),
                                        center: .center,
                                        startRadius: CGFloat(
                                            radius * phase.glowInnerRadius),
                                        endRadius: radius)
                                )
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .blur(radius: 2)
                    .blendMode(.plusLighter)
                    .scaleEffect(phase.glowScale)
                    .opacity(phase.glowOpacity)
                }
                .scaleEffect(phase.buttonScale)
            }
        } animation: { phase in
            switch phase {
            case .first: .spring(duration: 3)
            case .second: .easeInOut(duration: 1) // duration here shows time to go from state before to current. So here it will take 1 sec to go from first second.
            case .third: .easeIn(duration: 0.4)
            case .fourth: .easeOut(duration: 1.6)
            }
        }
    }
}


enum Phase: String, CaseIterable {
    case first
    case second
    case third
    case fourth
    
    var buttonScale: Double {
        switch self {
        case .first: 1
        case .second: 1.2
        case .third: 1
        case .fourth: 1
        }
    }
    
    var glowOpacity: Double {
        switch self {
        case .first: 0
        case .second: 0
        case .third: 1.0
        case .fourth: 0
        }
    }
    
    var glowScale: Double {
        switch self {
        case .first: 1
        case .second: 1
        case .third: 1
        case .fourth: 3.6
        }
    }
    
    var glowInnerRadius: Double {
        switch self {
        case .first: 0
        case .second: 0
        case .third: 0
        case .fourth: 1
        }
    }
}

#Preview {
    PulsatingButton(action: {})
        .preferredColorScheme(.dark)
}
