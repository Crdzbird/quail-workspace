# ADR 0046: Content actions

Status: Accepted (2026-12-26)

## Context

Feature 13 of the roadmap to 1.0: after a scan, every app writes the same
switch over content types to decide what to offer, and most open links
without showing where they go. QR phishing relies on exactly that.

## Decision

- `actionsFor(content)` returns the actions to offer, most useful first:
  open (links and deep links), call, message, email, join Wi-Fi (with the
  payload and a copy of the password), save a contact as a vCard file,
  add an event as an iCalendar file, show a map, and copy.
- quail launches nothing. A `QrAction` carries a URI to open, text to copy,
  or a file name, MIME type and contents to save or share, and the app
  carries it out with the plugins it already uses.
- Calendar files are full RFC 5545 files: `VCALENDAR` with `VERSION` and
  `PRODID`, and the `UID` and `DTSTAMP` that calendar apps require. The UID
  is a hash of the event, so the same code always gives the same UID.
- `QrLinkCheck.of(uri)` is a safety preview for links: the host to show in
  large type, and risks found among script schemes, plain http, a user name
  before the host, raw IP addresses, look-alike hosts (punycode,
  non-ASCII, or percent-encoded, which is how Dart stores non-ASCII hosts)
  and unusual ports.

## Consequences

- A clean check is not proof that a link is safe; the docs say so. Lists of
  known bad hosts are left to services built for them.
- Action labels are left to the app, which knows its language.
