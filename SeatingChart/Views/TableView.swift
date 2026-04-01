import SwiftUI

struct TableView: View {
    @EnvironmentObject var appState: AppState
    let seatCount = 22

    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let maxRadius = min(geometry.size.width, geometry.size.height) / 2
            let tableRadius = maxRadius * 0.42
            let seatOrbitRadius = maxRadius * 0.78

            ZStack {
                // Table circle
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.brown.opacity(0.15),
                                Color.brown.opacity(0.25)
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: tableRadius
                        )
                    )
                    .frame(width: tableRadius * 2, height: tableRadius * 2)
                    .overlay(
                        Circle()
                            .stroke(Color.brown.opacity(0.4), lineWidth: 2)
                    )
                    .position(center)

                // Table label
                VStack(spacing: 4) {
                    Text("Round Table")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.brown.opacity(0.6))
                    Text("\(assignedCount)/\(seatCount) seats filled")
                        .font(.caption)
                        .foregroundColor(.brown.opacity(0.4))
                }
                .position(center)

                // Seats
                ForEach(0..<seatCount, id: \.self) { index in
                    let angle = (2 * Double.pi * Double(index) / Double(seatCount)) - Double.pi / 2
                    let x = center.x + seatOrbitRadius * cos(angle)
                    let y = center.y + seatOrbitRadius * sin(angle)

                    SeatView(seatIndex: index)
                        .position(x: x, y: y)
                }
            }
        }
        .background(Color(nsColor: .textBackgroundColor))
    }

    private var assignedCount: Int {
        appState.seatAssignments.count
    }
}
