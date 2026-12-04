//
//  PlaceModel.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/02.
//
import SwiftUI
import SwiftData
import MapKit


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
    
    var showPopup: Bool = false  // for the UI only
    
    init(placeid: UUID, name: String, note: String, fullAddress: String, shortAddress: String, phone: String, lat: Double, lon: Double, itemId: String?, isFavorite: Bool) {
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
    
    init() {
        self.placeId = PlaceIDs.empty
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
    
    private enum PlaceIDs {
        static let empty = UUID(
            uuidString: "00000000-0000-0000-0000-000000000000"
        )!
    }
    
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
