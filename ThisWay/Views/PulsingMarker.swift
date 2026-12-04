//
//  PulsingMarker.swift
//  EdoBus
//
//  Created by Ringo Wathelet on 2026/06/06.
//
import SwiftUI

struct PulsingMarker: View {
    @Environment(RouteManager.self) var router
    
    var body: some View {
        ZStack {
            if router.showPulsingMarker {
                TimelineView(.animation) { timeline in
                    let phase = timeline.date.timeIntervalSinceReferenceDate
                        .truncatingRemainder(dividingBy: 2.0) / 2.0
                    let radius = 17.5 + (17.5 * phase)
                    let opacity = 0.8 * (1.0 - phase)
                    
                    Canvas { context, size in
                        let rect = CGRect(
                            x: size.width / 2 - radius,
                            y: size.height / 2 - radius,
                            width: radius * 2,
                            height: radius * 2
                        )
                        context.stroke(
                            Path(ellipseIn: rect),
                            with: .color(.red.opacity(opacity)),
                            lineWidth: 3
                        )
                    }
                    .frame(width: 60, height: 60)
                }
            }
            
            Image(systemName: "location.north.circle")
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
                .shadow(color: .white, radius: 8)
                .shadow(color: .white, radius: 4)
                .shadow(radius: 3)
                .rotationEffect(
                    .degrees(router.routeBearing - router.locator.headingDegrees)
                )
                .symbolRenderingMode(.palette)
                .foregroundStyle(.red, .red)
        }
    }
}
