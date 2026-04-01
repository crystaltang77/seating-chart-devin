import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()

    var body: some View {
        HStack(spacing: 0) {
            GuestListView()
                .frame(width: 260)

            Divider()

            TableView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Divider()

            VersionsSidebarView()
                .frame(width: 240)
        }
        .environmentObject(appState)
    }
}
