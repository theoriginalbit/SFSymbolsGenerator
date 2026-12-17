//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

@testable import _SFSymbolsGeneratorCore
import Foundation
import SwiftStructureKitTestSupport
import Testing

@Suite(.tags(.renderer)) struct SFSymbolFrameworkExtensionsFileTests {
    @Test func `generates UIKit convenience accessors for valid symbols`() throws {
        let directory = try TempDir.create()
        defer { try? TempDir.remove(directory) }
        let context = try GeneratorTestContext.make(outputDirectory: directory, uiFrameworks: [.uiKit])
        let symbols = [
            SFSymbol(
                name: "circle.fill",
                availability: nil,
                replacementName: nil,
                replacementAvailability: nil,
                restriction: nil,
            ),
        ]

        let file = try #require(SFSymbolFrameworkExtensionsFile.generate(
            .uiKit,
            symbols: symbols,
            fileName: "SFSymbolResource+Shapes+UIKit.generated.swift",
            using: context,
        ))
        let outputURL = try #require(context.frameWorkConvenienceFile(.uiKit, for: SFSymbolCategory(key: "shapes")))

        try CodeGenerator().renderIfChanged(file, to: outputURL, using: context)
        let output = try String(decoding: Data(contentsOf: outputURL), as: UTF8.self)

        try expectRendered(output, equals: Fixtures.url("SFSymbolFrameworkUIKitExtensionsFile"))
    }

    @Test func `generates AppKit convenience accessors for valid symbols`() throws {
        let directory = try TempDir.create()
        defer { try? TempDir.remove(directory) }
        let context = try GeneratorTestContext.make(outputDirectory: directory, uiFrameworks: [.appKit])
        let symbols = [
            SFSymbol(
                name: "circle.fill",
                availability: nil,
                replacementName: nil,
                replacementAvailability: nil,
                restriction: nil,
            ),
        ]

        let file = try #require(SFSymbolFrameworkExtensionsFile.generate(
            .appKit,
            symbols: symbols,
            fileName: "SFSymbolResource+Shapes+AppKit.generated.swift",
            using: context,
        ))
        let outputURL = try #require(context.frameWorkConvenienceFile(.uiKit, for: SFSymbolCategory(key: "shapes")))

        try CodeGenerator().renderIfChanged(file, to: outputURL, using: context)
        let output = try String(decoding: Data(contentsOf: outputURL), as: UTF8.self)

        try expectRendered(output, equals: Fixtures.url("SFSymbolFrameworkAppKitExtensionsFile"))
    }

    @Test func `SwiftUI extensions do not generate even if it is a requested framework`() throws {
        let directory = try TempDir.create()
        defer { try? TempDir.remove(directory) }

        let context = try GeneratorTestContext.make(outputDirectory: directory, uiFrameworks: [.swiftUI])
        let symbols = [
            SFSymbol(
                name: "circle.fill",
                availability: nil,
                replacementName: nil,
                replacementAvailability: nil,
                restriction: nil,
            ),
        ]

        #expect(SFSymbolFrameworkExtensionsFile.generate(
            .swiftUI,
            symbols: symbols,
            fileName: "unused.swift",
            using: context,
        ) == nil)
    }
}
