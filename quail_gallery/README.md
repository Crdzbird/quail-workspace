# quail_gallery

The example app of the quail packages: a tab per feature, the camera scanner
with its parts swapped out, and a Speed page that times the core on the
device it runs on.

```bash
flutter run
```

For the web, build the WebAssembly core first with `tool/build_wasm.sh` in
the workspace root. The code behind each recipe is in `lib/src/recipes`.
