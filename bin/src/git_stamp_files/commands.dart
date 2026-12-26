// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_files.dart';

String _removeTokens(String input) {
  return input.split('\n').map((line) {
    final lower = line.toLowerCase();
    final secretNames = <String>[
      'authorization:',
      'password:',
      'password=',
      'passwd:',
      'passwd=',
      'oauth-token:',
      'oauth-token=',
      'token:',
      'token=',
    ];

    for (final secretName in secretNames) {
      final secretIndex = lower.indexOf(secretName);
      if (secretIndex != -1) {
        final startIndex = secretIndex + secretName.length;
        final prefix = line.substring(0, startIndex);
        final content = line.substring(startIndex).trim();
        if (content.isNotEmpty) {
          return '$prefix ${List.filled(content.length, '*').join()}';
        }
      }
    }
    return _removeUrlCredentials(line);
  }).join('\n');
}

String _removeUrlCredentials(String input) => input.replaceAllMapped(
      RegExp(r'(https?://)[^/@\s]+@', caseSensitive: false),
      (match) => '${match.group(1)}***@',
    );

String exec(List<String> args) {
  final result = Process.runSync(
    args.first,
    args.sublist(1),
  );

  if (result.exitCode != 0) {
    final stderr = result.stderr.toString().trim();
    throw ProcessException(
      args.first,
      args.sublist(1),
      stderr.isEmpty ? 'Command exited with code ${result.exitCode}' : stderr,
      result.exitCode,
    );
  }

  return result.stdout.toString().trimRight();
}

String execFlutter(List<String> args) {
  return exec(
    Platform.isWindows
        ? ['cmd.exe', '/c', 'flutter', ...args]
        : ['flutter', ...args],
  );
}

String execOptional(List<String> args) {
  final result = Process.runSync(
    args.first,
    args.sublist(1),
  );

  return result.exitCode == 0 ? result.stdout.toString().trimRight() : '';
}

extension StringExtension on String {
  String valueOr(String empty) => isNotEmpty ? this : empty;
}
