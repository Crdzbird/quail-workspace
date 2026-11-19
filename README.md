# quail workspace

quail is a Dart and Flutter package family that generates and reads QR codes
on one deterministic C++20 core. C++ computes, Flutter paints.

Status: milestone M0 (spikes and decisions). Nothing is published and no
public API is stable yet.

## Packages

| Folder | What it is | State |
|---|---|---|
| `quail` | Headless Dart API, FFI bindings, build hook, C++ core | M0 spike: ABI version and a grayscale decode through vendored zxing-cpp |
| `quail_web` | WASM backend through `dart:js_interop` | M0 spike: loads `quail.wasm` and decodes in the browser |
| `quail_flutter` | Widgets, painters, animation, scanner UI | skeleton |
| `quail_camera` | `FrameSource` on the official `camera` plugin | skeleton |
| `quail_cli` | Batch render and export | skeleton |
| `quail_gallery` | Example and spike app | shows the M0 spike on each platform |

Packages are flat sibling folders linked with `path:` dependencies.

## What M0 has verified

- The build hook compiles the core and the QR-only zxing-cpp reader from
  source with `native_toolchain_c`, with no CMake at app build time.
- Release builds succeed for Android (arm64-v8a, armeabi-v7a, x86_64, all
  16 KB aligned), iOS device and simulator, and macOS. Every library exports
  only `qr_*` symbols.
- The spike decodes a code made by an independent encoder on the macOS host
  (`dart test`), in the iOS simulator and in a browser through WASM.
- Not yet verified: Windows and Linux builds (CI only), Android at runtime
  (no emulator on the development machine), any physical device.

## Building the web assets

`quail_web/assets/quail.js` and `quail.wasm` are build outputs and are not
committed. Build them with Emscripten 6.0.13:

```bash
tool/build_wasm.sh
```

## Decisions

See [adr/](adr/README.md). Requirements: `qr-package-session-prompt.md` and
`qr-landscape-research.md`.

## License

Apache-2.0. Third-party components and pinned versions are listed in
[THIRD_PARTY.md](THIRD_PARTY.md).
