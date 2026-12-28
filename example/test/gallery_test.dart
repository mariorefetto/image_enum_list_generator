import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_enum_list_generator_example/generated/image_enum_list.dart';
import 'package:image_enum_list_generator_example/main.dart';

void main() {
  testWidgets('every generated path is a bundled asset', (tester) async {
    for (final image in AppImages.values) {
      final data = await tester.runAsync(() => rootBundle.load(image.path));
      expect(data!.lengthInBytes, isPositive, reason: image.path);
    }
  });

  testWidgets('shows every image', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    for (final image in AppImages.values) {
      expect(find.text('AppImages.${image.name}'), findsOneWidget);
    }
  });
}
