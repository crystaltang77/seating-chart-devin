import SwiftUI

struct VersionsSidebarView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingSaveDialog = false
    @State private var newVersionName = ""
    @State private var renamingVersion: SeatingChartVersion? = nil
    @State private var renameText = ""
    @State private var showingRenameDialog = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Versions")
                    .font(.headline)
                Spacer()
                Button(action: {
                    newVersionName = appState.currentVersionName
                    showingSaveDialog = true
                }) {
                    Image(systemName: "square.and.arrow.down")
                }
                .buttonStyle(.borderless)
                .help("Save current arrangement as a new version")
            }
            .padding(.horizontal)
            .padding(.vertical, 12)

            Divider()

            // Current version info
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(appState.currentVersionName)
                        .font(.system(size: 13, weight: .medium))
                }
                Spacer()
                Button("Save") {
                    newVersionName = appState.currentVersionName
                    showingSaveDialog = true
                }
                .controlSize(.small)
                .buttonStyle(.borderedProminent)
            }
            .padding()

            Divider()

            // Saved versions list
            if appState.savedVersions.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "tray")
                        .font(.largeTitle)
                        .foregroundColor(.secondary.opacity(0.5))
                    Text("No saved versions")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Save your current arrangement to create a version")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(sortedVersions) { version in
                            versionCard(version: version)
                        }
                    }
                    .padding(8)
                }
            }
        }
        .frame(maxHeight: .infinity)
        .background(Color(nsColor: .controlBackgroundColor))
        .alert("Save Version", isPresented: $showingSaveDialog) {
            TextField("Version name", text: $newVersionName)
            Button("Save") {
                guard !newVersionName.isEmpty else { return }
                appState.saveVersion(name: newVersionName)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Enter a name for this seating chart version.")
        }
        .alert("Rename Version", isPresented: $showingRenameDialog) {
            TextField("New name", text: $renameText)
            Button("Rename") {
                if let version = renamingVersion {
                    appState.renameVersion(version, to: renameText)
                }
                renamingVersion = nil
            }
            Button("Cancel", role: .cancel) {
                renamingVersion = nil
            }
        }
    }

    // MARK: - Subviews

    private func versionCard(version: SeatingChartVersion) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(version.name)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                Spacer()
                Text("\(version.guests.count) guests")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
            HStack {
                Text(version.createdAt, style: .date)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                Text(version.createdAt, style: .time)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color(nsColor: .controlBackgroundColor)))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            appState.loadVersion(version)
        }
        .contextMenu {
            Button("Load") {
                appState.loadVersion(version)
            }
            Button("Rename") {
                renamingVersion = version
                renameText = version.name
                showingRenameDialog = true
            }
            Divider()
            Button("Delete", role: .destructive) {
                appState.deleteVersion(version)
            }
        }
    }

    private var sortedVersions: [SeatingChartVersion] {
        appState.savedVersions.sorted { $0.createdAt > $1.createdAt }
    }
}
