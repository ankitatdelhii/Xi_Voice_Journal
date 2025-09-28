import SwiftUI
import Combine

@MainActor
protocol CaptureNameRootViewModeling: ObservableObject {
    var name: String { get set }
    var isValid: Bool { get }
    func onAppear() async
    func onContinueTap() async
}

@MainActor
final class CaptureNameRootViewModel: CaptureNameRootViewModeling {
    @Published var name: String = "" {
        didSet { /* trigger validation via computed */ }
    }

    private let nameDataHelper: NameDataHelperProtocol

    init(nameDataHelper: NameDataHelperProtocol) {
        self.nameDataHelper = nameDataHelper
    }

    var isValid: Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.count >= 2
    }

    func onAppear() async {
        do {
            if let value = try nameDataHelper.loadExistingName() {
                name = value
            }
        } catch { }
    }

    func onContinueTap() async {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        do {
            try nameDataHelper.saveOrReplaceName(trimmed)
        } catch {
            // In a future iteration, surface an alert via VM state
        }
    }
}
