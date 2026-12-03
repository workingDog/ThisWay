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
    
    var maxRange = 10000.0
    var places: [PlaceModel] = []
    
    private let completer = MKLocalSearchCompleter()
    private var queryID: Int = 0
    
    private let router: RouteManager  
    
    init(router: RouteManager) {
        self.router = router
    }
    
    func update(query: String, near location: CLLocation) async {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: router.searchRange * 1000.0,
            longitudinalMeters: router.searchRange * 1000.0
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
