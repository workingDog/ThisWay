//
//  FavoritesView.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/02.
//
import SwiftUI
import SwiftData
import CoreLocation
import MapKit


struct FavoritesView: View {
    @Binding var path: [NavDestination]
    @Environment(\.modelContext) private var modelContext
    
    @Query private var places: [PlaceModel]
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            AppBackground().ignoresSafeArea()
            
            List {
                ForEach(places) { place in
                    PlaceRow(place: place)
                        .background {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.blue.opacity(0.12))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.blue.opacity(0.4), lineWidth: 1)
                                }
                        }
                        .listRowInsets(EdgeInsets(top: 2.5, leading: 5, bottom: 2.5, trailing: 5))
                        .listRowSpacing(5)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .onTapGesture {
                            path.append(.map(place: place))
                        }
                }
                .onDelete(perform: deletePlaces)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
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
}
