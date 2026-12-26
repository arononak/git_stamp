// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_files.dart';

class RepoCreationDate extends GitStampDataFile {
  RepoCreationDate(super.encrypt);

  @override
  String get filename => 'repo_creation_date.dart';

  @override
  String get variableName => 'gitStampRepoCreationDate';

  @override
  String get variableContent {
    final creationDate = exec([
      'git',
      'log',
      '--reverse',
      '--pretty=format:%ad',
      '--date=format:%Y-%m-%d %H:%M:%S %z',
    ]);

    final dates = creationDate.toString().split('\n');

    return dates.first.trim();
  }
}

class BuildBranch extends GitStampDataFile {
  BuildBranch(super.encrypt);

  @override
  String get filename => 'build_branch.dart';

  @override
  String get variableName => 'gitStampBuildBranch';

  @override
  String get variableContent {
    final currentBranch = exec(['git', 'rev-parse', '--abbrev-ref', 'HEAD']);

    return currentBranch.toString().trim();
  }
}

class BuildDateTime extends GitStampDataFile {
  BuildDateTime(super.encrypt);

  @override
  String get filename => 'build_date_time.dart';

  @override
  String get variableName => 'gitStampBuildDateTime';

  @override
  String get variableContent {
    final now = DateTime.now();

    final buildDateTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final offsetMinutes = now.timeZoneOffset.inMinutes;
    final sign = offsetMinutes >= 0 ? '+' : '-';
    final absoluteOffset = offsetMinutes.abs();
    final offsetHours = (absoluteOffset ~/ 60).toString().padLeft(2, '0');
    final offsetRemainingMinutes =
        (absoluteOffset % 60).toString().padLeft(2, '0');

    return '${buildDateTime.trim()} $sign$offsetHours$offsetRemainingMinutes';
  }
}

class BuildSystemInfo extends GitStampDataFile {
  BuildSystemInfo(super.encrypt);

  @override
  String get filename => 'build_system_info.dart';

  @override
  String get variableName => 'gitStampBuildSystemInfo';

  @override
  String get variableContent {
    final systemInfo = exec(['flutter', 'doctor', '--verbose']);

    return systemInfo.toString().trim();
  }
}

class BuildMachine extends GitStampDataFile {
  BuildMachine(super.encrypt);

  @override
  String get filename => 'build_machine.dart';

  @override
  String get variableName => 'gitStampBuildMachine';

  @override
  String get variableContent {
    final buildMachine = exec([
      'flutter',
      '--no-version-check',
      '--version',
      '--machine',
    ]);

    return buildMachine.trim();
  }
}

class RepoPath extends GitStampDataFile {
  RepoPath(super.encrypt);

  @override
  String get filename => 'repo_path.dart';

  @override
  String get variableName => 'gitStampRepoPath';

  @override
  String get variableContent {
    final repoPath = exec(['git', 'rev-parse', '--show-toplevel']);

    return repoPath.toString().trim();
  }
}

class ObservedFilesList extends GitStampDataFile {
  ObservedFilesList(super.encrypt);

  @override
  String get filename => 'observed_files_list.dart';

  @override
  String get variableName => 'gitStampObservedFilesList';

  @override
  String get variableContent {
    final toplevel = exec(['git', 'rev-parse', '--show-toplevel']).trim();
    final files = exec(['git', '-C', toplevel, 'ls-files']);

    return files;
  }
}

class AppVersion extends GitStampDataFile {
  AppVersion(super.encrypt);

  @override
  String get filename => 'app_version.dart';

  @override
  String get variableName => 'gitStampAppVersion';

  @override
  String get variableContent {
    final file = File('pubspec.yaml');
    final content = file.readAsStringSync();
    final pubspec = Pubspec.parse(content);
    final version = pubspec.version ?? Version(0, 0, 0, build: '0');

    return '${version.major}.${version.minor}.${version.patch}';
  }
}

class AppBuild extends GitStampDataFile {
  AppBuild(super.encrypt);

  @override
  String get filename => 'app_build.dart';

  @override
  String get variableName => 'gitStampAppBuild';

  @override
  String get variableContent {
    final file = File('pubspec.yaml');
    final content = file.readAsStringSync();
    final pubspec = Pubspec.parse(content);
    final version = pubspec.version ?? Version(0, 0, 0, build: '0');
    final buildNumber = version.build.firstOrNull ?? 'NO BUILD NUMBER';

    return buildNumber.toString();
  }
}

class AppName extends GitStampDataFile {
  AppName(super.encrypt);

  @override
  String get filename => 'app_name.dart';

  @override
  String get variableName => 'gitStampAppName';

  @override
  String get variableContent {
    final file = File('pubspec.yaml');
    final content = file.readAsStringSync();
    final pubspec = Pubspec.parse(content);

    return pubspec.name;
  }
}
