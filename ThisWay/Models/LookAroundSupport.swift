//
//  LookAroundSupport.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/06/05.
//
import Foundation
import SwiftUI
import MapKit


@MainActor
@Observable
class LookAroundSupport {
    
    var scene: MKLookAroundScene?
    var showingLookAround = false
    var isLoading = false
    var coordinate: CLLocationCoordinate2D?
    
    init() { }
    
    func loadLookAroundScene() async {
        isLoading = true
        defer { isLoading = false }
        if let coord = coordinate, let foundScene = await fetchNearestLookAroundScene(to: coord) {
            scene = foundScene
            showingLookAround = true
        } else {
            scene = nil
            showingLookAround = true
        }
    }
    
    func fetchNearestLookAroundScene(to coordinate: CLLocationCoordinate2D) async -> MKLookAroundScene? {
        // Try exact coordinate
        if let scene = try? await MKLookAroundSceneRequest(coordinate: coordinate).scene {
            return scene
        }

        // Fallback: nearby POIs
        let region = MKCoordinateRegion(center: coordinate, latitudinalMeters: 200, longitudinalMeters: 200)
        let poiRequest = MKLocalPointsOfInterestRequest(coordinateRegion: region)
        let search = MKLocalSearch(request: poiRequest)
        
        if let response = try? await search.start(),
           let firstItem = response.mapItems.first {
            if #available(iOS 26.0, *) {
                return try? await MKLookAroundSceneRequest(coordinate: firstItem.location.coordinate).scene
            } else {
                return try? await MKLookAroundSceneRequest(coordinate: firstItem.placemark.coordinate).scene
            }
        }
        
        return nil
    }
    
}
