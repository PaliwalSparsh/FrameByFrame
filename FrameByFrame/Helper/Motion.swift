//
//  Motion.swift
//  FrameByFrame
//
//  Created by Sparsh Paliwal on 10/11/25.
//

import CoreMotion
import SwiftUI

@Observable
class MotionManager {
    private let motionManager = CMMotionManager()
    var x = 0.0
    var y = 0.0
    
    init() {
        motionManager.deviceMotionUpdateInterval = 1 / 15
    }
    
    func start() -> Void {
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] data, error in
            guard let motion = data?.attitude else { return }
            self?.x = motion.roll
            self?.y = motion.pitch
        }
    }
    
    func stop() -> Void {
        motionManager.stopDeviceMotionUpdates()
    }
}
