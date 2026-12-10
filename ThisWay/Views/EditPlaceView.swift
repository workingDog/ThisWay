//
//  EditPlaceView.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/06.
//
import SwiftUI
import SwiftData


enum EditingMode: UInt {
    case isAdding = 0
    case isEditing = 1
    case allowFavorite = 2
}

struct EditPlaceView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var place: PlaceModel
    let editingMode: EditingMode
    
    @State private var latitude = ""
    @State private var longitude = ""
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .topLeading) {
                AppBackground().ignoresSafeArea()
                
                VStack {
                    
                    if editingMode == .isAdding {
                        HStack {
                            Spacer()
                            Button("Save") {
                                savePlace()
                                dismiss()
                            }
                            .disabled(!isValidCoordinate)
                            
                            Button("Cancel") {
                                dismiss()
                            }
                            Spacer()
                        }.buttonStyle(.borderedProminent)
                    }
                    
                    Form {
                        Section {
                            TextField("Latitude", text: $latitude)
                                .keyboardType(.numbersAndPunctuation)
                                .foregroundStyle(isValidLat ? .primary : Color.red)
                            TextField("Longitude", text: $longitude)
                                .keyboardType(.numbersAndPunctuation)
                                .foregroundStyle(isValidLon ? .primary : Color.red)
                        } header: {
                            HStack {
                                Text("Latitude: −90 to 90  ")
                                    .foregroundStyle(isValidLat ? Color.accentColor : Color.red)
                                Text("Longitude: −180 to 180")
                                    .foregroundStyle(isValidLon ? Color.accentColor : Color.red)
                            }
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Name")
                                .font(.subheadline)
                                .foregroundStyle(Color.accentColor)
                            TextField("Enter name", text: $place.name)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Full address")
                                .font(.subheadline)
                                .foregroundStyle(Color.accentColor)
                            TextField("Enter full address", text: $place.fullAddress)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Short address")
                                .font(.subheadline)
                                .foregroundStyle(Color.accentColor)
                            TextField("Enter short address", text: $place.shortAddress)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Phone")
                                .font(.subheadline)
                                .foregroundStyle(Color.accentColor)
                            TextField("Enter phone number", text: $place.phone)
                                .keyboardType(.phonePad)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Note")
                                .font(.subheadline)
                                .foregroundStyle(Color.accentColor)
                            TextField("Enter note", text: $place.note, axis: .vertical)
                                .lineLimit(4...6)
                        }
                        if editingMode == .allowFavorite {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("Favorite").font(.subheadline).foregroundStyle(Color.accentColor)
                                    Toggle("", isOn: $place.isFavorite).frame(width: 100)
                                    Spacer()
                                }
                            }
                        }
                    }
                    .padding(5)
                    .navigationTitle(editingMode == .isAdding ? "Add place" : "Edit place")
                    .toolbar {
                        if editingMode != .isAdding {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") {
                                    if isValidCoordinate,
                                       let lat = Double(latitude),
                                       let lon = Double(longitude) {
                                        place.lat = lat
                                        place.lon = lon
                                    }
                                    dismiss()
                                }
                            }
                        }
                    }
                }
            }
            .onAppear {
                latitude = String(place.lat)
                longitude = String(place.lon)
            }
            .onChange(of: place.isFavorite) {
                if place.isFavorite {
                    savePlace()
                } else {
                    removePlace()
                }
            }
        }
    }
    
    private func savePlace() {
        do {
            if place.isFavorite {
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
    
    private func removePlace() {
            modelContext.delete(place)
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete place: \(error)")
        }
    }

    private var isValidCoordinate: Bool {
        return isValidLat && isValidLon
    }

    private var isValidLat: Bool {
        guard let lat = Double(latitude) else {
            return false
        }
        return lat.isFinite && (-90...90).contains(lat)
    }
    
    private var isValidLon: Bool {
        guard let lon = Double(longitude) else {
            return false
        }
        return lon.isFinite && (-180...180).contains(lon)
    }
    
}

