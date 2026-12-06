import SwiftUI
import Shared

@main
struct iOSApp: App {

    private let privacyShield = PrivacyShield()

    init() {
        let keychain = KeychainStore()
        IosKoinKt.startKoinIos(
            walletCoreBridge: SwiftWalletCoreBridge(),
            secretStoreBridge: keychain,
            keyValueStoreBridge: keychain
        )
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
