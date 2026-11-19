# ADR 0012: Content parsers, payload builders and ContentGuard

Status: Accepted (2026-11-19)

## Context

R20 asks for typed parsers of scanned content, matching payload builders,
and advisory `ContentGuard` policies, with no network calls by default and
each format checked against its public specification. A scanned QR code is
untrusted input that a user is about to act on (open a link, join a
network, pay), so this layer is quail's main security surface after the
native decoder.

The M5 review of five pub.dev packages found, among others: payload
builders that append user text without escaping (an SMS body), field
checks written as `assert`s that vanish in release builds, readers that
throw on malformed input, byte payloads decoded as UTF-8 whatever the ECI
says with invalid text silently emptied, cached content attached to a new
location without checks, and an "encrypted" mode using AES-CTR with a fixed
all-zero IV and a raw UTF-8 key (verified in `qr_plus` source,
`qr_plus_data_crumb.dart`).

## Decision

### Model

- Pure Dart, in the `quail` package (no Flutter, no native code). A sealed
  `QrContent` hierarchy: text, URL, Wi-Fi, vCard, MeCard, geo, tel, SMS,
  mailto, calendar event, EPC payment, otpauth, crypto payment URI and app
  deep link; unknown content stays text, and the raw bytes are always kept.
- A `ContentRegistry` runs parsers by priority; apps register their own
  parsers and priorities. A parser returns a value or nothing; it never
  throws. Malformed input of a known shape returns a typed
  `MalformedContent` with the reason, not an exception.
- Each typed value has a builder (`toPayload()`) and the parser accepts what
  the builder writes: property tests round-trip build and parse for random
  values, including every character the format must escape.
- Sources are cited in doc comments: RFC 3986 (URL), RFC 6350 (vCard),
  RFC 5545 (calendar), RFC 5870 (geo), RFC 3966 (tel), RFC 5724 (SMS),
  RFC 6068 (mailto), EPC069-12 (EPC QR), the Google Authenticator key URI
  format (otpauth), BIP 21 and EIP-681 (crypto), and the ZXing Wi-Fi
  and MeCard conventions. Each is re-read when its parser is written; a
  field whose rule cannot be confirmed is marked unverified in the code.

### Validation and limits (always on)

- No `assert` carries a security or format check; all checks run in
  release builds.
- Limits before work: payload text at most 7,089 characters (the largest
  QR capacity), vCard at most 256 properties and 4,096 characters per
  value, calendar at most 64 properties, URL at most 4,096 characters.
  Over a limit, the parser returns `MalformedContent(tooLarge)`.
- Builders escape every special character of their format and reject
  values they cannot represent (`ArgumentError` at build time, which is
  the app's own input).
- Text decoding follows the ECI; without ECI, UTF-8 is tried first. Invalid
  UTF-8 is reported (`textValid: false`) with the raw bytes, never turned
  into empty or replaced text silently.

### ContentGuard (advisory, offline)

- Returns findings with a severity; it never blocks or opens anything.
  quail never opens a URL, joins a network, saves a contact or starts a
  payment on its own; the app decides.
- URL findings: scheme outside an allowlist (default `https`; `http`
  flagged; `javascript`, `data`, `file`, `intent`, `content` and `blob`
  flagged as dangerous), userinfo before the host (`user@host` tricks),
  IP-literal hosts, punycode and mixed-script hosts (homographs), a
  built-in offline list of URL shorteners, and a mismatch between a label
  and the target host where the format has a label.
- Payment findings: EPC IBAN checksum (ISO 13616 mod 97) and BIC shape
  (the parser already enforces the amount range); crypto address checksums
  where the scheme
  defines one. M6 verifies Bech32 and Bech32m; EIP-55 and Base58Check need
  Keccak-256 and SHA-256 and report `checksumNotVerified` until they land.
- Results carried over from earlier frames (R16 tracking) are marked
  `fresh: false` on the tracked code, and `check(content, fresh: false)`
  reports them, so an app can refuse to act on stale content attached to a
  new location.
- No network calls by default; a resolver for shorteners or safe-browsing
  is an optional interface the app supplies.

### Sensitive values

- Wi-Fi passwords, otpauth secrets and payment fields are redacted in
  `toString()` and in quail's own logs.
- quail ships no "encrypted QR" feature. If signed or expiring codes are
  added later, they use an AEAD cipher with a unique nonce or Ed25519
  signatures, a key derivation function, no key in the app binary,
  rejection of timestamps in the future and fail-closed time checks.

## Consequences

- Parsers are safe to run on any scan without try/catch in the app.
- Builders and parsers share one typed model, so a generated payload reads
  back to the same value.
- The guard can raise false positives (for example a legitimate punycode
  domain); findings are advisory and documented as such.
