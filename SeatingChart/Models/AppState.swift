import Foundation
import SwiftUI

class AppState: ObservableObject {
    @Published var guests: [Guest] = []
    @Published var seatAssignments: [Int: UUID] = [:]
    @Published var savedVersions: [SeatingChartVersion] = []
    @Published var currentVersionName: String = "Untitled"

    private let saveURL: URL

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDir = appSupport.appendingPathComponent("SeatingChart", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        self.saveURL = appDir.appendingPathComponent("versions.json")
        loadVersions()
    }

    // MARK: - Guest Management

    func addGuest(name: String, company: String) {
        let guest = Guest(name: name, company: company)
        guests.append(guest)
    }

    func removeGuest(_ guest: Guest) {
        guests.removeAll { $0.id == guest.id }
        seatAssignments = seatAssignments.filter { $0.value != guest.id }
    }

    func updateGuest(_ guest: Guest, name: String, company: String) {
        if let index = guests.firstIndex(where: { $0.id == guest.id }) {
            guests[index].name = name
            guests[index].company = company
        }
    }

    // MARK: - Seat Management

    func assignGuestToSeat(guestID: UUID, seatIndex: Int) {
        let sourceSeat = seatAssignments.first(where: { $0.value == guestID })?.key
        let existingGuestID = seatAssignments[seatIndex]

        if let sourceSeat = sourceSeat, let existingGuestID = existingGuestID {
            // Both seats occupied: swap
            seatAssignments[sourceSeat] = existingGuestID
            seatAssignments[seatIndex] = guestID
        } else {
            // Simple move
            if let sourceSeat = sourceSeat {
                seatAssignments.removeValue(forKey: sourceSeat)
            }
            seatAssignments[seatIndex] = guestID
        }
    }

    func unassignSeat(_ seatIndex: Int) {
        seatAssignments.removeValue(forKey: seatIndex)
    }

    func unassignGuest(_ guestID: UUID) {
        seatAssignments = seatAssignments.filter { $0.value != guestID }
    }

    func guestForSeat(_ seatIndex: Int) -> Guest? {
        guard let guestID = seatAssignments[seatIndex] else { return nil }
        return guests.first { $0.id == guestID }
    }

    func seatForGuest(_ guestID: UUID) -> Int? {
        return seatAssignments.first(where: { $0.value == guestID })?.key
    }

    var unassignedGuests: [Guest] {
        let assignedIDs = Set(seatAssignments.values)
        return guests.filter { !assignedIDs.contains($0.id) }
    }

    // MARK: - Version Management

    func saveVersion(name: String) {
        let version = SeatingChartVersion(
            name: name,
            seatAssignments: seatAssignments,
            guests: guests
        )
        savedVersions.append(version)
        currentVersionName = name
        persistVersions()
    }

    func loadVersion(_ version: SeatingChartVersion) {
        guests = version.guests
        seatAssignments = version.intSeatAssignments
        currentVersionName = version.name
    }

    func deleteVersion(_ version: SeatingChartVersion) {
        savedVersions.removeAll { $0.id == version.id }
        persistVersions()
    }

    func renameVersion(_ version: SeatingChartVersion, to newName: String) {
        if let index = savedVersions.firstIndex(where: { $0.id == version.id }) {
            savedVersions[index].name = newName
            persistVersions()
        }
    }

    // MARK: - Persistence

    private func persistVersions() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(savedVersions)
            try data.write(to: saveURL)
        } catch {
            print("Failed to save versions: \(error)")
        }
    }

    private func loadVersions() {
        do {
            let data = try Data(contentsOf: saveURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            savedVersions = try decoder.decode([SeatingChartVersion].self, from: data)
        } catch {
            // No saved data yet
        }
    }
}
