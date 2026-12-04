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


struct MapViewer: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(RouteManager.self) var router
    
    let place: PlaceModel
    @Binding var path: [NavDestination]
    
    // stored favorite places
    @Query private var places: [PlaceModel]
    
    // a place from the clipboard paste
    @State private var pastePlace = PlaceModel()
    
    @State private var voiceNavi = VoiceNavigator()
    @State private var speechOn: Bool = false
    
    @State private var cameraPosition: MapCameraPosition = .automatic
    
    @State private var lastNavHeading: Double?
    @State private var lastCameraLocation: CLLocation?
    @State private var lastVoiceTriggerLocation: CLLocation?
    
    @State private var looker = LookAroundSupport()
    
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
                        modeIcon()
                        Text(RouteManager.asString(router.remainingDistance))
                        Spacer()
                    }
                }
                Map(position: $cameraPosition) {
                    MapPolyline(router.route.polyline)
                        .stroke(Color.blue, style: StrokeStyle(
                            lineWidth: 5, lineCap: .round,
                            dash: router.transportMode == MKDirectionsTransportType.walking.rawValue ? [1, 10] : [])
                        )
                        .mapOverlayLevel(level: .aboveLabels)
                    if let location = router.locator.location {
                        Annotation("", coordinate: location.coordinate) {
                            Image(systemName: "location.north.circle")
                                .resizable()
                                .rotationEffect(
                                    .degrees(router.routeBearing - router.locator.headingDegrees)
                                )
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(.red, .red)
                                .font(.system(size: 40))
                        }
                    }
                    if router.route.polyline.pointCount > 0 {
                        let lastPoint = router.route.polyline.points()[router.route.polyline.pointCount - 1]

                        Annotation("", coordinate: lastPoint.coordinate) {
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
                    
                    // from the clipboard
                    if !pastePlace.isEmptyPlace {
                        Annotation("", coordinate: pastePlace.coordinates) {
                            if pastePlace.showPopup {
                                DestinationPopup(place: pastePlace)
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
                                        pastePlace.showPopup = true
                                    }
                            }
                        }
                    }
                    
                }
                .simultaneousGesture(TapGesture().onEnded {
                    place.showPopup = false
                    pastePlace.showPopup = false
                })
                .mapStyle(mapStyle)
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                    MapScaleView()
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
                    Image(systemName: "figure.walk")
                        .tag(MKDirectionsTransportType.walking.rawValue)
                    
                    Image(systemName: "car")
                        .tag(MKDirectionsTransportType.automobile.rawValue)
                    
                    Image(systemName: "bicycle")
                        .tag(MKDirectionsTransportType.cycling.rawValue)
                }
                .pickerStyle(.segmented)
                .frame(width: 200)
            }
            ToolbarItem(placement: .topBarTrailing) {
                ClipboardView() { coord in
                    // here only when coord is good, else nothing happends
                    pastePlace.placeId = UUID()
                    pastePlace.lat = coord.latitude
                    pastePlace.lon = coord.longitude
                    cameraPosition = .region(MKCoordinateRegion(
                        center: coord,
                        span: MKCoordinateSpan(latitudeDelta: 0.01,longitudeDelta: 0.01))
                    )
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
                    if let home = HomeLocation.current {
                        let location = CLLocation(latitude: home.latitude, longitude: home.longitude)
                        router.tgtLocation = location
                        router.getRoute()
                    }
                } label: {
                    Image(systemName: "house.fill")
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
            doRoutePlanning()
            // 35.6816, 139.77555
            // print("----> MapView place.coordinates: \(place.coordinates)")
        }
        .lookAroundViewer(isPresented: $looker.showingLookAround, initialScene: looker.scene)
    }
    
    private func doRoutePlanning() {
        if place.isEmptyPlace {
            router.reset()
        } else {
            router.tgtLocation = place.location
            router.getRoute()
            updateCameraHeading()
        }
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
