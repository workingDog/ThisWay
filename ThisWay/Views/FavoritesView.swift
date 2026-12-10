//
//  FavoritesView.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/02.
//
import SwiftUI
import Foundation
import SwiftData
import CoreLocation
import MapKit


struct FavoritesView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Binding var path: [NavDestination]
    
    @State private var addPlace: Bool = false

    @Query private var places: [PlaceModel]
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            AppBackground().ignoresSafeArea()
            
            List {
                ForEach(places) { place in
                    PlaceRow(place: place, editingMode: .isEditing) {
                        path.append(.map(place: place))
                    }
                    .listRowInsets(EdgeInsets(top: 2.5, leading: 5, bottom: 2.5, trailing: 5))
                    .listRowSpacing(5)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                .onDelete(perform: deletePlaces)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ClipboardView() { coord in
                    // here only when coord is valid
                    Task {
                        if let pastePlace = await findPlace(coord: coord) {
                            pastePlace.isFavorite = true
                            savePlace(pastePlace)
                        }
                    }
                }
            }
            ToolbarItem(placement: .automatic) {
                Button {
                    addPlace.toggle()
                } label: {
                    Image(systemName: "plus.circle").font(.title2)
                }
                .buttonStyle(.plain)
                .tint(addPlace ? .accentColor : .primary)
            }
        }
        .fullScreenCover(isPresented: $addPlace) {
            let place = PlaceModel(id: UUID())
            EditPlaceView(place: place, editingMode: .isAdding)
        }
    }
    
    private func deletePlaces(at offsets: IndexSet) {
        // Capture the models before deleting, since @Query will refresh.
        let placesToDelete = offsets.map { places[$0] }
        for place in placesToDelete {
            modelContext.delete(place)
        }
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete places: \(error)")
        }
    }
    
    private func savePlace(_ place: PlaceModel) {
        do {
            let id = place.placeId
            var descriptor = FetchDescriptor<PlaceModel>(
                predicate: #Predicate { $0.placeId == id }
            )
            descriptor.fetchLimit = 1
            if try modelContext.fetch(descriptor).isEmpty {
                modelContext.insert(place)
            }
            try modelContext.save()
        } catch {
            print(error)
        }
    }
    
    private func findPlace(coord: CLLocationCoordinate2D) async -> PlaceModel? {
        let location = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
        guard let request = MKReverseGeocodingRequest(location: location) else {
            return nil
        }
        do {
            let mapItems = try await request.mapItems
            let places = mapItems.map { PlaceModel(item: $0) }
            if let first = places.first {
                return first
            }
        } catch {
            print("Reverse geocoding error:", error)
        }
        return nil
    }

}
