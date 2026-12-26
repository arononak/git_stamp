// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_files.dart';

class Packages extends GitStampDataFile {
  Packages(super.encrypt);

  @override
  String get filename => 'packages.dart';

  @override
  String get variableName => 'gitStampPackages';

  @override
  String get variableContent => exec([
        'flutter',
        '--no-version-check',
        'pub',
        'pub',
        'outdated',
        '--json',
        '--up-to-date',
      ]);
}

class Deps extends GitStampDataFile {
  Deps(super.encrypt);

  @override
  String get filename => 'deps.dart';

  @override
  String get variableName => 'gitStampDeps';

  @override
  String get variableContent =>
      exec(['flutter', 'pub', 'deps', '--style=list']);
}
