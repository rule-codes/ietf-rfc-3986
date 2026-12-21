# ietf-rfc-3986

Use this package when you need to check, take apart, normalize or resolve URIs, or percent-encode bytes for one.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main")`
- `.product(name: "IETF RFC 3986", package: "ietf-rfc-3986")`
- `.product(name: "IETF RFC 3986 Foundation Integration", package: "ietf-rfc-3986")`

## Products

- `IETF RFC 3986` (library)
- `IETF RFC 3986 Foundation Integration` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_3986

- `IETF.RFC.3986` (enum)
- `IETF.RFC.3986.ByteSet` (struct)
- `IETF.RFC.3986.CharacterSet` (struct)
- `IETF.RFC.3986.Error` (enum)
- `IETF.RFC.3986.Grammar` (enum)
- `IETF.RFC.3986.PercentEncoded` (enum)
- `IETF.RFC.3986.PercentEncoded.Coder` (struct)
- `IETF.RFC.3986.PercentEncoded.Coder.Failure` (typealias)
- `IETF.RFC.3986.PercentEncoded.Coder.Output` (typealias)
- `IETF.RFC.3986.PercentEncoded.Error` (enum)
- `IETF.RFC.3986.URI` (struct)
- `IETF.RFC.3986.URI.Absolute` (struct)
- `IETF.RFC.3986.URI.Authority` (struct)
- `IETF.RFC.3986.URI.Authority.Coder` (struct)
- `IETF.RFC.3986.URI.Authority.Coder.Failure` (typealias)
- `IETF.RFC.3986.URI.Authority.Coder.Output` (typealias)
- `IETF.RFC.3986.URI.Authority.Error` (enum)
- `IETF.RFC.3986.URI.Canonicalization` (enum)
- `IETF.RFC.3986.URI.Canonicalization.Error` (enum)
- `IETF.RFC.3986.URI.Canonicalization.Error.Host` (enum)
- `IETF.RFC.3986.URI.Canonicalization.Error.Port` (enum)
- `IETF.RFC.3986.URI.Coder` (struct)
- `IETF.RFC.3986.URI.Coder.Failure` (typealias)
- `IETF.RFC.3986.URI.Coder.Output` (typealias)
- `IETF.RFC.3986.URI.Fragment` (struct)
- `IETF.RFC.3986.URI.Fragment.Coder` (struct)
- `IETF.RFC.3986.URI.Fragment.Coder.Failure` (typealias)
- `IETF.RFC.3986.URI.Fragment.Coder.Output` (typealias)
- `IETF.RFC.3986.URI.Fragment.Error` (enum)
- `IETF.RFC.3986.URI.Fragment.RawValue` (typealias)
- `IETF.RFC.3986.URI.Host` (enum)
- `IETF.RFC.3986.URI.Host.Coder` (struct)
- `IETF.RFC.3986.URI.Host.Coder.Failure` (typealias)
- `IETF.RFC.3986.URI.Host.Coder.Output` (typealias)
- `IETF.RFC.3986.URI.Host.Error` (enum)
- `IETF.RFC.3986.URI.Host.Text` (struct)
- `IETF.RFC.3986.URI.Host.Text.Buffer` (typealias)
- `IETF.RFC.3986.URI.Host.Text.Failure` (typealias)
- `IETF.RFC.3986.URI.Host.Text.Output` (typealias)
- `IETF.RFC.3986.URI.Path` (struct)
- `IETF.RFC.3986.URI.Path.Coder` (struct)
- `IETF.RFC.3986.URI.Path.Coder.Failure` (typealias)
- `IETF.RFC.3986.URI.Path.Coder.Output` (typealias)
- `IETF.RFC.3986.URI.Path.Element` (typealias)
- `IETF.RFC.3986.URI.Path.Error` (enum)
- `IETF.RFC.3986.URI.Path.Index` (typealias)
- `IETF.RFC.3986.URI.Path.Root` (enum)
- `IETF.RFC.3986.URI.Port` (struct)
- `IETF.RFC.3986.URI.Port.Coder` (struct)
- `IETF.RFC.3986.URI.Port.Coder.Failure` (typealias)
- `IETF.RFC.3986.URI.Port.Coder.Output` (typealias)
- `IETF.RFC.3986.URI.Port.Error` (enum)
- `IETF.RFC.3986.URI.Port.RawValue` (typealias)
- `IETF.RFC.3986.URI.Query` (struct)
- `IETF.RFC.3986.URI.Query.Coder` (struct)
- `IETF.RFC.3986.URI.Query.Coder.Failure` (typealias)
- `IETF.RFC.3986.URI.Query.Coder.Output` (typealias)
- `IETF.RFC.3986.URI.Query.Element` (typealias)
- `IETF.RFC.3986.URI.Query.Error` (enum)
- `IETF.RFC.3986.URI.Query.Index` (typealias)
- `IETF.RFC.3986.URI.Query.RawValue` (typealias)
- `IETF.RFC.3986.URI.Representable` (typealias)
- `IETF.RFC.3986.URI.Scheme` (struct)
- `IETF.RFC.3986.URI.Scheme.Coder` (struct)
- `IETF.RFC.3986.URI.Scheme.Coder.Failure` (typealias)
- `IETF.RFC.3986.URI.Scheme.Coder.Output` (typealias)
- `IETF.RFC.3986.URI.Scheme.Error` (enum)
- `IETF.RFC.3986.URI.Scheme.RawValue` (typealias)
- `IETF.RFC.3986.URI.Userinfo` (struct)
- `IETF.RFC.3986.URI.Userinfo.Coder` (struct)
- `IETF.RFC.3986.URI.Userinfo.Coder.Failure` (typealias)
- `IETF.RFC.3986.URI.Userinfo.Coder.Output` (typealias)
- `IETF.RFC.3986.URI.Userinfo.Error` (enum)
- `IETF.RFC.3986.URI.Userinfo.RawValue` (typealias)
- `IETF.RFC.3986.URIRepresentable` (protocol)
- `Set.URI` (enum)
