# ADR 0075: Phone handshake

Status: Accepted (2026-12-26)

## Context

Feature 42 of the roadmap to 1.0, second wave: two people who meet want
to swap contacts, or the public keys that later seal codes to each other
(ADR 0069), with no network. Each phone can show a code and scan the
other's. A plain exchange is open to anyone who can swap the codes on the
way, a relay screen for example, so the users need a short check they
can compare by eye.

## Decision

- `QrHandshake.start(payload)` in quail_trust makes a new X25519 key for
  one exchange. Each phone shows `code` and passes what it scans from the
  other phone to `scan`, which returns the new `QrHandshakeStep`. The
  codes are `QHS:` and Base45 of version (1), type and body:
  - offer (type 1): the SHA-256 of `quail-hs-v1` and the public key, a
    commitment;
  - answer (type 2): the public key;
  - confirm (type 3): the public key, then the payload under
    ChaCha20-Poly1305 with the version, type and key as associated data.
- The protocol is the same on both phones, and either may scan first. A
  phone shows its key only once the other key is fixed: after scanning
  the other phone's offer (and then accepts only the key that matches
  it), or after receiving the other key itself. A man in the middle must
  therefore choose each of his keys before he sees the key it is paired
  with, so he cannot search for keys that make the two screens agree.
- Once a phone has the other key, HKDF-SHA256 of the X25519 secret,
  salted with both public keys in byte order, with the info
  `quail-hs-v1`, gives a ChaCha20-Poly1305 key for each direction (each
  used once, with a zero nonce) and 4 bytes whose value modulo one
  million is the six `digits` both screens show. The phone then shows
  its confirm code; reading the other phone's confirm code sets
  `received` and the step `done`.
- Codes that are not handshake codes, and repeats, change nothing. A key
  that does not match the offer stops the handshake with
  `QrHandshakeFailure.keyMismatch`, the phone's own key coming back with
  `reflected`, and a confirm code that does not authenticate, or a key
  that changes, with `tampered`.

## Verification

- With fixed keys, a handshake finishes in four scans when one phone
  scans first, and in five when both start by scanning the other's
  offer; both phones show the same six digits and hold the other's
  payload.
- A man in the middle running one handshake with each phone completes
  both, but the two phones show different digits (each the same as the
  attacker's handshake with it), and each received the attacker's
  payload.
- A key swapped after an offer gives `keyMismatch`, a changed character
  in a confirm code gives `tampered`, a phone scanning its own codes gives
  `reflected`, and links or broken codes leave a handshake running.
- Two phones exchange a vCard and a MeCard with new random keys, every
  scan rendering the other phone's code and reading it with quail's
  reader. Measured at level M: offer and answer codes are version 3; the
  confirm code is version 8 for the 70 character vCard and 6 for the 40
  character MeCard.
- The X25519, HKDF and Base45 vectors of ADR 0069 cover the primitives.
- In the gallery, two phones side by side render and read each other's
  codes, one per button press; its widget test finishes the exchange in
  four presses and finds matching digits.

## Consequences

- The six digits are the only defence against a man in the middle: an
  attacker gets one try in a million per exchange, and only if the users
  really compare the digits. Apps must show them large and ask for a
  yes before trusting `received`.
- `received` arrives before the users compare; apps hold it until then.
- The keys live for one exchange and nothing is stored, so there is no
  identity: the digits prove the two phones talk to each other, not who
  holds them. Exchanged public keys can be kept for sealed codes later.
- Taking the 4 bytes modulo one million favours the lowest values by at
  most one part in 4294.
- Each phone scans at least twice. Large payloads make dense confirm
  codes; compressing the payload first (ADR 0068) helps.
