//
//  SearchManager.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/02/06.
//
import MapKit
import SwiftUI
import Foundation


@MainActor
@Observable
final class SearchManager {
    
    var places: [PlaceModel] = []
    var searchRange: Double = 100000.0  // m
    
    private let completer = MKLocalSearchCompleter()
    private var queryID: Int = 0

    init() {
        retrieveSettings()
    }
    
    func storeSettings() {
        UserDefaults.standard.set(searchRange, forKey: "searchRange")
    }
    
    func retrieveSettings() {
        searchRange = UserDefaults.standard.double(forKey: "searchRange")
        if searchRange <= 0.0 {
            searchRange = 100000.0
        }
    }
    
    func update(query: String, near location: CLLocation) async {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: searchRange,
            longitudinalMeters: searchRange
        )
        let search = MKLocalSearch(request: request)
        do {
            let response = try await search.start()
            self.places = response.mapItems.map { PlaceModel(item: $0) }
        } catch {
            print("Search error:", error)
            self.places = []
        }
    }
}
