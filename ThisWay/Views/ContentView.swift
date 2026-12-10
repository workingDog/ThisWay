//
//  ContentView.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/02/06.
//
import SwiftUI
import SwiftData
import CoreLocation
import MapKit


enum NavDestination: Hashable {
    case places // not used yet
    case favorites
    case map(place: PlaceModel)
    case settings
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    
    @State private var router = RouteManager()
    @State private var searcher = SearchManager()
    @State private var speech = SpeechManager()
    
    @State private var query = ""
    @State private var searchTask: Task<Void, Never>?
    @State private var path: [NavDestination] = []

    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .topLeading) {
                AppBackground().ignoresSafeArea()
                
                Group {
                    if router.location() != nil {
                        List(searcher.places) { place in
                            if router.crowDistanceDouble(place: place) <= searcher.searchRange {
                                PlaceRow(place: place, editingMode: .allowFavorite) {
                                    path.append(.map(place: place))
                                }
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
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
                .navigationDestination(for: NavDestination.self) { destination in
                    switch destination {
                        case .map(let place): MapViewer(place: place, path: $path)
                        case .favorites: FavoritesView(path: $path)
                        case .places: Text("places")  // not used yet
                        case .settings: SettingsView()
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .automatic) {
                        Button {
                            path.append(.favorites)
                        } label: {
                            Image(systemName: "heart.fill").font(.title2)
                        }
                        .tint(.green)
                    }
                    ToolbarItem(placement: .automatic) {
                        Button {
                            path.append(.map(place: PlaceModel(id: PlaceIDs.empty)))
                        } label: {
                            Image(systemName: "map")
                        }
                    }
                    ToolbarItem(placement: .automatic) {
#if !targetEnvironment(macCatalyst)
                        Button {
                            speech.toggle()
                        } label: {
                            Image(systemName: speech.isListening ? "mic.fill" : "mic")
                                .foregroundStyle(speech.isListening ? .red : .primary)
                        }
#endif
                    }
                    ToolbarItem(placement: .automatic) {
                        Button {
                            path.append(.settings)
                        } label: {
                            Image(systemName: "gear")
                        }
                        .tint(.primary)
                    }
                }
                .navigationTitle("SEARCHED_PLACES")
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(.primary)
                    TextField("Search for a place", text: $query)
                        .textFieldStyle(.plain)
                        .autocorrectionDisabled()
                    if !query.isEmpty {
                        Button {
                            query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill").foregroundStyle(.primary)
                        }
                    }
                }
                .frame(height: 45)
                .background {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.blue.opacity(0.12))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.blue.opacity(0.4), lineWidth: 1)
                        }
                }
                .padding(12)
            }
        }
        .environment(router)
        .environment(searcher)
        .task {
            router.locator.requestPermissionAndLocation()
        }
        .onChange(of: speech.transcript) {
            query = speech.transcript
        }
        .onChange(of: query) {
            guard !speech.isListening else { return }
            
            // cancel previous request immediately
            searchTask?.cancel()
            
            searchTask = Task {
                let trimmed = query.trim()
                
                guard trimmed.count >= 3,
                      let location = router.location() else {
                    await MainActor.run {
                        searcher.places = []
                    }
                    return
                }
                
                // debounce (wait for user to pause typing)
                try? await Task.sleep(for: .milliseconds(500))
                
                // if user typed again → this task is obsolete
                guard !Task.isCancelled else { return }
                
                await searcher.update(query: trimmed, near: location)
            }
        }
        
    }

}
