//
//  Onboarding.swift
//  FrameByFrame
//
//  Created by Sparsh Paliwal on 10/9/25.
//

import SwiftUI

struct Onboarding: View {
    var body: some View {
        ZStack {
            FogView()
                .opacity(0.16)
                .ignoresSafeArea()
            
            VStack(spacing: 12) {
                Image(systemName: "eye.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.gray.gradient)
                    .padding(.bottom, 24)
                Text("We only see what we look at. To look is an act of choice!")
                    .lineSpacing(6)
                    .font(.system(.body, design: .serif))
                    .multilineTextAlignment(.center)
                Text("– John Berger")
                    .font(.system(.body, design: .serif))
                    .italic()
            }
            .padding(.bottom, 40)
            .frame(width: 240)
            
            CloudsView(thickness: .regular)
                .opacity(0.4)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                PulsatingButton(action: {}, color: .gray)
                    .padding(.bottom, 72)
            }
        }
    }
}

struct FogView: View {
    let startDate = Date()
    var body: some View {
        TimelineView(.animation) { context in
            Rectangle()
                .visualEffect {content, proxy in
                    content              .colorEffect(ShaderLibrary.fog(.float2(proxy.size), .float(startDate.timeIntervalSinceNow))
                    )
                }
        }
    }
}

#Preview {
    Onboarding()
        .preferredColorScheme(.dark)
}
