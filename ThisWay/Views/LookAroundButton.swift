//
//  LookAroundButton.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/02/09.
//
import SwiftUI
import MapKit


struct LookAroundButton: View {
    @Environment(LookAroundSupport.self) var looker
    
    let coordinate: CLLocationCoordinate2D?

    @State private var loadTask: Task<Void, Never>?

    var body: some View {
        @Bindable var looker = looker

        Group {
            if looker.isLoading {
                Button("Cancel") {
                    loadTask?.cancel()
                }.buttonStyle(.borderedProminent)
            } else {
                Button {
                    loadTask = Task {
                        await looker.loadLookAroundScene()
                    }
                } label: {
                    Image(systemName: "binoculars.circle")
                        .font(.system(size: 40, weight: .ultraLight))
                        .foregroundStyle(Color.blue)
                }
            }
        }
        .lookAroundViewer(
            isPresented: $looker.showingLookAround,
            initialScene: looker.scene
        )
        .onAppear {
            looker.coordinate = coordinate
        }
    }
}
