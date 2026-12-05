//
//  PlaceRow.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/03.
//
import SwiftUI


struct PlaceRow: View {
    @Environment(RouteManager.self) private var router
    @State private var showEdit = false

    let place: PlaceModel
    let onSelect: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onSelect) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(place.name).font(.headline)
                    Text(place.fullAddress)
                    Text(router.crowDistance(place: place))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                showEdit = true
            } label: {
                Image(systemName: "pencil.circle")
                    .font(.title)
                    .foregroundStyle(.blue)
                    .padding(8)
            }
            .buttonStyle(.plain)
        }
        .padding(5)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.blue.opacity(0.12))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.blue.opacity(0.4), lineWidth: 1)
                }
        }
        .sheet(isPresented: $showEdit) {
            EditPlaceView(place: place)
                .presentationDetents([.medium])
        }
    }
}

struct EditPlaceView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var place: PlaceModel

    var body: some View {
        NavigationStack {
            ZStack(alignment: .topLeading) {
                AppBackground().ignoresSafeArea()
                
                Form {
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
                }
                
                .padding(5)
                .navigationTitle("Edit Place")
                .toolbar {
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
