//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

import struct Foundation.URL

extension URL {
    func commonAncestor(with other: URL) -> URL {
        let lhs = standardizedFileURL.pathComponents
        let rhs = other.standardizedFileURL.pathComponents

        var result = URL(filePath: "/")
        var index = 1  // index 0 is "/"

        while index < lhs.count, index < rhs.count, lhs[index] == rhs[index] {
            result.append(path: lhs[index])
            index += 1
        }
        return result
    }
}
