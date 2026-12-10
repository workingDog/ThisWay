//
//  PlaceRow.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/03.
//
import SwiftUI


struct PlaceRow: View {
    @Environment(RouteManager.self) private var router
    @Environment(SearchManager.self) var searcher
    
    @State private var showEdit = false

    let place: PlaceModel
    let editingMode: EditingMode
    let onSelect: () -> Void
    
    var comment: String {
       router.crowDistanceDouble(place: place) > searcher.searchRange
        ? " (too far)"
        : ""
    }

    var body: some View {
        HStack(spacing: 8) {
            Button {
                showEdit = true
            } label: {
                Image(systemName: "pencil.circle")
                    .font(.title)
                    .foregroundStyle(.blue)
                    .padding(8)
            }
            .buttonStyle(.plain)
            
            Button(action: onSelect) {
                VStack(alignment: .leading, spacing: 5) {
                    if place.isHomePlace {
                        Image(systemName: "house.fill").foregroundStyle(.red, .red).font(.title3)
                    }
                    Text(place.name).font(.headline)
                    Text(place.fullAddress)
                    Text(router.crowDistance(place: place) + comment)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(5)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.blue.opacity(0.12))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.blue.opacity(0.4), lineWidth: 1)
                }
        }
        .fullScreenCover(isPresented: $showEdit) {
            EditPlaceView(place: place, editingMode: editingMode)
        }
    }
}
