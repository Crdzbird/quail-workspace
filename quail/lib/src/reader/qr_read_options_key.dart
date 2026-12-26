import 'package:quail/src/api/items_key.dart';
import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/reader/qr_read_options.dart';

/// The values that decide whether two [QrReadOptions]s are equal.
Object qrReadOptionsKey(QrReadOptions o) => (
  ItemsKey(o.formats, unordered: true),
  o.tryHarder,
  o.tryRotate,
  o.tryInvert,
  o.tryDownscale,
  o.isPure,
  o.returnErrors,
  o.binarizer,
  o.downscaleThreshold,
  o.downscaleFactor,
  o.maxSymbols,
  o.secondChance,
  switch (o.hiddenModules) {
    null => null,
    final h => ItemsKey(h),
  },
);

/// Equality of [QrReadOptions] by every field.
mixin QrReadOptionsValue on KeyedValue {
  @override
  Object get valueKey => qrReadOptionsKey(this as QrReadOptions);
}
