//
//  ClipboardView.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/04.
//
import CoreLocation
import SwiftUI


struct ClipboardView: View {
    let onCoordinate: (CLLocationCoordinate2D) -> Void
    
    var body: some View {
        Button {
            guard let text = UIPasteboard.general.string else {
                print("Clipboard has no text")
                return
            }
            
            let values = text.split(separator: ",")
                .compactMap { Double($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
            
            guard values.count == 2,
                  (-90...90).contains(values[0]),
                  (-180...180).contains(values[1]) else {
                print("Couldn't parse coordinates from:", text)
                return
            }
            let coordinate = CLLocationCoordinate2D(latitude: values[0], longitude: values[1])
            
            onCoordinate(coordinate)
            
        } label: {
            Image(systemName: "heart.text.clipboard").font(.title2)
                .foregroundStyle(.green, .primary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Paste coordinates")
    }
}
