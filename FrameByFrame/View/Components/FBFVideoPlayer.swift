//
//  CustomVideoPlayer.swift
//  FrameByFrame
//
//  Created by Sparsh Paliwal on 10/9/25.
//

import AVKit
import SwiftUI

struct FBFVideoPlayer: UIViewControllerRepresentable {
    var player: AVPlayer
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.showsPlaybackControls = false

        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {

    }
}
