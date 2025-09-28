import SwiftUI

struct ConfirmDialogView: View {
    @Environment(\.designSystem) private var ds
    let title: String
    let message: String
    let cancelTitle: String
    let confirmTitle: String
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        ZStack {
            ds.palette.backgroundOverlay
                .ignoresSafeArea()
                .transition(.opacity)

            VStack(spacing: ds.spacing.md) {
                Text(title)
                    .font(.ds(ds.typography.sizeTitle, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                    .foregroundStyle(ds.palette.textPrimary)

                Text(message)
                    .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                    .foregroundStyle(ds.palette.textSecondary)
                    .multilineTextAlignment(.center)

                HStack(spacing: ds.spacing.md) {
                    Button(action: onCancel) {
                        Text(cancelTitle)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryButtonStyle(design: ds))

                    Button(action: onConfirm) {
                        Text(confirmTitle)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle(design: ds))
                }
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
            .transition(.scale.combined(with: .opacity))
        }
        .animation(.easeInOut(duration: 0.2), value: title)
    }
}

#Preview {
    ConfirmDialogView(
        title: "End Journal?",
        message: "Do you want to end the journal now?",
        cancelTitle: "Continue",
        confirmTitle: "End",
        onCancel: {},
        onConfirm: {}
    )
    .environment(\.designSystem, AppTheme.makeDesignSystem())
}

