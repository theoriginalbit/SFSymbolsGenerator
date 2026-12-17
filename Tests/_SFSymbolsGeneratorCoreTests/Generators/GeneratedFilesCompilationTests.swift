//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

@testable import _SFSymbolsGeneratorCore
import Foundation
import SwiftStructureKitTestSupport
import Testing

@Suite(.tags(.compiler)) struct GeneratedFilesCompilationTests {
    @Test func `generated resource file compiles`() async throws {
        let directory = try TempDir.create()
        defer { try? TempDir.remove(directory) }

        let generator = CodeGenerator()
        let context = try GeneratorTestContext.make(outputDirectory: directory, uiFrameworks: Set(UIFramework.allCases))
        let resourceURL = try generateResourceFile(using: generator, in: context)

        await assertCompilation(resourceURL)
    }

    @Test func `generated symbol definitions file compiles`() async throws {
        let directory = try TempDir.create()
        defer { try? TempDir.remove(directory) }

        let context = try GeneratorTestContext.make(outputDirectory: directory, uiFrameworks: Set(UIFramework.allCases))
        let symbols = [
            SFSymbol(
                name: "circle.fill",
                availability: nil,
                replacementName: nil,
                replacementAvailability: nil,
                restriction: nil,
            ),
        ]

        let generator = CodeGenerator()
        let definitionsURL = try generateDefinitionsFile(symbols, using: generator, in: context)

        try await assertCompilation(
            generateResourceFile(using: generator, in: context), // required for definitions to compile
            definitionsURL,
        )
    }

    @Test func `generated framework extensions files compile`() async throws {
        let directory = try TempDir.create()
        defer { try? TempDir.remove(directory) }

        let context = try GeneratorTestContext.make(
            outputDirectory: directory,
            uiFrameworks: Set([UIFramework.appKit, .uiKit]),
        )
        let symbols = [
            SFSymbol(
                name: "circle.fill",
                availability: nil,
                replacementName: nil,
                replacementAvailability: nil,
                restriction: nil,
            ),
        ]

        let generator = CodeGenerator()

        var files: [URL] = try [
            // required for extensions to compile
            generateResourceFile(using: generator, in: context),
            generateDefinitionsFile(symbols, using: generator, in: context),
        ]

        // generate the extensions
        for framework in [UIFramework.appKit, .uiKit] {
            let extensionsURL = try #require(context.frameWorkConvenienceFile(framework, for: .init(key: "shapes")))
            let file = SFSymbolFrameworkExtensionsFile.generate(
                framework,
                symbols: symbols,
                fileName: extensionsURL.lastPathComponent,
                using: context,
            )
            let extensionsFile = try #require(file)
            try generator.renderIfChanged(extensionsFile, to: extensionsURL, using: context)
            files.append(extensionsURL)
        }

        let nonSupportingCases = Set(UIFramework.allCases).subtracting([UIFramework.appKit, .uiKit])
        for framework in nonSupportingCases {
            #expect(context.frameWorkConvenienceFile(framework, for: .init(key: "shapes")) == nil)
        }

        await assertCompilation(files)
    }

    // MARK: Helpers

    func generateResourceFile(
        using codeGenerator: CodeGenerator,
        in context: CodeGenerator.SymbolContext<TestDiagnosticOutput>,
    ) throws -> URL {
        let resourceFile = SFSymbolResourceFile.generate(using: context)
        let resourceURL = context.symbolResourceFile()
        try codeGenerator.renderIfChanged(resourceFile, to: resourceURL, using: context)
        return resourceURL
    }

    func generateDefinitionsFile(
        _ symbols: [SFSymbol],
        using codeGenerator: CodeGenerator,
        in context: CodeGenerator.SymbolContext<TestDiagnosticOutput>,
    ) throws -> URL {
        let definitionsFile = SFSymbolDefinitionsFile.generate(
            symbols,
            for: .init(key: "shapes"),
            using: context,
        )

        let definitionsURL = context.categoryFile(for: .init(key: "shapes"))
        try codeGenerator.renderIfChanged(definitionsFile, to: definitionsURL, using: context)
        return definitionsURL
    }
}
