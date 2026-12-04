//
//  DestinationPanel.swift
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
                    modeIcon()
                    Text(RouteManager.asString(router.remainingDistance))
                    Spacer()
                    LookAroundButton(coordinate: router.tgtLocation?.coordinate)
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
    
    private func modeIcon() -> Image {
        switch router.transportMode {
            case MKDirectionsTransportType.walking.rawValue: Image(systemName: "figure.walk")
            case MKDirectionsTransportType.automobile.rawValue: Image(systemName: "car")
            case MKDirectionsTransportType.cycling.rawValue: Image(systemName: "bicycle")
            default: Image(systemName: "figure.walk")
        }
    }
    
}

