// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_files.dart';

class GitConfigGlobalUserName extends GitStampDataFile {
  GitConfigGlobalUserName(super.encrypt);

  @override
  String get filename => 'git_config_global_user_name.dart';

  @override
  String get variableName => 'gitStampGitConfigGlobalUserName';

  @override
  String get variableContent =>
      execOptional(['git', 'config', '--global', 'user.name']).valueOr(
        'EMPTY USER',
      );
}

class GitConfigGlobalUserEmail extends GitStampDataFile {
  GitConfigGlobalUserEmail(super.encrypt);

  @override
  String get filename => 'git_config_global_user_email.dart';

  @override
  String get variableName => 'gitStampGitConfigGlobalUserEmail';

  @override
  String get variableContent =>
      execOptional(['git', 'config', '--global', 'user.email']).valueOr(
        'EMPTY EMAIL',
      );
}

class GitConfigUserName extends GitStampDataFile {
  GitConfigUserName(super.encrypt);

  @override
  String get filename => 'git_config_user_name.dart';

  @override
  String get variableName => 'gitStampGitConfigUserName';

  @override
  String get variableContent =>
      execOptional(['git', 'config', 'user.name']).valueOr('EMPTY USER');
}

class GitConfigUserEmail extends GitStampDataFile {
  GitConfigUserEmail(super.encrypt);

  @override
  String get filename => 'git_config_user_email.dart';

  @override
  String get variableName => 'gitStampGitConfigUserEmail';

  @override
  String get variableContent =>
      execOptional(['git', 'config', 'user.email']).valueOr('EMPTY EMAIL');
}

class GitRemote extends GitStampDataFile {
  GitRemote(super.encrypt);

  @override
  String get filename => 'git_remote.dart';

  @override
  String get variableName => 'gitStampGitRemoteList';

  @override
  String get variableContent =>
      _removeUrlCredentials(exec(['git', 'remote', '-v']));
}

class GitConfigList extends GitStampDataFile {
  GitConfigList(super.encrypt);

  @override
  String get filename => 'git_config_list.dart';

  @override
  String get variableName => 'gitStampGitConfigList';

  @override
  String get variableContent {
    final gitConfig = exec(['git', 'config', '--list']);

    return _removeTokens(gitConfig);
  }
}

class GitCountObjects extends GitStampDataFile {
  GitCountObjects(super.encrypt);

  @override
  String get filename => 'git_count_objects.dart';

  @override
  String get variableName => 'gitStampGitCountObjects';

  @override
  String get variableContent => exec(['git', 'count-objects', '-vH']);
}
