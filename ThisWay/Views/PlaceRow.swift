//
//  PlaceRow.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/03.
//
import SwiftUI


struct PlaceRow: View {
    @Environment(RouteManager.self) var router
    
    let place: PlaceModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(place.name).font(.headline)
            Text(place.fullAddress)
            Text(router.crowDistance(place: place))
        }
        .padding(5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
    
}
