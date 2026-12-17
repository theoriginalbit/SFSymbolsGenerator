//
// Copyright © 2026 SFSymbolsGenerator. All rights reserved.
//

import Foundation

func readPlistFile<T: Decodable>(in resources: URL, _ filename: String, to _: T.Type) throws -> T {
    let decoder = PropertyListDecoder()
    let data = try Data(contentsOf: resources.appending(component: filename, directoryHint: .notDirectory))
    var format: PropertyListSerialization.PropertyListFormat = .openStep
    return try decoder.decode(T.self, from: data, format: &format)
}
