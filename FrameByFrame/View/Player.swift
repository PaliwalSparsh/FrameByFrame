//
//  Player.swift
//  FrameByFrame
//
//  Created by Sparsh Paliwal on 10/11/25.
//

import AVKit
import SwiftUI

struct FBFPlayer: View {
    let videoURL: URL
    @State private var player: AVPlayer

    init(videoURL: URL) {
        self.videoURL = videoURL
        self._player = State(initialValue: AVPlayer(url: videoURL))
    }

    var body: some View {
        VideoPlayer(player: player)
            .edgesIgnoringSafeArea(.all)
            .onAppear {
                player.play()
            }
    }
}

#Preview {
    if let url = Bundle.main.url(forResource: "animation", withExtension: "mp4") {
        FBFPlayer(videoURL: url)
    }
}
