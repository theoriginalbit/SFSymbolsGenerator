# SF Symbols Generator

[![](https://img.shields.io/github/v/release/theoriginalbit/SFSymbolsGenerator)](https://github.com/theoriginalbit/SFSymbolsGenerator/releases)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Ftheoriginalbit%2FSFSymbolsGenerator%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/theoriginalbit/SFSymbolsGenerator)
[![](https://img.shields.io/github/actions/workflow/status/theoriginalbit/SFSymbolsGenerator/test.yml?branch=main&label=tests&logo=swift)](https://github.com/theoriginalbit/SFSymbolsGenerator/actions/workflows/test.yml)

A build tool which generates a type to safely access SF Symbols.

## Usage

The simplest command you can run is:
```bash
sfgenerate
```

It will generate files to support all UI frameworks (AppKit, SwiftUI, UIKit) in the current working directory.

> [!NOTE]
> Generation is split over many files to reduce file size and compile time. You will likely want to have them generate into their own directory.
>
> The files have the suffix `.generated.swift` to easily allow you to configure any static-analysis tools to ignore the files.

Choose the output directory, generated frameworks, and access modifiers with command options:

```bash
sfgenerate generate \
  --output-directory Sources/Generated \
  --ui-frameworks SwiftUI,UIKit \
  --public
```

Run `sfgenerate help generate` for the complete command reference.

### SwiftPM build-tool plugin

Add the `SFSymbolsGeneratorPlugin` build-tool plugin to a target to generate its symbol files during the build:

```swift
.target(
  name: "MyApp",
  plugins: [.plugin(name: "SFSymbolsGeneratorPlugin", package: "sfsymbolsgenerator")]
)
```

The plugin writes the generated files to its plugin output directory. To customise generation, see [Plugin configuration](#plugin-configuration) below.

### Using the plugin in an Xcode project

Add SFSymbolsGenerator as a package dependency in Xcode, then add `SFSymbolsGeneratorPlugin` to your app target from **Build Phases > Run Build Tool Plug-ins**. The plugin generates its files in Xcode's plugin output directory. To customise generation, see [Plugin configuration](#plugin-configuration) below.

### Plugin configuration

To configure generation, add a `.sfgenerate.json` config file to the package root (SwiftPM) or the target's input files (Xcode project):

```json
{
  "symbolExtensions": true,
  "accessModifier": "internal",
  "uiFrameworks": ["AppKit", "SwiftUI", "UIKit"],
  "rawIdentifiers": false,
  "generateSymbols": ["circle", "circle.fill"]
}
```

Each field is optional and is validated in the same way as if running the tool via the CLI.

> [!NOTE]
> If you request a symbol which has been deprecated the replacement symbol will also be implicitly included in the generated output. e.g. if you request `doc.on.doc` then `document.on.document` will also be included.

### Using the generated code

```swift
// SwiftUI

Image(systemSymbol: .folder)

// UIKit
let image = UIImage(systemSymbol: .squareAndArrowUp)

// AppKit
let image = NSImage(systemSymbol: .characterMagnify, accessibilityDescription: nil)
```

It's that easy!

### The generated code helps you!

The properties are declared with `@available` annotations, so the compiler will even check platform availability and warn of deprecations, for example:

```swift
@available(iOS, introduced: 14.0, deprecated: 17.0, renamed: "characterMagnify", message: "...")
@available(macOS, introduced: 11.0, deprecated: 14.0, renamed: "characterMagnify", message: "...")
@available(watchOS, introduced: 7.0, deprecated: 10.0, renamed: "characterMagnify", message: "...")
@available(tvOS, introduced: 14.0, deprecated: 17.0, renamed: "characterMagnify", message: "...")
@available(visionOS, deprecated, renamed: "characterMagnify", message: "...")
static let aMagnify: SFSymbolResource = SFSymbolResource(systemName: "a.magnify")
```

> [!NOTE]
> The messages are truncated here for brevity, the generated source will contain a deprecation message.
