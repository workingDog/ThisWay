//
//  SettingsView.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/02/09.
//
import MapKit
import SwiftUI
import SwiftData
import Foundation
import CoreLocation


struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(RouteManager.self) var router
    @Environment(SearchManager.self) var searcher
    
    @Query private var places: [PlaceModel]
    
    @AppStorage("storedMapStyle") private var mapType = 0
    @AppStorage("showPOI") private var showPOI: Bool = true
    
    @State private var homePlace: PlaceModel?
    
    var body: some View {
        @Bindable var router = router
        
        let rangeInKilometers = Measurement(value: searcher.searchRange, unit: UnitLength.meters)
            .converted(to: .kilometers)
        
        ZStack(alignment: .topLeading) {
            AppBackground().ignoresSafeArea()
            
            ScrollView {
                VStack (alignment: .leading, spacing: 30) {
                    Text("Map types").bold().padding(.top, 40)
                    HStack {
                        Picker("", selection: $mapType) {
                            Text("Standard").tag(0)
                            Text("Hybrid").tag(1)
                            Text("Satellite").tag(2)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 280, height: 44)
                        Spacer()
                    }
                    
                    HStack {
                        Toggle("Points of Interest", isOn: $showPOI).bold()
                            .toggleStyle(.automatic)
                            .frame(width: 250, height: 44)
                        Spacer()
                    }
                    
                    HStack {
                        PulsingMarker().frame(width: 30, height: 30).padding(.horizontal, 15)
                        Toggle("Pulsating", isOn: $router.showPulsingMarker).bold()
                            .toggleStyle(.automatic)
                            .frame(width: 200, height: 44)
                        Spacer()
                    }
                    
                    Menu {
                        ForEach([5, 10, 20, 30, 40, 50, 60, 70 ,80, 90, 100].reversed(), id: \.self) { km in
                            Button {
                                searcher.searchRange = Double(km * 1000)
                                searcher.storeSettings()
                            } label: {
                                if searcher.searchRange == Double(km * 1000) {
                                    Label("\(km) km", systemImage: "checkmark")
                                } else {
                                    Text("\(km) km")
                                }
                            }
                        }
                    } label: {
                        Label(
                            "Search range: \(rangeInKilometers.formatted(.measurement(width: .abbreviated)))",
                            systemImage: "location.magnifyingglass"
                        ).bold()
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 40)
                    .padding(.bottom, 40)
                    
                    Button {
                        setHomePlace()
                    } label: {
                        Label("SET_HOME", systemImage: "house.fill")
                            .padding(.vertical, 20)
                    }
                    .buttonStyle(.bordered)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Home is: ")
                        if let home = homePlace {
                            Text(home.name)
                        }
                    }
                
                    Spacer()
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 20)
        }
        .onAppear {
            homePlace = places.first { $0.isHomePlace }
        }
    }
    
    private func setHomePlace() {
        guard let currentLoc = router.location() else { return }
        Task {
            await makeHomePlace(near: currentLoc)
        }
    }
    
    @MainActor
    private func makeHomePlace(near location: CLLocation) async {
        do {
            let request = MKReverseGeocodingRequest(location: location)
            guard let place = try await request?.mapItems.first else { return }
            
            let newHome = PlaceModel(item: place)
            newHome.placeId = PlaceIDs.home
            newHome.isFavorite = true

            saveHomePlace(newHome)
        } catch {
            print("Reverse geocoding error:", error) 
        }
    }
    
    @MainActor
    private func saveHomePlace(_ home: PlaceModel) {
        do {
            let id = PlaceIDs.home
            var descriptor = FetchDescriptor<PlaceModel>(
                predicate: #Predicate { $0.placeId == id }
            )
            descriptor.fetchLimit = 1

            if let existing = try modelContext.fetch(descriptor).first {
                existing.name = home.name
                existing.note = home.note
                existing.fullAddress = home.fullAddress
                existing.shortAddress = home.shortAddress
                existing.phone = home.phone
                existing.lat = home.lat
                existing.lon = home.lon
                existing.itemId = home.itemId
                existing.isFavorite = home.isFavorite
                homePlace = existing
            } else {
                modelContext.insert(home)
                homePlace = home
            }
            try modelContext.save()
        } catch {
            print("Saving home place error:", error)
        }
    }
    
}
