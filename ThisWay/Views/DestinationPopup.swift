//
//  DestinationPopup.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/04.
//
import SwiftUI
import CoreLocation
import SwiftData
import MapKit


struct DestinationPopup: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(RouteManager.self) var router
    @Environment(LookAroundSupport.self) var looker
    
    let place: PlaceModel
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            AppBackground().ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 5) {
                
                HStack {
                    router.modeIcon()
                    Text(RouteManager.asString(router.remainingDistance))
                    Spacer()
                    LookAroundButton(coordinate: place.coordinates)
                }.padding(5)
                
                Text(place.shortAddress)
                    .bold()
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(5)
                
                Button {
                    place.isFavorite.toggle()
                    saveFavoriteChange()
                } label: {
                    Image(systemName: place.isFavorite ? "heart.circle.fill" : "heart.slash.circle.fill").font(.title)
                }
                .tint(.green)
                .padding(5)
                
            }
            .frame(width: 250)
            .environment(looker)
        }
    }
    
    private func saveFavoriteChange() {
        do {
            if place.isFavorite && !place.isEmptyPlace {
                let id = place.placeId
                var descriptor = FetchDescriptor<PlaceModel>(
                    predicate: #Predicate { $0.placeId == id }
                )
                descriptor.fetchLimit = 1
                if try modelContext.fetch(descriptor).isEmpty {
                    modelContext.insert(place)
                }
            }
            try modelContext.save()
        } catch {
            print(error)
        }
    }
    
}

