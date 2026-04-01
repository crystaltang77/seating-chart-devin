import SwiftUI

struct GuestCardView: View {
    let guest: Guest
    var isCompact: Bool = false

    var body: some View {
        VStack(spacing: 1) {
            Text(guest.name)
                .font(isCompact ? .system(size: 10, weight: .semibold) : .body)
                .fontWeight(.medium)
                .lineLimit(1)
            Text(guest.company)
                .font(isCompact ? .system(size: 8) : .caption)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, isCompact ? 4 : 8)
        .padding(.vertical, isCompact ? 3 : 6)
        .frame(width: isCompact ? 76 : nil)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.accentColor.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.accentColor.opacity(0.3), lineWidth: 1)
        )
    }
}
