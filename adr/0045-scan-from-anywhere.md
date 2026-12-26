# ADR 0045: Scan from anywhere

Status: Accepted (2026-12-26)

## Context

Feature 12 of the roadmap to 1.0: codes arrive as screenshots, files,
pasted images and images shared from other apps, not only through the
camera. Each of those sources needs its own platform code, and quail's
packages have no plugin dependencies.

## Decision

- `scanImage(bytes)` in `quail_flutter` reads the codes in any encoded image
  the engine decodes (PNG, JPEG, WebP, GIF), with the still image pipeline
  by default. Whatever gives an app image bytes (a file picker, a drop
  target, a share sheet plugin, the camera roll) feeds it.
- `QuailWeb.pageImages()` in `quail_web` is a stream of images the user
  pastes into or drops onto the page. It listens to the window's `paste`,
  `dragover` and `drop` events only while subscribed, keeps image files and
  skips the rest. It is empty on other platforms.
- The gallery shows both; its Chrome test dispatches real paste and drop
  events with files and checks what arrives.

## Consequences

- Native drag and drop, clipboard images and the share sheet stay with the
  app's own plugins; quail adds no platform code for them.
- `quail_web` depends on `package:web`, which `quail` already uses.
- `quail_web`'s tests run in Chrome in the pipeline's web stage.
