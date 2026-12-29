# polygon

Use this package when you need a closed polygon as an ordered cycle of at least three vertices of any point type, with no arithmetic, equality or ordering required of the points.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/polygon", branch: "main")`
- `.product(name: "Polygon", package: "polygon")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Polygon` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Polygon

- `Polygon` (struct)
- `Polygon.Error` (enum)
- `Polygon.Ngon` (struct)
- `Polygon.Ngon.Error` (enum)
