//
//  EditPlaceView.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/06.
//
import SwiftUI
import SwiftData


struct EditPlaceView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var place: PlaceModel
    let isAdding: Bool
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .topLeading) {
                AppBackground().ignoresSafeArea()
                
                VStack {
                    
                    if isAdding {
                        HStack {
                            Spacer()
                            Button("Save") {
                                savePlace()
                                dismiss()
                            }
                            .disabled(!isValidCoordinate(lat: place.lat, lon: place.lon))
                            
                            Button("Cancel") {
                                dismiss()
                            }
                            Spacer()
                        }.buttonStyle(.borderedProminent)
                    }
                    
                    Form {
                        Section {
                            TextField("Latitude", value: $place.lat, format: .number)
                                .keyboardType(.decimalPad)
                            
                            TextField("Longitude", value: $place.lon, format: .number)
                                .keyboardType(.decimalPad)
                        } header: {
                            Text("Latitude: −90 to 90. Longitude: −180 to 180.").foregroundStyle(Color.accentColor)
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
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Favorite").font(.subheadline).foregroundStyle(Color.accentColor)
                                Toggle("", isOn: $place.isFavorite).frame(width: 100)
                                Spacer()
                            }
                        }
                    }
                    .padding(5)
                    .navigationTitle(isAdding ? "Add place" : "Edit place")
                    .toolbar {
                        if !isAdding {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") {
                                    dismiss()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func savePlace() {
        do {
            modelContext.insert(place)
            try modelContext.save()
        } catch {
            print(error)
        }
    }
    
    func isValidCoordinate(lat: Double, lon: Double) -> Bool {
        lat.isFinite &&
        lon.isFinite &&
        (-90...90).contains(lat) &&
        (-180...180).contains(lon)
    }

}

