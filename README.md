# ietf-rfc-4518

An independent implementation of IETF RFC 4518. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you compare LDAP or X.500 strings as RFC 4518 prepares them: names in certificates, directory attribute values, numbers and telephone numbers.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-4518", branch: "main")`
- `.product(name: "IETF RFC 4518", package: "ietf-rfc-4518")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 4518` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_4518

- `IETF.RFC.4518` (enum)
- `IETF.RFC.4518.Matching` (enum)
- `IETF.RFC.4518.Preparation` (struct)
- `IETF.RFC.4518.Substring` (enum)

## Left out

- Sections 1.1, 1.2, 1.3, 1.4, 1.5 and 1.6: advice that code cannot carry out. It introduces the preparation and states no step of it.
- Section 2.1: in another package: the package that holds a string type transcodes it: rule-codes/ietf-rfc-5280 for the strings of a certificate
- Section 3: advice that code cannot carry out. It holds remarks on security.
