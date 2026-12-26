# quail-qr-element

A `<quail-code>` element and a JavaScript API for styled QR codes, on the
same C++ core as [quail](https://pub.dev/packages/quail), compiled to
WebAssembly. No framework, no dependencies.

```html
<script type="module" src="quail-qr-element/src/quail-element.js"></script>

<quail-code data="https://example.com" shape="circle" scale="0.9"
  eye="squircle" color="#3b0d4c" label="Our menu"></quail-code>
```

Attributes: `data`, `ecc` (`low`, `medium`, `quartile`, `high`), `shape`
(module shape: `square`, `rounded`, `circle`, `diamond`, `connected`,
`liquid`, ...), `scale`, `eye` (finder shape: `square`, `rounded`,
`circle`, `squircle`, ...), `color`, `background` (`#rrggbb` or
`#rrggbbaa`), `size` (pixels) and `label`, the accessible name (the data by
default). The element fires `quail-render` after drawing and
`quail-error` with the error when the data cannot be encoded.

```js
import { loadQuail } from 'quail-qr-element';

const quail = await loadQuail();
const svg = quail.svg('https://example.com', { shape: 'rounded', ecc: 'high' });
```

`loadQuail({ scriptUrl, wasmUrl })` finds `quail.js` and `quail.wasm` next
to the module by default.

## Building

Not on npm yet. From the repository root:

```bash
quail_element/tool/build_element.sh
```

```bash
quail_element/tool/test_element.sh
```

The first regenerates `src/layouts.js` from the core's struct
descriptions and copies the WebAssembly files; the second checks the
layouts are current and renders with headless Chrome.

The design is in [ADR 0061](../adr/0061-web-component.md).
