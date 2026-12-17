//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

import Foundation

struct GeneratorConfiguration: Decodable {
    let generateSymbols: [SymbolConstraint]

    private enum CodingKeys: String, CodingKey {
        case generateSymbols = "generate_symbols"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        generateSymbols = try values.decodeIfPresent([SymbolConstraint].self, forKey: .generateSymbols) ?? []
    }

    init(fromTxtFile url: URL) async throws {
        var symbols: [SymbolConstraint] = []
        var lineNum = 0
        for try await line in url.lines {
            lineNum += 1
            // allow comments
            if line.hasPrefix("#") {
                continue
            }
            let name = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { continue }

            let location = SourceLocation(file: url, line: lineNum, column: nil)
            symbols.append(SymbolConstraint(name: name, location: location))
        }
        generateSymbols = symbols
    }
}

struct SymbolConstraint: Decodable {
    @SourceLocatable
    var name: String

    init(name: String, location: SourceLocation) {
        _name = SourceLocatable(wrappedValue: name, location: location)
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        _name = try container.decode(SourceLocatable<String>.self)
    }
}
