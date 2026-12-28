# Example

A gallery that lists every image of the project through the generated
[`AppImages`](lib/generated/image_enum_list.dart) enum.

```sh
flutter pub get
dart run image_enum_list_generator   # updates lib/generated/image_enum_list.dart
flutter create .                     # adds the platform folders
flutter run
```

Add an image to `assets/images`, run the generator again and it shows up in the
app.
