# SeatingChart

A macOS SwiftUI app for creating and managing seating charts for a round table with 22 seats.

## Features

- **Round table layout** with 22 numbered seats arranged in a circle
- **Name cards** for each guest (name and company)
- **Drag and drop** to assign guests to seats, swap between seats, or unassign
- **Version management** to save, load, rename, and delete different seating arrangements
- **Persistent storage** of saved versions across app launches

## Requirements

- macOS 13.0+
- Xcode 15.0+

## Getting Started

1. Open `SeatingChart.xcodeproj` in Xcode
2. Select your development team in the project settings (Signing & Capabilities)
3. Build and run (Cmd+R)

## Usage

### Adding Guests
Use the left panel to add guests by entering a name and company, then clicking "Add Guest".

### Assigning Seats
- **Drag** a guest from the unassigned list and **drop** onto a seat
- **Drag** between seats to **swap** two guests
- **Drag** a seated guest back to the unassigned list to remove them from their seat
- **Right-click** a seated guest for a context menu with "Remove from Seat"

### Managing Versions
- Click **Save** in the right panel to save the current arrangement as a named version
- **Click** a saved version to load it
- **Right-click** a version to rename or delete it
