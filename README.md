# ietf-rfc-3986

Use this package when you need to check, take apart, normalize or resolve URIs, or percent-encode bytes for one.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main")`
- `.product(name: "IETF RFC 3986", package: "ietf-rfc-3986")`
- `.product(name: "IETF RFC 3986 Foundation Integration", package: "ietf-rfc-3986")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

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
- `IETF.RFC.3986.URI.Canonicalization.Error.Path` (enum)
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
- `IETF.RFC.3986.URI.Host.IPvFuture` (struct)
- `IETF.RFC.3986.URI.Host.Text` (struct)
- `IETF.RFC.3986.URI.Host.Text.Buffer` (typealias)
- `IETF.RFC.3986.URI.Host.Text.Failure` (typealias)
- `IETF.RFC.3986.URI.Host.Text.Output` (typealias)
- `IETF.RFC.3986.URI.Host.Written` (struct)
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

## Left out

What RFC 3986 says that this package does not do, with the reason.

Belongs to another package:

- The syntax and length of DNS names (3.2.2): `rule-codes/ietf-rfc-1123`.
- Internationalized domain names (3.2.2): `rule-codes/ietf-rfc-5890`.
- Letter case in a `mailto` address (6.2.3): `rule-codes/ietf-rfc-6068`.
- The default host of a scheme, such as `file` (3.2.2, 6.2.3): the package of that scheme. RFC 8089 has none yet.
- Where a base URI comes from (5.1.1 to 5.1.4): the package of the document format or protocol, or the application.

Obsolete:

- The non-strict reading of `http:g` (5.2.2, 5.4.2): kept by the RFC for old software only, and it says to avoid it.
- The rule names of RFC 2396 (D.2).
- Zone identifiers in URIs (RFC 6874): obsolete since RFC 9844.

Advice that code here cannot carry out:

- What a resource is, transcription, URL and URN (1.1, 1.2).
- Registration of schemes and what their specifications must say (3.1, 4.3).
- Guessing the scheme of `www.example.com` (4.5): the RFC says there is no standard way.
- Learning equivalence from redirects (6.2.4).
- Which ports, `%00` and file names an application refuses (7.1 to 7.3).
- Storing no secrets in URIs, and showing userinfo in another colour (3.2.1, 7.5, 7.6). `displayText` leaves out the password.
- Whether a hyphen before a line break belongs to a URI in running text (Appendix C): the RFC says it may or may not; `references(in:)` keeps it.
- Rules for authors of specifications (RFC 8820).
