import 'dart:io';

import 'package:image_enum_list_generator/image_enum_list_generator.dart';

/// A main entry point of a CLI tool.
///
/// This function is the entry point for executing the CLI tool. It reads the
/// configuration file `image_enum_list_generator.yaml` and initializes a
/// [FlutterImageEnumList] object accordingly. It then processes the command
/// provided via command-line arguments and executes the corresponding action.
void main(List<String> args) async {
  // Path to the configuration file
  const configPath = 'image_enum_list_generator.yaml';
  // Configuration object
  late final FlutterImageEnumList config;

  // Check if the configuration file exists
  if (FileSystemEntity.typeSync(configPath) == FileSystemEntityType.notFound) {
    // Configuration file not found, provide information to the user
    print(
      '''
There is no `image_enum_list_generator.yaml` in your project's root directory.
Continue with default configuration.
Please consult https://github.com/mariorefetto/image_enum_list_generator
for more information regarding the configuration.
        ''',
    );
    // Initialize configuration object with default values
    config = FlutterImageEnumList.withConfig();
  } else {
    // Configuration file exists, initialize configuration object from file
    config = FlutterImageEnumList.withConfigFile(configPath);
  }

  // Variable to store the exit code
  int exitCode = 0;

  if (args.isNotEmpty) {
    String command = args[0];
    if (command == 'run') {
      exitCode = await config.run();
    } else if (command == 'watch') {
      exitCode = await config.watch();
    } else {
      print('`$command` is not a valid command.');
      exitCode = 2;
    }
  } else {
    exitCode = await config.run();
  }

  exit(exitCode);
}
