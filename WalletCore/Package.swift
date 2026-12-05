// swift-tools-version:5.3
import PackageDescription

let package = Package(
    name: "WalletCore",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "WalletCore", targets: ["WalletCore"]),
        .library(name: "WalletCoreSwiftProtobuf", targets: ["WalletCoreSwiftProtobuf"])
    ],
    dependencies: [],
    targets: [
        .binaryTarget(
            name: "WalletCore",
            url: "https://github.com/trustwallet/wallet-core/releases/download/4.10.1/WalletCore.xcframework.zip",
            checksum: "cc63a5b602f3f7bcd468e2153df56ea244beff5fa9ec2393c1f5fe4aaf4c7b2c"
        ),
        .binaryTarget(
            name: "WalletCoreSwiftProtobuf",
            url: "https://github.com/trustwallet/wallet-core/releases/download/4.10.1/WalletCoreSwiftProtobuf.xcframework.zip",
            checksum: "76805f273f718be02713183784a1f55ea923c43e0326887bb5c29c31a48fd08d"
        )
    ]
)
