//
//  Cloud.swift
//  FrameByFrame
//
//  Created by Sparsh Paliwal on 10/10/25.
//
import SwiftUI

class Cloud {
    enum Thickness {
        case none, thin, light, regular, thick, ultra
    }

    var position: CGPoint
    let imageNumber: Int
    let speed = Double.random(in: 4...12)
    let scale: Double
    
    init(imageNumber: Int, scale: Double) {
        self.imageNumber = imageNumber
        self.scale = scale

        let startX = Double.random(in: -400...400)
        let startY = Double.random(in: -50...250)
        position = CGPoint(x: startX, y: startY)
    }

}

@Observable
class CloudGroup {
    var clouds = [Cloud]()
    let opacity: Double
    var lastUpdate = Date.now
    
    init(thickness: Cloud.Thickness) {
        let cloudsToCreate: Int
        let cloudScale: ClosedRange<Double>

        switch thickness {
        case .none:
            cloudsToCreate = 0
            opacity = 1
            cloudScale = 1...1
        case .thin:
            cloudsToCreate = 10
            opacity = 0.6
            cloudScale = 0.2...0.4
        case .light:
            cloudsToCreate = 10
            opacity = 0.7
            cloudScale = 0.4...0.6
        case .regular:
            cloudsToCreate = 15
            opacity = 0.8
            cloudScale = 0.7...0.9
        case .thick:
            cloudsToCreate = 25
            opacity = 0.9
            cloudScale = 1.0...1.3
        case .ultra:
            cloudsToCreate = 40
            opacity = 1
            cloudScale = 1.2...1.6
        }

        for i in 0..<cloudsToCreate {
            let scale = Double.random(in: cloudScale)
            let imageNumber = i % 8
            let cloud = Cloud(imageNumber: imageNumber, scale: scale)
            clouds.append(cloud)
        }
    }
    
    func update(date: Date) {
        let delta = date.timeIntervalSince1970 - lastUpdate.timeIntervalSince1970
        for cloud in clouds {
            cloud.position.x -= delta * cloud.speed

            let offScreenDistance = max(400, 400 * cloud.scale)
            if cloud.position.x < -offScreenDistance {
                cloud.position.x = offScreenDistance
            }
        }
        lastUpdate = date
    }
}

struct CloudsView: View {
    @State var cloudGroup: CloudGroup

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                context.opacity = cloudGroup.opacity
                cloudGroup.update(date: timeline.date)

                for cloud in cloudGroup.clouds {
                    context.translateBy(x: cloud.position.x, y: cloud.position.y)
                    context.scaleBy(x: cloud.scale, y: cloud.scale)

                    let cloudImage = "cloud\(cloud.imageNumber)"
                    context.draw(Image(cloudImage), at: .zero, anchor: .topLeading)

                    context.transform = .identity
                }
            }
        }
        .ignoresSafeArea()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    init(thickness: Cloud.Thickness) {
        _cloudGroup = State(initialValue: CloudGroup(thickness: thickness))
    }
}
