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
    
    @State private var alertMessage = ""
    @State private var showAlert = false
    
    var body: some View {
        Button {
            guard let text = UIPasteboard.general.string else {
                alertMessage = "The clipboard is empty."
                showAlert = true
                return
            }
            
            let values = text.split(separator: ",")
                .compactMap { Double($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
            
            guard values.count == 2,
                  (-90...90).contains(values[0]),
                  (-180...180).contains(values[1]) else {
                alertMessage = "Couldn't recognize valid coordinates in the clipboard."
                showAlert = true
                return
            }
            
            let coordinate = CLLocationCoordinate2D(latitude: values[0], longitude: values[1])
            onCoordinate(coordinate)
            
        } label: {
            Image(systemName: "heart.text.clipboard")
                .font(.title2)
                .foregroundStyle(.green, .primary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Paste coordinates")
        .alert("Paste Coordinates", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
}
