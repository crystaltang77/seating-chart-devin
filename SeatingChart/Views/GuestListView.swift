import SwiftUI
import UniformTypeIdentifiers

struct GuestListView: View {
    @EnvironmentObject var appState: AppState
    @State private var newName = ""
    @State private var newCompany = ""
    @State private var editingGuest: Guest? = nil
    @State private var editName = ""
    @State private var editCompany = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Guests")
                    .font(.headline)
                Spacer()
                Text("\(appState.guests.count) total")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            .padding(.vertical, 12)

            Divider()

            // Add guest form
            VStack(spacing: 8) {
                TextField("Name", text: $newName)
                    .textFieldStyle(.roundedBorder)
                TextField("Company", text: $newCompany)
                    .textFieldStyle(.roundedBorder)
                Button(action: addGuest) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Guest")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                .disabled(newName.isEmpty)
            }
            .padding()

            Divider()

            // Unassigned guests
            HStack {
                Text("Unassigned")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(appState.unassignedGuests.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Color.orange.opacity(0.2)))
            }
            .padding(.horizontal)
            .padding(.top, 10)
            .padding(.bottom, 4)

            ScrollView {
                LazyVStack(spacing: 4) {
                    if appState.unassignedGuests.isEmpty {
                        Text("All guests are seated")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                    } else {
                        ForEach(appState.unassignedGuests) { guest in
                            guestRow(guest: guest, seatNumber: nil)
                                .onDrag {
                                    NSItemProvider(object: guest.id.uuidString as NSString)
                                }
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            }
            .frame(maxHeight: 220)
            .onDrop(of: [UTType.plainText], isTargeted: nil) { providers in
                handleUnassignDrop(providers: providers)
            }

            Divider()

            // All guests
            HStack {
                Text("All Guests")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                if !appState.guests.isEmpty {
                    Button(role: .destructive) {
                        appState.guests.removeAll()
                        appState.seatAssignments.removeAll()
                    } label: {
                        Text("Clear All")
                            .font(.caption)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.red.opacity(0.7))
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
            .padding(.bottom, 4)

            ScrollView {
                LazyVStack(spacing: 4) {
                    if appState.guests.isEmpty {
                        Text("No guests added yet")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                    } else {
                        ForEach(appState.guests) { guest in
                            let seat = appState.seatForGuest(guest.id)
                            guestRow(guest: guest, seatNumber: seat.map { $0 + 1 })
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            }
        }
        .frame(maxHeight: .infinity)
        .background(Color(nsColor: .controlBackgroundColor))
        .sheet(item: $editingGuest) { guest in
            editGuestSheet(guest: guest)
        }
    }

    // MARK: - Subviews

    private func guestRow(guest: Guest, seatNumber: Int?) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(guest.name)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                Text(guest.company)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if let seat = seatNumber {
                Text("Seat \(seat)")
                    .font(.system(size: 10))
                    .foregroundColor(.accentColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Color.accentColor.opacity(0.1)))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 6).fill(Color(nsColor: .controlBackgroundColor)))
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.gray.opacity(0.15), lineWidth: 1)
        )
        .contextMenu {
            Button("Edit") {
                editingGuest = guest
                editName = guest.name
                editCompany = guest.company
            }
            if seatNumber != nil {
                Button("Remove from Seat") {
                    appState.unassignGuest(guest.id)
                }
            }
            Divider()
            Button("Delete", role: .destructive) {
                appState.removeGuest(guest)
            }
        }
    }

    private func editGuestSheet(guest: Guest) -> some View {
        VStack(spacing: 16) {
            Text("Edit Guest")
                .font(.headline)
            TextField("Name", text: $editName)
                .textFieldStyle(.roundedBorder)
            TextField("Company", text: $editCompany)
                .textFieldStyle(.roundedBorder)
            HStack {
                Button("Cancel") {
                    editingGuest = nil
                }
                .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    appState.updateGuest(guest, name: editName, company: editCompany)
                    editingGuest = nil
                }
                .keyboardShortcut(.defaultAction)
                .disabled(editName.isEmpty)
            }
        }
        .padding(20)
        .frame(width: 300)
    }

    // MARK: - Actions

    private func addGuest() {
        guard !newName.isEmpty else { return }
        appState.addGuest(name: newName, company: newCompany)
        newName = ""
        newCompany = ""
    }

    private func handleUnassignDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        provider.loadObject(ofClass: NSString.self) { nsString, _ in
            guard let idString = nsString as? String,
                  let guestID = UUID(uuidString: idString) else { return }
            DispatchQueue.main.async {
                appState.unassignGuest(guestID)
            }
        }
        return true
    }
}
