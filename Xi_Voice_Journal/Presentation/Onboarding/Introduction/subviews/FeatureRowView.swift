import SwiftUI

struct FeatureRowView: View {
    @Environment(\.designSystem) private var ds
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top, spacing: ds.spacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(ds.palette.backgroundSecondary.opacity(0.6))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ds.palette.textAccent)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                    .foregroundStyle(ds.palette.textPrimary)
                Text(subtitle)
                    .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                    .foregroundStyle(ds.palette.textSecondary)
            }

            Spacer(minLength: 0)
        }
    }
}

#Preview {
    FeatureRowView(icon: "waveform", title: "Hands‑free Recording", subtitle: "Record your thoughts with a single tap.")
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}

