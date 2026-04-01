import SwiftUI
import UniformTypeIdentifiers

struct SeatView: View {
    @EnvironmentObject var appState: AppState
    let seatIndex: Int
    @State private var isDropTargeted = false

    var guest: Guest? {
        appState.guestForSeat(seatIndex)
    }

    var body: some View {
        VStack(spacing: 2) {
            // Seat number badge
            Text("\(seatIndex + 1)")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 18, height: 18)
                .background(Circle().fill(guest != nil ? Color.accentColor : Color.gray))

            // Guest card or empty placeholder
            if let guest = guest {
                GuestCardView(guest: guest, isCompact: true)
                    .onDrag {
                        NSItemProvider(object: guest.id.uuidString as NSString)
                    }
                    .contextMenu {
                        Button("Remove from Seat") {
                            appState.unassignSeat(seatIndex)
                        }
                    }
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(isDropTargeted ? Color.accentColor.opacity(0.15) : Color.gray.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(
                                isDropTargeted ? Color.accentColor : Color.gray.opacity(0.25),
                                style: StrokeStyle(lineWidth: 1, dash: [4])
                            )
                    )
                    .frame(width: 76, height: 36)
                    .overlay(
                        Text("Empty")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary)
                    )
            }
        }
        .onDrop(of: [UTType.plainText], isTargeted: $isDropTargeted) { providers in
            handleDrop(providers: providers)
        }
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        provider.loadObject(ofClass: NSString.self) { nsString, _ in
            guard let idString = nsString as? String,
                  let guestID = UUID(uuidString: idString) else { return }
            DispatchQueue.main.async {
                appState.assignGuestToSeat(guestID: guestID, seatIndex: seatIndex)
            }
        }
        return true
    }
}
