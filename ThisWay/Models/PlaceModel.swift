//
//  PlaceModel.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/02.
//
import SwiftUI
import SwiftData
import MapKit


// helper for the UI to observe
@Observable
final class PlaceUIState {
    var showPopup = false
}

@Model
final class PlaceModel {
    var placeId: UUID
    
    var name: String
    var note: String
    var lat: Double
    var lon: Double
    var fullAddress: String
    var shortAddress: String
    var phone: String
    var isFavorite: Bool
    var createdAt: Date
    
    @Attribute(.codable) var itemId: String?
    
    // for the UI only, will not be stored in SwiftData
    @Transient var ui = PlaceUIState()
    
    // will update the UI when changed
    var showPopup: Bool {
        get { ui.showPopup }
        set { ui.showPopup = newValue }
    }
    
    init(placeid: UUID, name: String, note: String, fullAddress: String, shortAddress: String, phone: String, lat: Double, lon: Double, itemId: String?, isFavorite: Bool) {
        self.placeId = placeid
        self.name = name
        self.note = note
        self.fullAddress = fullAddress
        self.shortAddress = shortAddress
        self.phone = phone
        self.placeId = placeid
        self.name = name
        self.note = note
        self.fullAddress = fullAddress
        self.shortAddress = shortAddress
        self.phone = phone
        self.lat = lat
        self.lon = lon
        self.itemId = itemId
        self.isFavorite = isFavorite
        self.createdAt = .now
        self.lat = lat
        self.lon = lon
        self.itemId = itemId
        self.isFavorite = isFavorite
        self.createdAt = .now
    }
    
    init(item: MKMapItem) {
        self.placeId = UUID()
        self.name = item.name ?? "no name"
        self.note = ""
        self.fullAddress = item.address?.fullAddress ?? "no address"
        self.shortAddress = item.address?.shortAddress ?? "no address"
        self.phone = item.phoneNumber ?? "no phone"
        self.lat = item.location.coordinate.latitude
        self.lon = item.location.coordinate.longitude
        self.itemId = item.identifier?.rawValue
        self.isFavorite = false
        self.createdAt = .now
    }
    
    init(id: UUID) {
        self.placeId = id
        self.name = "no name"
        self.note = ""
        self.fullAddress = "no address"
        self.shortAddress = "no address"
        self.phone = "no phone"
        self.lat = 0.0
        self.lon = 0.0
        self.itemId = "-1"
        self.isFavorite = false
        self.createdAt = .now
    }
    
    var coordinates: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }
    
    var location: CLLocation {
        CLLocation(latitude: lat, longitude: lon)
    }
    
    var isEmptyPlace: Bool {
        placeId == PlaceIDs.empty
    }
    
    var isHomePlace: Bool {
        placeId == PlaceIDs.home
    }
    
}

enum PlaceIDs {
    static let empty = UUID(
        uuidString: "00000000-0000-0000-0000-000000000000"
    )!
    static let home = UUID(
        uuidString: "11111111-1111-1111-1111-111111111111"
    )!
}


/*
 
 // Save
 place.itemId = mapItem.identifier?.rawValue
 
 // Retrieve later
 if let rawValue = place.itemId,
 let identifier = MKMapItem.Identifier(rawValue: rawValue) {
 let request = MKMapItemRequest(mapItemIdentifier: identifier)
 let item = try? await request.mapItem
 }
 
 
 */
