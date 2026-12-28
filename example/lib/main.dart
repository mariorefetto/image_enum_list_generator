import 'package:image_enum_list_generator_example/generated/image_enum_list.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const GalleryApp());

/// Shows every image of the project, without writing a single asset path.
class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Enum List Generator',
      home: Scaffold(
        appBar: AppBar(title: const Text('AppImages.values')),
        body: ListView(
          children: [
            for (final image in AppImages.values)
              ListTile(
                leading: Image.asset(image.path, width: 48, height: 48),
                title: Text('AppImages.${image.name}'),
                subtitle: Text(image.path),
              ),
          ],
        ),
      ),
    );
  }
}
