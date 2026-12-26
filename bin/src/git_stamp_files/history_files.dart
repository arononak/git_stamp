// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_files.dart';

class CommitList extends GitStampDataFile {
  final int? count;

  CommitList(super.encrypt, {this.count});

  @override
  String get filename => 'commit_list.dart';

  @override
  String get variableName => 'gitStampCommitList';

  @override
  String get variableContent {
    final gitLogJson = exec([
      'git',
      'log',
      if (count != null) ...['-n', '$count'],
      '--pretty=format:%H%x1f%s%x1f%ad%x1f%an%x1f%ae%x1e',
      '--date=format-local:%Y-%m-%d %H:%M:%S %z',
    ]);

    final logs =
        gitLogJson.split('\x1e').where((entry) => entry.isNotEmpty).map((
      entry,
    ) {
      final fields = entry.split('\x1f').map((field) => field.trim()).toList();
      String fieldAt(int index) => index < fields.length ? fields[index] : '';
      return {
        'hash': fieldAt(0),
        'subject': fieldAt(1),
        'date': fieldAt(2),
        'authorName': fieldAt(3),
        'authorEmail': fieldAt(4),
      };
    }).toList();

    return jsonEncode(logs);
  }
}

class DiffList extends GitStampDataFile {
  final int? count;
  final bool generateEmpty;

  DiffList(super.encrypt, this.generateEmpty, {this.count});

  @override
  String get filename => 'diff_list.dart';

  @override
  String get variableName => 'gitStampDiffList';

  @override
  String get variableContent {
    final map = <String, String>{};

    if (generateEmpty == false) {
      final hashes = exec([
        'git',
        'rev-list',
        '--all',
        if (count != null) ...['-n', '$count'],
      ]).trim().split(RegExp(r'\r?\n')).where((hash) => hash.isNotEmpty);

      for (var hash in hashes) {
        map[hash] = exec(['git', 'show', hash]);
      }
    }

    return jsonEncode(map).replaceAll("'", r"\'");
  }
}

class DiffStatList extends GitStampDataFile {
  final int? count;
  final bool generateEmpty;

  DiffStatList(super.encrypt, this.generateEmpty, {this.count});

  @override
  String get filename => 'diff_stat_list.dart';

  @override
  String get variableName => 'gitStampDiffStatList';

  @override
  String get variableContent {
    final map = <String, String>{};

    if (generateEmpty == false) {
      final hashes = exec([
        'git',
        'rev-list',
        '--all',
        if (count != null) ...['-n', '$count'],
      ]).trim().split(RegExp(r'\r?\n')).where((hash) => hash.isNotEmpty);

      for (var hash in hashes) {
        map[hash] = exec(['git', 'show', '--stat=160', hash]);
      }
    }

    return jsonEncode(map).replaceAll("'", r"\'");
  }
}
