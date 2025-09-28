import SwiftUI

struct JournalSavedDialogView: View {
    @Environment(\.designSystem) private var ds
    let filename: String
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            ds.palette.backgroundOverlay.ignoresSafeArea()
            VStack(spacing: ds.spacing.md) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(ds.palette.textAccent)
                Text("Journal saved")
                    .font(.ds(ds.typography.sizeTitle, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                    .foregroundStyle(ds.palette.textPrimary)
                Text(filename)
                    .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                    .foregroundStyle(ds.palette.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)

                Button(action: onDismiss) {
                    Text("OK").frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle(design: ds))
            }
            .padding(ds.spacing.lg)
            .background(
                ds.palette.backgroundSecondary
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(ds.gradientGoldAccent(), lineWidth: 1)
            )
            .padding(.horizontal, ds.spacing.lg)
        }
    }
}

#Preview {
    JournalSavedDialogView(filename: "Journal 2025-09-28 12-00-00.m4a", onDismiss: {})
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}

