import 'dart:ui_web' as ui_web;

/// The URL Flutter serves the asset [key] from, relative to the page.
Uri? assetUrl(String key) => Uri.parse(ui_web.assetManager.getAssetUrl(key));
