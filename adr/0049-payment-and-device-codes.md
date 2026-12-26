# ADR 0049: Payment and device codes

Status: Accepted (2026-12-26)

## Context

Feature 16 of the roadmap to 1.0: the QR codes people pay with and pair
devices with follow exact formats with checksums. Getting one byte wrong
makes a code that scans but fails at the bank or the hub.

## Decision

Content types, builders and parsers, registered in
`ContentRegistry.standard()`:

- `EmvMerchantContent`: EMVCo merchant presented codes. Fields are id,
  length and value triples; `toPayload` appends the CRC-16/CCITT-FALSE
  checksum (field 63), and the parser rejects a wrong one. Accessors read
  merchant name, city, amount, currency and country, merchant account
  templates by identifier, the Pix key (`br.gov.bcb.pix`) and the
  PromptPay target (`A000000677010111`). `EmvCodes.pix` and
  `EmvCodes.promptPay` build codes; PromptPay phones become the 13 digit
  `0066...` form.
- `UpiPaymentContent`: `upi://pay` requests with payee address, name,
  amount, currency, note, reference and merchant code.
- `SwissQrBill` and `SwissAddress`: the 31 line Swiss QR-bill (version
  2.0), with IBAN (mod 97), QR reference (recursive mod 10) and creditor
  reference (ISO 11649) checks. `QuailLogo.swissCross` draws the cross the
  bill must carry, 7 mm in 46 mm; print with error correction M.
- `MatterSetupContent`: Matter pairing codes, `MT:` and base 38 over 88
  bits packed least significant bit first, and the 11 or 21 digit manual
  code with its Verhoeff check digit.

## Verification

- The CRC gives the CRC-16/CCITT-FALSE check value `29B1` for `123456789`.
- The published Swiss examples validate: IBANs `CH9300762011623852957`
  and `CH4431999123000889012`, QR reference
  `210000000003139471430009017`, creditor reference `RF18539007547034`;
  one changed digit fails each.
- Matter's published default code `MT:Y.K9042C00KA0648G00` decodes to
  vendor 0xFFF1, product 0x8000, discriminator 3840 and passcode
  20202021, gives the well-known manual code `34970112332`, and encodes
  back to the same string.
- A QR-bill with its cross, at level M, reads back in the widget tests.

## Consequences

- Scheme rules beyond the format (Pix key formats, QR-IBAN ranges for
  `QRR`, merchant category codes) are left to the issuer.
- Matter TLV extensions and multi-device payloads are skipped when read.
