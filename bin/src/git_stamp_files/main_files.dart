// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_files.dart';

class GitStampMain extends GitStampMainFile {
  final GitStampBuildModel model;
  final String decryptedTestText;
  final Uint8List? encryptedTestText;

  GitStampMain(this.model, this.decryptedTestText, this.encryptedTestText);

  @override
  String get filename => 'git_stamp.dart';

  @override
  String get content =>
      rawGitStampNode(model, decryptedTestText, encryptedTestText);
}

class EncryptDebugKey extends GitStampMainFile {
  final String? key;
  final String? iv;

  EncryptDebugKey(this.key, this.iv);

  @override
  String get filename => 'git_stamp_encrypt_debug_key.dart';

  @override
  String get content => '''
    class GitStampEncryptDebugKey {
      static String? key = ${key == null ? 'null' : "'$key'"};
      static String? iv = ${iv == null ? 'null' : "'$iv'"};
    }
  ''';
}

class ToolBuildType extends GitStampDataFile {
  final String type;

  ToolBuildType(this.type);

  @override
  String get filename => 'tool_build_type.dart';

  @override
  String get variableName => 'gitStampToolBuildType';

  @override
  String get variableContent => type;
}

class ToolVersion extends GitStampDataFile {
  @override
  String get filename => 'tool_version.dart';

  @override
  String get variableName => 'gitStampToolVersion';

  @override
  String get variableContent =>
      exec(['dart', 'run', 'git_stamp', '--version']).toString().trim();
}
