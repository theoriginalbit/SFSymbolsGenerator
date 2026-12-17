//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

package struct SymbolFilter: Hashable, CustomStringConvertible {
    @SourceLocatable
    package var name: String

    package var description: String {
        name
    }

    package init(name: String, location: SourceLocation?) {
        _name = SourceLocatable(wrappedValue: name, location: location)
    }

    package func hash(into hasher: inout Hasher) {
        hasher.combine(name)
    }

    package static func == (lhs: borrowing SymbolFilter, rhs: borrowing SymbolFilter) -> Bool {
        lhs.name == rhs.name
    }
}
