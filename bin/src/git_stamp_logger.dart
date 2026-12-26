// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

import 'dart:io';

// ignore_for_file: avoid_print

class GitStampLogger {
  static final bool _useColor = stdout.hasTerminal &&
      !Platform.environment.containsKey('NO_COLOR') &&
      Platform.environment['TERM'] != 'dumb';

  static void header({
    required String version,
    required String buildType,
    required bool encryptEnabled,
    required bool addingPackagesEnabled,
  }) {
    stdout.writeln();
    stdout.writeln(_style('  Git Stamp  $version', 36, bold: true));
    stdout.writeln();
    _detail('Build type', buildType.toUpperCase());
    _detail('Encryption', encryptEnabled ? 'enabled' : 'off');
    _detail(
      'Package setup',
      encryptEnabled && addingPackagesEnabled ? 'auto-add' : 'unchanged',
    );
    stdout.writeln(_style('  ${'─' * 38}', 90));
    stdout.writeln();
  }

  static void optionList(Iterable<String> options) {
    stdout.writeln('Custom build parameters:');
    for (final option in options) {
      stdout.writeln('  ${_style('›', 36)} $option');
    }
  }

  static void generatedFile(String path, String size) {
    stdout.writeln(
      '  ${_style('✓', 32, bold: true)}  $path  ${_style(size, 90)}',
    );
  }

  static void success(String message) {
    stdout.writeln('${_style('✓', 32, bold: true)}  $message');
  }

  static void summary({
    required String generationTime,
    required int filesCount,
    required String filesSize,
  }) {
    stdout.writeln();
    success('Generation complete');
    stdout.writeln(
      '  $filesCount files  ·  $filesSize  ·  ${generationTime}s',
    );
  }

  static void credentials(String key, String iv) {
    stdout.writeln();
    stdout.writeln(_style('  Encryption credentials — save securely', 33));
    stdout.writeln('  KEY  $key');
    stdout.writeln('  IV   $iv');
    stdout.writeln();
  }

  static void info(String message) {
    stdout.writeln(_style(message, 90));
  }

  static void error(String message) {
    stderr.writeln('${_style('✗', 31, bold: true)}  $message');
  }

  static void note(String message) {
    stderr.writeln(_style('  $message', 90));
  }

  static void printDefault(String message) {
    stdout.writeln(message);
  }

  static void _detail(String label, String value) {
    stdout.writeln('  ${_style(label.padRight(14), 90)} $value');
  }

  static String _style(String text, int color, {bool bold = false}) {
    if (!_useColor) return text;

    final style = bold ? '1;$color' : '$color';
    return '\x1B[${style}m$text\x1B[0m';
  }
}
