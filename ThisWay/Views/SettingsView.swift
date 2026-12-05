//
//  SettingsView.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/02/09.
//
import SwiftUI
import CoreLocation



struct SettingsView: View {
    @Environment(RouteManager.self) var router
    
    @AppStorage("storedMapStyle") private var mapType = 0
    @AppStorage("showPOI") private var showPOI: Bool = true
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            AppBackground().ignoresSafeArea()
            
            ScrollView {
                VStack (alignment: .leading, spacing: 30) {
                    Text("Map type").bold().padding(.top, 40)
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
                        Toggle("Point of Interest", isOn: $showPOI).bold()
                            .toggleStyle(.automatic)
                            .frame(width: 300, height: 44)
                        Spacer()
                    }
                    
                    Menu {
                        ForEach([5, 10, 20, 30, 40, 50, 60, 70 ,80, 90, 100].reversed(), id: \.self) { km in
                            Button {
                                router.searchRange = Double(km)
                                router.storeSettings()
                            } label: {
                                if router.searchRange == Double(km) {
                                    Label("\(km) km", systemImage: "checkmark")
                                } else {
                                    Text("\(km) km")
                                }
                            }
                        }
                    } label: {
                        Label(
                            "Search range: \(Int(router.searchRange)) km",
                            systemImage: "location.magnifyingglass"
                        ).bold()
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 40)
                    .padding(.bottom, 40)
                    
                    Button {
                        if let currentPos = router.location() {
                            HomeLocation.current = currentPos.coordinate
                        }
                    } label: {
                        Label("SET_HOME", systemImage: "house.fill")
                            .padding(.vertical, 20)
                    }
                    .buttonStyle(.bordered)
                    Spacer()
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 20)
        }
    }
}
