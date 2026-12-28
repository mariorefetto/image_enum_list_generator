# Image Enum List Generator

[![pub package](https://img.shields.io/pub/v/image_enum_list_generator.svg)](https://pub.dev/packages/image_enum_list_generator)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Turn your Flutter image folder into a type-safe Dart enum, with one command.

![From an image folder to a Dart enum](https://raw.githubusercontent.com/mariorefetto/image_enum_list_generator/main/doc/preview.png)

```dart
// Before: a typo shows up only at runtime.
Image.asset('assets/images/icons/hom.png');

// After: a typo does not compile.
Image.asset(ImageEnumList.home.path);
```

## Why

- **Catches mistakes early**: rename or delete an image, and the compiler shows you every place that used it.
- **A real enum**: autocomplete, `switch` and `ImageEnumList.values` just work.
- **Nothing in your app**: it is a dev dependency, and the generated file imports nothing.
- **No `build_runner`**: one command, or `watch` to update the enum while you work.
- **Ready for CI**: `check` fails if somebody forgot to regenerate the file.
- **Knows Flutter**: it skips the `2.0x` and `3.0x` variants and warns you about images missing from `pubspec.yaml`.

## Quick start

```sh
flutter pub add dev:image_enum_list_generator
dart run image_enum_list_generator
```

This reads `assets/images` and writes `lib/generated/image_enum_list.dart`:

```dart
enum ImageEnumList {
  /// `assets/images/icons/home.png`
  home('assets/images/icons/home.png'),

  /// `assets/images/logo.png`
  logo('assets/images/logo.png');

  const ImageEnumList(this.path);

  /// The asset path, to use for example with `Image.asset`.
  final String path;
}
```

Use it wherever you need a path:

```dart
Image.asset(ImageEnumList.logo.path);
SvgPicture.asset(ImageEnumList.map.path); // with flutter_svg

// Precache everything.
for (final image in ImageEnumList.values) {
  precacheImage(AssetImage(image.path), context);
}
```

## Commands

| Command | What it does |
|---|---|
| `dart run image_enum_list_generator` | Generates the enum once |
| `dart run image_enum_list_generator watch` | Generates it again whenever an image changes |
| `dart run image_enum_list_generator check` | Exits with code 1 if the file is not up to date |

## Configuration

Every setting is optional. Create `image_enum_list_generator.yaml` in the root of your project:

```yaml
# Where the images are.
asset_folder_path: assets/images

# Where to write image_enum_list.dart.
class_folder_path: lib/generated

# The name of the enum.
custom_class_name: ImageEnumList

# Whether to include subfolders.
recursive: true

# Which files to include.
file_extensions: [.jpg, .jpeg, .png, .webp, .gif, .svg]
```

Or put the same settings in `pubspec.yaml`, under `image_enum_list_generator:`.

## How names are chosen

| Files | Values |
|---|---|
| `home_icon.png`, `home-icon.png`, `HomeIcon.png` | `homeIcon` |
| `404.png` | `image404` |
| `class.png` (a Dart keyword) | `classImage` |
| `home/icon.png` and `user/icon.png` | `homeIcon` and `userIcon` |
| `logo.png` and `logo.svg` | `logoPng` and `logoSvg` |

## Upgrading from 0.0.1

`ImageEnumList.logo` was a `String` with only the file name. It is now an enum value: use `ImageEnumList.logo.path` to get the full asset path. See the [changelog](CHANGELOG.md) for the rest.

## Need more than images?

This package does one thing. If you also want to generate code for fonts, colors or Lottie files, have a look at [flutter_gen](https://pub.dev/packages/flutter_gen).

## Contributing

Issues and pull requests are welcome on [GitHub](https://github.com/mariorefetto/image_enum_list_generator).

## License

MIT. See [LICENSE](LICENSE).
