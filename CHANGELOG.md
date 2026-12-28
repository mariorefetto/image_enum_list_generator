## 0.1.0

The generator now produces a real enum with paths that work in `Image.asset`.

**Breaking changes**

* The generated class is now an `enum`. Replace `ImageEnumList.logo`, which was only the file name, with `ImageEnumList.logo.path`, which is the full asset path.
* Images with the same name in different folders, or with different extensions, now get distinct names instead of duplicate ones.
* The minimum SDK is Dart `^3.14.0`.

**Added**

* `check` command, to verify in CI that the generated file is up to date.
* Warning for the images that are not declared in `pubspec.yaml`.
* The configuration can also be placed in `pubspec.yaml`.
* `.jpeg`, `.webp` and `.gif` are included by default, and the case of the extension no longer matters.
* Shorter command: `dart run image_enum_list_generator`. The old `:main` form still works.

**Fixed**

* Resolution variants (`2.0x`, `3.0x`) no longer generate duplicate values.
* File names that start with a digit, are Dart keywords or contain special characters no longer generate invalid code.
* A missing folder or an invalid configuration now shows a clear message instead of a stack trace.
* `watch` groups close changes together, and the file is written only when its content changes.
* The example now works.

**Dependencies**

* Removed `flutter` and `path_provider`: the package is now pure Dart.
* Updated all the other dependencies to their latest versions.

## 0.0.1

* First release.
