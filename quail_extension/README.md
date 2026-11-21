# quail_extension

A browser extension for Chrome and Firefox (ADR 0027): its toolbar button
opens a popup with a random, scannable QR code for the page you are on.
Re-roll it, switch the scannable mode off, pin the module shape, outline
or colours, and save it as SVG or PNG or copy it as PNG.

Everything runs in the popup: a Flutter web app built without dynamic code,
with the quail core as WebAssembly. It asks for one permission,
`activeTab`, which lets it read the current tab's address only while the
popup is open, and it loads nothing from the network.

## Build

```sh
tool/build_extension.sh
```

The result is `build/web` (about 11 MB), which is the unpacked extension.
It runs `flutter build web --release --csp --no-web-resources-cdn` and
removes renderer builds, debug symbols and the service worker an extension
page never loads. The core comes from `quail_web/assets`, built by
`tool/build_wasm.sh` at the repository root.

## Load it

- Chrome, Edge or Brave: open `chrome://extensions`, turn on Developer
  mode, choose Load unpacked and pick `build/web`.
- Firefox: open `about:debugging#/runtime/this-firefox`, choose Load
  Temporary Add-on and pick `build/web/manifest.json`. Firefox reads
  `browser_specific_settings.gecko` in the same manifest.

## Try it without installing

`python3 tool/preview.py` serves `build/web` on port 8766 with the same
Content Security Policy the extension's pages get. Open
`http://localhost:8766/index.html?url=https://example.com/` to see the
popup for that address.

## Publishing

Publishing to the Chrome Web Store or Firefox Add-ons is a separate step
for the owner; nothing here uploads anything.

The bundled Roboto font is under the Apache License 2.0
(`fonts/Roboto_LICENSE.txt`).
