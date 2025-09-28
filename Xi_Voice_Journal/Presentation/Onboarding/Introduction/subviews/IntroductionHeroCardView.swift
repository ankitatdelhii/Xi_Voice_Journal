import SwiftUI

struct IntroductionHeroCardView: View {
    @Environment(\.designSystem) private var ds

    var body: some View {
        VStack(alignment: .leading, spacing: ds.spacing.md) {
            ZStack {
                Circle()
                    .fill(ds.gradientGoldAccent())
                    .frame(width: 72, height: 72)
                    .opacity(0.15)

                Image(systemName: "mic.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(ds.palette.textAccent)
            }

            Text("Speak. We organize.")
                .font(.ds(ds.typography.sizeTitle, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                .foregroundStyle(ds.palette.textPrimary)

            Text("Stay present while your journal takes shape in the background.")
                .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                .foregroundStyle(ds.palette.textSecondary)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 220, alignment: .leading)
    }
}

#Preview {
    IntroductionHeroCardView()
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}

