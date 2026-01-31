// swift-tools-version:6.0
// PDFBrain - Searchable PDF collection with vector search

import PackageDescription

let package = Package(
    name: "PDFBrain",
    platforms: [.macOS(.v15)],
    products: [.executable(name: "pdfbrain", targets: ["PDFBrain"])],
    targets: [.executableTarget(name: "PDFBrain", swiftSettings: [.swiftLanguageMode(.v6)])]
)
