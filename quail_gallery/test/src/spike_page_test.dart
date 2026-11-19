import 'package:flutter_test/flutter_test.dart';
import 'package:quail_gallery/src/app/gallery_app.dart';

void main() {
  testWidgets('decodes the fixture through the native library', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    await tester.pump();
    expect(find.textContaining('decoded: quail m0 spike'), findsOneWidget);
  });
}
