//
//  ThisWayApp.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/02/06.
//

import SwiftUI
import SwiftData


@main
struct ThisWayApp: App {
    
    var sharedModelContainer: ModelContainer = {
        let appSupportDir = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!
        
        do {
            try FileManager.default.createDirectory(
                at: appSupportDir,
                withIntermediateDirectories: true
            )
        } catch {
            print("Couldn't create Application Support:", error)
            fatalError("Couldn't create Application Support directory: \(error)")
        }
        let storeURL = appSupportDir.appending(path: "thisway.sqlite")
        print("\n---> database at: \(storeURL.absoluteString)\n")
        let schema = Schema([PlaceModel.self])
        let config = ModelConfiguration(schema: schema, url: storeURL)
        do {
            return try ModelContainer(for: schema, configurations: config)
        } catch {
            print("Could not create ModelContainer:", error)
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
//                .onOpenURL { url in
//                    print("----> url: \(url)")
//                    
//                    guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
//                          let query = components.queryItems?.first(where: { $0.name == "query" })?.value
//                            else { return }
//                    
//                    let coord = query.split(separator: ",")
//                    
//                    guard coord.count == 2,
//                          let latitude = Double(coord[0]),
//                          let longitude = Double(coord[1]) else {
//                        return
//                    }
//                    print("----> url coord: \(coord)")
//                    // Use CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
//                }
        }
        .modelContainer(sharedModelContainer)
    }
}


/*
 
 https://maps.app.goo.gl/sZWhp6skF1C6U4XJ6
 
 */
