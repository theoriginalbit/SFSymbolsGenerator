//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

import Foundation

struct GeneratorConfiguration: Decodable {
    let symbolExtensions: Bool?
    let accessModifier: String?
    let uiFrameworks: [String]
    let rawIdentifiers: Bool?
    let generateSymbols: [String]

    private enum CodingKeys: String, CodingKey {
        case symbolExtensions
        case accessModifier
        case uiFrameworks
        case rawIdentifiers
        case generateSymbols
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        symbolExtensions = try container.decodeIfPresent(Bool.self, forKey: .symbolExtensions)
        rawIdentifiers = try container.decodeIfPresent(Bool.self, forKey: .rawIdentifiers)

        if let modifier = try container.decodeIfPresent(String.self, forKey: .accessModifier) {
            guard ["public", "package", "internal"].contains(modifier.lowercased()) else {
                throw PluginError("Invalid accessModifier '\(modifier)'; expected public, package, or internal.")
            }
            accessModifier = modifier.lowercased()
        } else {
            accessModifier = nil
        }

        let uiFrameworks = try container.decodeIfPresent([String].self, forKey: .uiFrameworks) ?? []
        for framework in uiFrameworks {
            guard ["appkit", "swiftui", "uikit"].contains(framework.lowercased()) else {
                throw PluginError("Invalid uiFrameworks entry '\(framework)'; expected AppKit, SwiftUI, or UIKit.")
            }
        }
        self.uiFrameworks = uiFrameworks
        generateSymbols = try container.decodeIfPresent([String].self, forKey: .generateSymbols) ?? []
    }
}
