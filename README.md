# ietf-rfc-3986

An independent implementation of IETF RFC 3986. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to check, take apart, normalize or resolve URIs, or percent-encode bytes for one.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main")`
- `.product(name: "IETF RFC 3986", package: "ietf-rfc-3986")`
- `.product(name: "IETF RFC 3986 Foundation Integration", package: "ietf-rfc-3986")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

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

- Sections 1, 1.1, 1.1.3, 1.2.1, 1.2.2 and 1.2.3: advice that code cannot carry out. They say what a URI is, what it is for and how its syntax was designed, and ask nothing of a program; the syntax itself is section 3.
- Section 1.3: in another package: rule-codes/ietf-rfc-5234, from which the section takes the notation and its core rules
- Section 4: advice that code cannot carry out. It introduces the forms of reference that sections 4.1 to 4.5 define.
- Section 4.5: advice that code cannot carry out. It says that there is no standard way to guess the scheme of a text such as www.example.com, and that the practice is to be avoided.
- Section 5.1.1: in another package: the package of each document format, such as rule-codes/whatwg-html; the section leaves the syntax to the format
- Sections 5.1.2, 5.1.3 and 5.1.4: advice that code cannot carry out. They say which URI the application has as its base: that of the message around the document, the one it was fetched with, or one of its own. The application hands that URI to resolve.
- Sections 6 and 6.2: advice that code cannot carry out. They introduce the ways to compare that sections 6.2.1 to 6.2.4 describe, and leave the choice to the application.
- Section 6.2.4: advice that code cannot carry out. Only a program that fetches a URI and sees where it is redirected can learn this.
- Sections 7, 7.1, 7.2, 7.3 and 7.5: advice that code cannot carry out. They ask applications which ports, bytes and file names to refuse and which secrets to keep out of a URI. What a URI package can do for them stands under sections 2.4 and 3.2.1.
- Section 8: advice that code cannot carry out. It says that schemes are registered with IANA and asks for no action.
- Appendix D.1: advice that code cannot carry out. It lists what the RFC added to the ones before it; the additions stand in the sections themselves.
- Appendix D.2: obsolete. It translates the rule names of RFC 2396, which this RFC replaces, and tells what changed; the rules in force stand in the sections themselves.
