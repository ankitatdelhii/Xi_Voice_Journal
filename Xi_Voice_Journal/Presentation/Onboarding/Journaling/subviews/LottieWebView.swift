
import SwiftUI
import Lottie

/// A reusable SwiftUI view that plays a Lottie animation.
///
/// This view wraps the `LottieAnimationView` from the `lottie-ios` library,
/// making it easy to use within a SwiftUI view hierarchy.
public struct LottieAnimView: UIViewRepresentable {
    
    /// The name of the Lottie animation file, with or without extension ("happy" or "happy.json").
    public var filename: String
    
    /// The loop mode for the animation. Defaults to `.loop`.
    public var loopMode: LottieLoopMode = .loop
    
    /// The animation view instance.
    private let animationView = LottieAnimationView()

    /// Creates and configures the Lottie animation view for SwiftUI.
    public func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        
        // 1. Load the animation (supports both name-only and name+extension)
        animationView.animation = loadAnimation()

        // 2. Set animation properties
        animationView.contentMode = .scaleAspectFit
        animationView.loopMode = loopMode
        
        // 3. Play the animation
        animationView.play()
        
        // 4. Add the animation view as a subview and set constraints
        view.addSubview(animationView)
        animationView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            animationView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            animationView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            animationView.heightAnchor.constraint(equalTo: view.heightAnchor),
            animationView.widthAnchor.constraint(equalTo: view.widthAnchor)
        ])
                
        return view
    }

    /// This function is required by the protocol but is not needed for this implementation.
    public func updateUIView(_ uiView: UIView, context: Context) {}

    private func loadAnimation() -> LottieAnimation? {
        // If filename includes extension, split; else try both .json and .lottie
        let parts = (filename as NSString).lastPathComponent
        let ext = (filename as NSString).pathExtension
        let name = (filename as NSString).deletingPathExtension
        // 1) Try LottieAnimation.named without extension
        if let anim = LottieAnimation.named(name) { return anim }
        // 2) Try explicit extension if provided
        if !ext.isEmpty, let url = Bundle.main.url(forResource: name, withExtension: ext),
           let data = try? Data(contentsOf: url), let anim = try? LottieAnimation.from(data: data) {
            return anim
        }
        // 3) Try json
        if let url = Bundle.main.url(forResource: name, withExtension: "json"),
           let data = try? Data(contentsOf: url), let anim = try? LottieAnimation.from(data: data) {
            return anim
        }
        // 4) Try lottie
        if let url = Bundle.main.url(forResource: name, withExtension: "lottie"),
           let data = try? Data(contentsOf: url), let anim = try? LottieAnimation.from(data: data) {
            return anim
        }
        return nil
    }
}

// MARK: - Preview
#Preview {
    LottieAnimView(filename: "happy")
        .frame(width: 200, height: 200)
}
