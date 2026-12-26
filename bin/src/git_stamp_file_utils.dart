// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'git_stamp_logger.dart';

sealed class GitStampFile {
  static var loggingEnabled = true;

  @protected
  String get directory;

  @protected
  String get filename => '';

  @protected
  String get content => '';

  @protected
  String get path => '$directory/$filename';

  @mustCallSuper
  void generate() {
    Directory(directory).createSync(recursive: true);
    File(path).writeAsStringSync(content);

    if (loggingEnabled) {
      GitStampLogger.generatedFile(path, fileSize(path, decimals: 1));
    }
  }
}

class GitStampMainFile extends GitStampFile {
  @override
  String get directory => 'lib/git_stamp';
}

typedef EncryptFunction = Uint8List Function(String data);

class GitStampDataFile extends GitStampFile {
  EncryptFunction? encrypt;

  GitStampDataFile([this.encrypt]);

  @override
  String get directory => 'lib/git_stamp/data';

  String get variableName => '';

  String get variableContent => '';

  @override
  String get content {
    final encryptData = encrypt;
    if (encryptData == null) {
      final literal = jsonEncode(variableContent).replaceAll(r'$', r'\$');
      return 'const $variableName = $literal;';
    }

    final encryptedData = encryptData(variableContent);
    return "import 'dart:typed_data'; "
        'var $variableName = Uint8List.fromList($encryptedData);';
  }
}

abstract class GitStampDirectory {
  static Future<void> recreateDirectories() async {
    final mainDirectory = Directory(GitStampMainFile().path);

    if (await mainDirectory.exists()) {
      mainDirectory.deleteSync(recursive: true);
    }

    final gitStampFiles = [GitStampMainFile().path, GitStampDataFile().path];

    for (var e in gitStampFiles) {
      Directory(e).createSync(recursive: true);
    }
  }
}

int directoryFilesCount(String path) {
  int size = 0;

  for (var e in Directory(path).listSync(recursive: true, followLinks: false)) {
    if (e is File) size++;
  }

  return size;
}

String directorySize(String path, {int decimals = 1}) {
  int size = 0;

  for (var e in Directory(path).listSync(recursive: true, followLinks: false)) {
    if (e is File) {
      size += e.lengthSync();
    }
  }

  return formatSize(size, decimals: decimals);
}

String formatSize(int size, {int decimals = 1}) {
  const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];

  if (size <= 0) {
    return "0 B";
  }

  final i = (log(size) / log(1024)).floor();
  final suffixIndex = i.clamp(0, suffixes.length - 1).toInt();
  final value = (size / pow(1024, suffixIndex)).toStringAsFixed(
    suffixIndex == 0 ? 0 : decimals,
  );
  final formattedValue = value.contains('.')
      ? value.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
      : value;

  return '$formattedValue ${suffixes[suffixIndex]}';
}

String fileSize(String path, {int decimals = 1}) {
  final size = File(path).lengthSync();

  return formatSize(size, decimals: decimals);
}
