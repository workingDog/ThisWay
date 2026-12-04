//
//  DestinationPanel.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/04.
//
import SwiftUI
import CoreLocation
import SwiftData


struct DestinationPanel: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(RouteManager.self) var router
    @Environment(LookAroundSupport.self) var looker
    
    let place: PlaceModel

    var body: some View {
        ZStack(alignment: .topLeading) {
            AppBackground().ignoresSafeArea()
            
            VStack(alignment: .center, spacing: 5) {
                
                HStack {
                    Text(RouteManager.asString(router.remainingDistance)).padding(5)
                    Spacer()
                    LookAroundButton(coordinate: router.tgtLocation?.coordinate).padding(5)
                }
                
                Text(place.name)
                    .bold()
                    .multilineTextAlignment(.center)
                    .lineLimit(2)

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

