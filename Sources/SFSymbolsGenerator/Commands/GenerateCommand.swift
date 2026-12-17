//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

import _SFSymbolsGeneratorCore
import ArgumentParser
import Foundation

struct GenerateCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "generate",
        abstract: "Generate a type-safe Swift file from Xcode build settings.",
    )

    @Option(
        name: .long,
        help: ArgumentHelp(
            "Path for the generated Swift file.",
            discussion: "If not provided it will be generated in the current working directory.",
            valueName: "path",
        ),
        completion: .directory,
    )
    private var outputDirectory: URL? = nil

    @Option(
        name: .customLong("only-generate-symbols"),
        parsing: .upToNextOption,
        help: ArgumentHelp(
            "Only generate the SF Symbols listed.",
            discussion: "If you wish to supply the list as a file, use --only-generate-symbols-file.",
            valueName: "symbol-name",
        ),
    )
    private var onlyGenerateSymbols: [String] = []

    @Option(
        name: .customLong("only-generate-symbols-file"),
        help: ArgumentHelp(
            "Only generate the SF Symbols listed in the file.",
            discussion: """
            The file is expected to be a text file with each symbol on a new line. For example:

              rectangle.grid.2x2
              tag
            """,
            valueName: "txt-file",
        ),
        completion: .file(extensions: ["txt"]),
    )
    private var onlyGenerateSymbolsFile: URL? = nil

    @Flag(
        inversion: .prefixedEnableDisable,
        help: ArgumentHelp(
            "Generate SF Symbol extensions on Apple framework image types.",
            visibility: .private,
        ),
    )
    private var symbolExtensions: Bool = true

    @Option(
        help: "Generate SF Symbol support for the specified UI frameworks, comma-separated.",
    )
    private var uiFrameworks: Set<UIFramework> = Set(UIFramework.allCases)

    @Flag(
        exclusivity: .exclusive,
        help: "The access modifier applied to the generated code",
    )
    private var accessModifier: AccessModifier = .internal

    @Option(
        name: .customLong("mode"),
        help: ArgumentHelp(
            "Adjusts the diagnostic message output",
        ),
    )
    private var runMode: RunMode = .cli

    @Flag(
        inversion: .prefixedEnableDisable,
        exclusivity: .chooseLast,
        help: "Whether identifiers should be emitted using the raw identifier syntax introduced in Swift 6.2",
    )
    private var rawIdentifiers: Bool = false

    @Flag(
        name: .customLong("build-tool"),
        inversion: .prefixedNo,
        exclusivity: .chooseLast,
        help: .private,
    )
    private var isRunningAsBuildTool: Bool = false

    @Flag(name: .shortAndLong, help: "Enable verbose output.")
    private var verbose: Bool = false

    func validate() throws {
        if !onlyGenerateSymbols.isEmpty, onlyGenerateSymbolsFile != nil {
            throw ValidationError("--only-generate-symbols and --only-generate-symbols-file are mutually exclusive")
        }
        if let onlyGenerateSymbolsFile {
            let fileManager = FileManager.default
            var isDirectory: ObjCBool = false
            let path = onlyGenerateSymbolsFile.path()
            guard fileManager.fileExists(atPath: path, isDirectory: &isDirectory), !isDirectory.boolValue else {
                throw ValidationError("No file found at '\(path)'.")
            }
            guard fileManager.isReadableFile(atPath: path) else {
                throw ValidationError("Cannot read file '\(path)'.")
            }
        }
    }

    func run() throws {
        do {
            let diagnostics = DiagnosticCollector(mode: resolveDiagnosticMode(), verbose: verbose)
            let outputDirectory = try resolvedOutputDirectory(diagnostics: diagnostics)
            let onlyGenerateSymbols = try resolveOnlyGenerateSymbols()

            let context = CodeGenerator.Context(
                outputDirectory: outputDirectory,
                onlyGenerateSymbols: onlyGenerateSymbols,
                diagnostics: diagnostics,
                accessModifier: accessModifier,
                symbolExtensions: symbolExtensions,
                uiFrameworks: uiFrameworks,
                rawIdentifiers: rawIdentifiers,
                isRunningAsBuildTool: isRunningAsBuildTool,
            )

            let generator = CodeGenerator()
            try generator.run(using: context)
        } catch let error as GeneratorError where error.alreadyLogged {
            // there was an error but it reports there will already be diagnostics
            // so just throw failure so there isn't a double printout of the error
            throw ExitCode.failure
        }
    }

    private func resolvedOutputDirectory(diagnostics: DiagnosticCollector<some DiagnosticOutput>) throws(GeneratorError) -> URL {
        if let outputDirectory {
            return outputDirectory
        }
        if isRunningAsBuildTool {
            diagnostics.fault("internal error: running as build tool but output file path is missing.")
        }
        return URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    }

    private func resolveOnlyGenerateSymbols() throws -> Set<SymbolFilter> {
        guard onlyGenerateSymbols.isEmpty else {
            return Set(onlyGenerateSymbols.map { SymbolFilter(name: $0, location: nil) })
        }
        guard let onlyGenerateSymbolsFile else {
            return []
        }

        let text = try String(contentsOf: onlyGenerateSymbolsFile, encoding: .utf8)
        var requested: Set<SymbolFilter> = []
        var line = 1
        text.enumerateLines { content, _ in
            requested.insert(SymbolFilter(
                name: content,
                location: SourceLocation(
                    file: onlyGenerateSymbolsFile,
                    line: line,
                    column: 1,
                ),
            ))
            line += 1
        }
        return requested
    }

    private func resolveDiagnosticMode() -> _SFSymbolsGeneratorCore.DiagnosticMode {
        let workingDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let outputDir = if let outputDirectory {
            workingDir.commonAncestor(with: outputDirectory)
        } else { workingDir }

        return switch runMode {
        case .cli: .cli(basePath: outputDir)
        case .xcode: .xcode
        }
    }
}
