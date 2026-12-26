// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_files.dart';

class GitTagList extends GitStampDataFile {
  GitTagList(super.encrypt);

  @override
  String get filename => 'git_tag_list.dart';

  @override
  String get variableName => 'gitStampGitTagList';

  @override
  String get variableContent {
    final tagsList = exec([
      'git',
      'for-each-ref',
      '--sort=-creatordate',
      '--format=%(refname:short)%09%(creatordate:iso8601)',
      'refs/tags',
    ]);

    final tags = LineSplitter.split(tagsList)
        .where((line) => line.trim().isNotEmpty)
        .map((line) {
      final fields = line.split('\t');
      return {
        'name': fields.first,
        'date': fields.length > 1 ? fields[1] : '',
      };
    }).toList();

    return jsonEncode(tags);
  }
}

class GitBranchList extends GitStampDataFile {
  GitBranchList(super.encrypt);

  @override
  String get filename => 'git_branch_list.dart';

  @override
  String get variableName => 'gitStampGitBranchList';

  @override
  String get variableContent => exec(['git', 'branch', '-a']);
}

class GitReflog extends GitStampDataFile {
  GitReflog(super.encrypt);

  @override
  String get filename => 'git_reflog.dart';

  @override
  String get variableName => 'gitStampGitReflog';

  @override
  String get variableContent => exec(['git', 'reflog']);
}
