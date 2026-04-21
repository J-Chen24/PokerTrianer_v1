import SwiftUI

struct SpotPackLibraryView: View {
    @StateObject var viewModel: SpotPackLibraryViewModel
    @State private var showingCreateSheet = false
    @State private var newPackName = ""

    var body: some View {
        List {
            Section {
                Text("Spot packs group built-in and custom spots into reusable sets for training and simulation. Packs stay on this device.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if viewModel.packs.isEmpty {
                Section("Packs") {
                    Text("No packs yet.")
                        .foregroundStyle(.secondary)
                }
            } else {
                Section("Packs") {
                    ForEach(viewModel.packs) { pack in
                        NavigationLink {
                            SpotPackDetailView(viewModel: viewModel, packID: pack.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(pack.name)
                                Text("\(pack.spotCount) spot\(pack.spotCount == 1 ? "" : "s")")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: viewModel.deletePacks)
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Spot Packs")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("New") {
                    newPackName = ""
                    showingCreateSheet = true
                }
            }
        }
        .sheet(isPresented: $showingCreateSheet) {
            NavigationStack {
                Form {
                    Section("New Pack") {
                        TextField("Name", text: $newPackName)
                    }
                }
                .navigationTitle("New Pack")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            showingCreateSheet = false
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Create") {
                            viewModel.createPack(name: newPackName)
                            showingCreateSheet = false
                        }
                        .disabled(newPackName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
        .onAppear {
            viewModel.loadAll()
        }
    }
}

private struct SpotPackDetailView: View {
    @ObservedObject var viewModel: SpotPackLibraryViewModel
    let packID: UUID
    @State private var showingRenameSheet = false
    @State private var renameValue = ""

    private var pack: SpotPack? {
        viewModel.packs.first(where: { $0.id == packID })
    }

    var body: some View {
        Group {
            if let pack {
                List {
                    Section("Spots in Pack") {
                        let membership = viewModel.spots(in: pack)
                        if membership.isEmpty {
                            Text("No spots in this pack yet.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(membership) { spot in
                                spotRow(spot: spot, isMember: true, pack: pack)
                            }
                        }
                    }

                    Section("Available Spots") {
                        let memberIDs = Set(pack.spotIDs)
                        let nonMembers = viewModel.availableSpots.filter { !memberIDs.contains($0.id) }
                        if nonMembers.isEmpty {
                            Text("All known spots are already in this pack.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(nonMembers) { spot in
                                spotRow(spot: spot, isMember: false, pack: pack)
                            }
                        }
                    }
                }
                .navigationTitle(pack.name)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Rename") {
                            renameValue = pack.name
                            showingRenameSheet = true
                        }
                    }
                }
                .sheet(isPresented: $showingRenameSheet) {
                    NavigationStack {
                        Form {
                            Section("Rename Pack") {
                                TextField("Name", text: $renameValue)
                            }
                        }
                        .navigationTitle("Rename")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") { showingRenameSheet = false }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Save") {
                                    viewModel.rename(pack: pack, newName: renameValue)
                                    showingRenameSheet = false
                                }
                                .disabled(renameValue.trimmingCharacters(in: .whitespaces).isEmpty)
                            }
                        }
                    }
                }
            } else {
                Text("Pack not found.")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func spotRow(spot: DecisionSpot, isMember: Bool, pack: SpotPack) -> some View {
        Button {
            viewModel.toggle(spot: spot, in: pack)
        } label: {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(spot.summaryTitle)
                    Text("\(spot.source.title) • \(spot.summarySubtitle)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: isMember ? "minus.circle" : "plus.circle")
                    .foregroundStyle(isMember ? Color.red : Color.accentColor)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        SpotPackLibraryView(viewModel: SpotPackLibraryViewModel())
    }
}
