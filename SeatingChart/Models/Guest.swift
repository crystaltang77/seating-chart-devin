import Foundation

struct Guest: Identifiable, Codable, Hashable, Equatable {
    let id: UUID
    var name: String
    var company: String

    init(id: UUID = UUID(), name: String, company: String) {
        self.id = id
        self.name = name
        self.company = company
    }
}
