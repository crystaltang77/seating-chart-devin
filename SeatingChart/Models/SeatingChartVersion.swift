import Foundation

struct SeatingChartVersion: Identifiable, Codable {
    let id: UUID
    var name: String
    var createdAt: Date
    var seatAssignments: [String: UUID]
    var guests: [Guest]

    init(id: UUID = UUID(), name: String, createdAt: Date = Date(), seatAssignments: [Int: UUID], guests: [Guest]) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.seatAssignments = Dictionary(uniqueKeysWithValues: seatAssignments.map { (String($0.key), $0.value) })
        self.guests = guests
    }

    var intSeatAssignments: [Int: UUID] {
        Dictionary(uniqueKeysWithValues: seatAssignments.compactMap { key, value in
            guard let intKey = Int(key) else { return nil }
            return (intKey, value)
        })
    }
}
