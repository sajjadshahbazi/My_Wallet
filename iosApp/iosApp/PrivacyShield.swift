import UIKit

/// Covers the window with a blur while the app is inactive (app switcher) or the screen is
/// being recorded or mirrored. iOS cannot block screenshots.
final class PrivacyShield {

    private var shieldView: UIView?

    init() {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(refresh),
                           name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(refresh),
                           name: UIApplication.didBecomeActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(refresh),
                           name: UIScreen.capturedDidChangeNotification, object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private var keyWindow: UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    @objc private func refresh() {
        let isActive = UIApplication.shared.applicationState == .active
        let isCaptured = keyWindow?.screen.isCaptured ?? false
        if isActive && !isCaptured {
            shieldView?.removeFromSuperview()
            shieldView = nil
        } else if shieldView == nil, let window = keyWindow {
            let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemThickMaterial))
            blur.frame = window.bounds
            blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            window.addSubview(blur)
            shieldView = blur
        }
    }
}
