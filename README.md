# ietf-rfc-7468

An independent implementation of IETF RFC 7468. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to read or write PEM text, the textual encoding of PKIX structures that RFC 7468 defines: labelled base64 blocks such as CERTIFICATE.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7468", branch: "main")`
- `.product(name: "IETF RFC 7468", package: "ietf-rfc-7468")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 7468` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_7468

- `IETF.RFC.7468` (enum)
- `IETF.RFC.7468.Error` (enum)
- `IETF.RFC.7468.Error.Rule` (enum)
- `IETF.RFC.7468.Label` (struct)
- `IETF.RFC.7468.Message` (struct)
- `IETF.RFC.7468.Strictness` (enum)
