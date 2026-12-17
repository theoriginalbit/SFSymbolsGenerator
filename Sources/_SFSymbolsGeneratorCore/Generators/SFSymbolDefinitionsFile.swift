//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

import Foundation
import SwiftStructureKit

enum SFSymbolDefinitionsFile {
    static func generate(
        _ symbols: [SFSymbol],
        for category: SFSymbolCategory,
        using context: CodeGenerator.SymbolContext<some DiagnosticOutput>,
    ) -> SwiftFile? {
        guard !symbols.isEmpty else { return nil }
        let fileName = context.categoryFile(for: category).lastPathComponent
        return SwiftFile(headerComment: CommonFile.fileHeader(fileName: fileName)) {
            ExtensionDescriptor(.identifier(CommonFile.resourceStructName), accessModifier: context.accessModifier) {
                for symbol in symbols {
                    generateProperty(for: symbol, using: context)
                }
            }
        }
    }

    static func generateProperty(for symbol: SFSymbol, using context: CodeGenerator.SymbolContext<some DiagnosticOutput>) -> PropertyDescriptor {
        if let identifier = context.swiftIdentifier(for: symbol) {
            PropertyDescriptor.let(
                identifier,
                comment: CommonFile.propertyComment(for: symbol),
                attributes: CommonFile.propertyAttributes(for: symbol, using: context),
                isStatic: true,
                type: .identifier(CommonFile.resourceStructName),
                defaultValue: ExpressionDescriptor.functionCall(.identifier(CommonFile.resourceStructName)) {
                    Argument(label: CommonFile.systemNameProperty, value: .literal(.string(symbol.name)))
                },
            )
        } else {
            context.fault("internal error: could not generate valid identifier for symbol \(symbol.name)")
        }
    }
}
