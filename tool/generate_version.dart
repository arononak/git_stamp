// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

import 'dart:io';

import 'package:pubspec_parse/pubspec_parse.dart';

void main() {
  final pubspec = Pubspec.parse(File('pubspec.yaml').readAsStringSync());
  final version = pubspec.version;
  if (version == null) {
    throw StateError('pubspec.yaml must declare a package version.');
  }

  File('bin/src/git_stamp_version.dart').writeAsStringSync(
    "/*Auto-generated from pubspec.yaml.*/\n"
    "const gitStampVersion = 'v$version';\n",
  );
}
