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
        }
        .modelContainer(sharedModelContainer)
    }
}
