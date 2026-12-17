//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

import _SFSymbolsGeneratorCore
import ArgumentParser
import Foundation

@main
struct SFSymbolsGenerator: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "sfgenerate",
        abstract: "Generate type-safe access to SF Symbols.",
        version: toolVersion,
        subcommands: [GenerateCommand.self],
        defaultSubcommand: GenerateCommand.self,
    )
}
