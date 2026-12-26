# Publishing to pub.dev

Five packages are published: `quail`, `quail_flutter`, `quail_web`,
`quail_camera` and `quail_trust`. They share one version number.
`quail_gallery`, `quail_extension` and `quail_cli` stay here (`publish_to:
none`).

## Before the first version

- Make the GitHub repository public. The READMEs load their images from it,
  and pub.dev checks that the repository link works.
- Sign in with `dart pub login`.
- A published version cannot be deleted, only retracted within seven days,
  and a package name stays taken.

## Each version

1. Set the version and the constraints between the packages in every
   `pubspec.yaml`, and write the changelogs.
2. Run `tool/verify.sh all` and merge.
3. Run `tool/publish.sh`. It builds the WebAssembly files, checks the five
   packages the way pub.dev does and publishes nothing.
4. Publish one at a time, in this order, because each needs the ones before
   it to be on pub.dev. Each asks before it uploads:

```bash
tool/publish.sh quail
```

```bash
tool/publish.sh quail_flutter
```

```bash
tool/publish.sh quail_web
```

```bash
tool/publish.sh quail_camera
```

```bash
tool/publish.sh quail_trust
```

`quail_web/assets/quail.js` and `quail.wasm` are ignored by git, and
`quail_web/.pubignore` puts them back in the package.
