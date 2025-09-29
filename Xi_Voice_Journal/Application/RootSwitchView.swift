import SwiftUI

struct RootSwitchView: View {
    @EnvironmentObject private var appRouter: AppRouter
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Group {
            switch appRouter.route {
            case .onboarding:
                IntroductionRootView()
            case .home:
                HomeRootView()
            }
        }
        .task { decideInitialRoute() }
    }

    private func decideInitialRoute() {
        let local = LocalDataClient(modelContext: modelContext)
        let helper = NameDataHelper(localData: local)
        do {
            if let n = try helper.loadExistingName(), !n.isEmpty {
                appRouter.route = .home
                return
            }
        } catch { }
        appRouter.route = .onboarding
    }
}
