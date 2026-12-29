# ietf-rfc-4291

An independent implementation of IETF RFC 4291. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to read, store, compare or classify an IPv6 address, from its text or its 16 octets.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-4291", branch: "main")`
- `.product(name: "IETF RFC 4291", package: "ietf-rfc-4291")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 4291` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_4291

- `IETF.RFC.4291` (enum)
- `IETF.RFC.4291.IPv6` (enum)
- `IETF.RFC.4291.IPv6.Address` (struct)
- `IETF.RFC.4291.IPv6.Address.Coder` (struct)
- `IETF.RFC.4291.IPv6.Address.Coder.Failure` (typealias)
- `IETF.RFC.4291.IPv6.Address.Coder.Output` (typealias)
- `IETF.RFC.4291.IPv6.Address.Error` (enum)
- `IETF.RFC.4291.IPv6.Address.Is` (struct)
- `IETF.RFC.4291.IPv6.Address.Text` (enum)
- `IETF.RFC.4291.IPv6.Address.Text.Full` (struct)
- `IETF.RFC.4291.IPv6.Address.Text.Full.Buffer` (typealias)
- `IETF.RFC.4291.IPv6.Address.Text.Full.Failure` (typealias)
- `IETF.RFC.4291.IPv6.Address.Text.Full.Output` (typealias)
- `IETF.RFC.4291.IPv6.Address.Text.IPv4Mixed` (struct)
- `IETF.RFC.4291.IPv6.Address.Text.IPv4Mixed.Buffer` (typealias)
- `IETF.RFC.4291.IPv6.Address.Text.IPv4Mixed.Failure` (typealias)
- `IETF.RFC.4291.IPv6.Address.Text.IPv4Mixed.Output` (typealias)
- `IETF.RFC.4291.IPv6.Prefix` (enum)
- `IETF.RFC.4291.IPv6.Prefix.Length` (struct)
