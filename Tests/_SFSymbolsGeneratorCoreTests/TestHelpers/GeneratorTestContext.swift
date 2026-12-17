//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

@testable import _SFSymbolsGeneratorCore
import Foundation

enum GeneratorTestContext {
    static func make<Output: DiagnosticOutput>(
        outputDirectory: URL,
        onlyGenerateSymbols: Set<SymbolFilter> = [],
        uiFrameworks: Set<UIFramework> = [],
        rawIdentifiers: Bool = false,
        diagnosticOutput: Output = TestDiagnosticOutput(),
    ) throws -> CodeGenerator.SymbolContext<Output> {
        try writePlist(
            [
                "symbols": ["circle.fill": "unmapped-year"],
                "year_to_release": [String: [String: String]](),
            ] as [String: Any],
            named: "name_availability.plist",
            to: outputDirectory,
        )
        try writePlist([String: String](), named: "symbol_restrictions.strings", to: outputDirectory)
        try writePlist([String: String](), named: "name_aliases.strings", to: outputDirectory)
        try writePlist([["key": "shapes"]], named: "categories.plist", to: outputDirectory)
        try writePlist(["circle.fill": ["shapes"]], named: "symbol_categories.plist", to: outputDirectory)

        let metadata = try SFSymbolMetadata(resourceFolder: outputDirectory)
        return CodeGenerator.SymbolContext<Output>(
            context: CodeGenerator.Context<Output>(
                outputDirectory: outputDirectory,
                onlyGenerateSymbols: onlyGenerateSymbols,
                diagnostics: DiagnosticCollector<Output>(
                    mode: .xcode,
                    verbose: true,
                    output: diagnosticOutput,
                ),
                accessModifier: .public,
                symbolExtensions: true,
                uiFrameworks: uiFrameworks,
                rawIdentifiers: rawIdentifiers,
                isRunningAsBuildTool: false,
            ),
            metadata: metadata,
        )
    }

    private static func writePlist(_ value: Any, named name: String, to directory: URL) throws {
        let data = try PropertyListSerialization.data(fromPropertyList: value, format: .xml, options: 0)
        try data.write(to: directory.appending(component: name))
    }
}
