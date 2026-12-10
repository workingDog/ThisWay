//
//  MapViewer.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/02/06.
//
import SwiftUI
import SwiftData
import MapKit
import CoreLocation
import SwiftyH3


enum MapState {
    case normal
    case dragging
    case adding
}

struct MapViewer: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(RouteManager.self) var router
    @Environment(SearchManager.self) var searcher
    
    let place: PlaceModel
    @Binding var path: [NavDestination]
    
    @Query private var places: [PlaceModel]
    
    @State private var voiceNavi = VoiceNavigator()
    @State private var looker = LookAroundSupport()
    
    @State private var mapState: MapState = .normal
    @State private var speechOn: Bool = false
    @State private var showHome: Bool = false
    @State private var showLayer: Bool = false
    
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var lastNavHeading: Double?
    @State private var lastCameraLocation: CLLocation?
    @State private var lastVoiceTriggerLocation: CLLocation?
    @State private var cells: [H3Cell] = []
    
    @State private var homePlace = PlaceModel(id: PlaceIDs.home)
    
    @AppStorage("storedMapStyle") private var mapType = 0
    @AppStorage("showPOI") private var showPOI: Bool = false
    
    var mapStyle: MapStyle {
        switch(mapType) {
            case 0: .standard(elevation: .automatic, pointsOfInterest: showPOI ? .all : .excludingAll)
            case 1: .hybrid(pointsOfInterest: showPOI ? .all : .excludingAll)
            case 2: .imagery(elevation: .realistic)
            default: .standard(elevation: .automatic, pointsOfInterest: .excludingAll)
        }
    }
    
    var body: some View {
        @Bindable var router = router
        @Bindable var looker = looker
        
        ZStack(alignment: .topLeading) {
            AppBackground().ignoresSafeArea()
            
            VStack {
                if !place.isEmptyPlace {
                    HStack {
                        Spacer()
                        router.modeIcon()
                        Text(RouteManager.asString(router.remainingDistance))
                        Spacer()
                    }
                }
                
                MapReader { reader in
                    // disable the map interactions when dragging or adding a place
                    Map(position: $cameraPosition, interactionModes: mapState == .normal ? .all : []) {
                        
                        // the path from user to the place
                        MapPolyline(router.route.polyline)
                            .stroke(Color.blue, style: StrokeStyle(
                                lineWidth: 5, lineCap: .round,
                                dash: router.transportMode == .walking ? [1, 10] : [])
                            )
                            .mapOverlayLevel(level: .aboveLabels)
                        
                        // user location
                        if let location = router.locator.location {
                            Annotation("", coordinate: location.coordinate) {
                                PulsingMarker().frame(width: 30, height: 30)
                            }
                        }
                        
                        // place location
                        if !place.isEmptyPlace && !place.isHomePlace {
                            Annotation("", coordinate: place.coordinates) {
                                if place.showPopup {
                                    DestinationPopup(place: place)
                                        .environment(router)
                                        .environment(looker)
                                        .background(.regularMaterial)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .shadow(radius: 4)
                                        .contentShape(Rectangle())
                                } else {
                                    Image(systemName: "mappin.and.ellipse")
                                        .resizable()
                                        .symbolRenderingMode(.palette)
                                        .foregroundStyle(.red, .red)
                                        .font(.title)
                                        .onTapGesture {
                                            place.showPopup = true
                                        }
                                }
                            }
                        }
                        
                        // home location
                        if showHome {
                            Annotation("", coordinate: homePlace.coordinates) {
                                Image(systemName: "house.fill")
                                    .foregroundStyle(.red, .red)
                                    .font(.title)
                            }
                        }
                        
                        // show the hex grid
                        if showLayer {
                            ForEach(cells) { cell in
                                if let boundary = try? cell.boundary {
                                    MapPolygon(MKPolygon(boundary))
                                        .foregroundStyle(.blue.opacity(0.1))
                                        .stroke(Color.blue, lineWidth: 1)
                                }
                            }
                        }
                        
                    }
                    .onMapCameraChange(frequency: .onEnd) { context in
                        let resolution = HexGrid.resolution(for: context.region)
                        cells = (try? HexGrid.cellsCovering(context.region, at: resolution)) ?? []
                    }
                    // dismiss the popup
                    .simultaneousGesture(TapGesture().onEnded {
                        place.showPopup = false
                    })
                    // add a new place
                    .simultaneousGesture(SpatialTapGesture()
                        .onEnded { event in
                            if let location = reader.convert(event.location, from: .local),
                               mapState == .adding {
                                place.lat = location.latitude
                                place.lon = location.longitude
                                // change the placeId, not empty anymore
                                place.placeId = UUID()
                                doRoutePlanning()
                            }
                        })
                    // drag the place
                    .simultaneousGesture(
                        mapState == .dragging
                        ? DragGesture()
                            .onChanged { drag in
                                guard !place.isEmptyPlace,
                                      let location = reader.convert(drag.location, from: .local)
                                        else { return }
                                place.lat = location.latitude
                                place.lon = location.longitude
                            }
                            .onEnded { _ in
                                doRoutePlanning()
                            }
                        : nil
                    )
                    .mapStyle(mapStyle)
                    .mapControls {
                        MapUserLocationButton()
                    }
                }
            }
        }
        .environment(looker)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    path.removeAll()
                } label: {
                    Image(systemName: "chevron.left")
                }
            }
            ToolbarItem(placement: .bottomBar) {
                Picker("", selection: $router.transportMode) {
                    Image(systemName: "location") .tag(TransportMode.none)
                    Image(systemName: "figure.walk").tag(TransportMode.walking)
                    Image(systemName: "car").tag(TransportMode.driving)
                    Image(systemName: "bicycle").tag(TransportMode.cycling)
                }
                .pickerStyle(.segmented)
                .frame(width: 240)
            }
            ToolbarItem(placement: .automatic) {
                if place.isEmptyPlace {
                    Button {
                        mapState = mapState == .adding ? .normal : .adding
                    } label: {
                        Image(systemName: mapState == .adding ? "mappin.and.ellipse" : "map")
                    }.tint(mapState == .adding ? .red : .primary)
                } else {
                    Button {
                        mapState = mapState == .dragging ? .normal : .dragging
                    } label: {
                        Image(systemName: mapState == .dragging ? "mappin.and.ellipse" : "map")
                    }.tint(mapState == .dragging ? .red : .primary)
                }
            }
            ToolbarItem(placement: .automatic) {
                Button {
                    speechOn.toggle()
                } label: {
                    Image(systemName: "speaker.wave.3.fill")
                }
                .tint(speechOn ? .accentColor : .primary)
            }
            ToolbarItem(placement: .automatic) {
                Button {
                    showHome.toggle()
                    doRoutePlanning()
                } label: {
                    Image(systemName: showHome ? "house.fill" : "house.slash.fill")
                }
            }
            ToolbarItem(placement: .automatic) {
                Button {
                    showLayer.toggle()
                } label: {
                    Image(systemName: "square.3.layers.3d.top.filled")
                }
            }
        }
        .onChange(of: router.routeBearing) {
            updateCameraHeading()
        }
        .onChange(of: router.transportMode) {
            doRoutePlanning()
        }
        .onChange(of: router.locator.headingDegrees) {
            guard let last = lastNavHeading else {
                lastNavHeading = router.locator.headingDegrees
                updateVoiceNavi()
                return
            }
            if angleDelta(router.locator.headingDegrees, last) >= 20 {
                lastNavHeading = router.locator.headingDegrees
                updateVoiceNavi()
            }
        }
        .onChange(of: router.locator.location) {
            router.updateRoute()
            guard let userPos = router.location() else { return }
            handleLocationUpdate(userPos)
            handleVoiceNavigation(userPos)
        }
        .task {
            if let currentLoc = router.location() {
                print("---> current location: \(currentLoc.coordinate.latitude) \(currentLoc.coordinate.longitude)")
            }
            
            if let home = places.first(where: { $0.isHomePlace }) {
                homePlace = home
                print("---> homePlace: \(homePlace.name) \(homePlace.lat) \(homePlace.lon)")
            } else {
                print("---> NO home")
            }
            
            // if the selected place is home, show it
            if place.isHomePlace {
                showHome = true
            }
            
            doRoutePlanning()
        }
        .lookAroundViewer(isPresented: $looker.showingLookAround, initialScene: looker.scene)
    }
    
    private func doRoutePlanning() {
        router.reset()
        let thePlace = showHome ? homePlace : place
        // don't calculate the route to thePlace if it is too far
        if router.crowDistanceDouble(place: thePlace) <= searcher.searchRange {
            router.tgtLocation = thePlace.location
        }
        router.getRoute()
        updateCameraHeading()
    }
    
    private func handleVoiceNavigation(_ location: CLLocation) {
        if let last = lastVoiceTriggerLocation {
            let distance = location.distance(from: last)
            guard distance >= 20 else { return }
            updateVoiceNavi()
            lastVoiceTriggerLocation = location
        } else {
            lastVoiceTriggerLocation = location
        }
    }
    
    private func handleLocationUpdate(_ location: CLLocation) {
        if let last = lastCameraLocation {
            let distance = location.distance(from: last)
            guard distance >= 5 else { return }
        }
        lastCameraLocation = location
        updateCameraHeading()
    }
    
    private func crowDistance() -> Double {
        if let userPos = router.location(), let tgtLocation = router.tgtLocation {
            return userPos.distance(from: tgtLocation)
        }
        return Double.greatestFiniteMagnitude
    }
    
    private func updateVoiceNavi() {
        if speechOn {
            voiceNavi.updateNavigation(angle: (router.routeBearing - router.locator.headingDegrees), distance: crowDistance())
        }
    }
    
    private func angleDelta(_ a: Double, _ b: Double) -> Double {
        let diff = abs(a - b).truncatingRemainder(dividingBy: 360)
        return min(diff, 360 - diff)
    }
    
    private func updateCameraHeading() {
        guard let userLocation = router.location(),
              let currentCamera = cameraPosition.camera else { return }
        
        let newCamera = MapCamera(
            centerCoordinate: userLocation.coordinate,
            distance: currentCamera.distance,
            heading: router.routeBearing,
            pitch: currentCamera.pitch
        )
        
        cameraPosition = .camera(newCamera)
    }
    
}
