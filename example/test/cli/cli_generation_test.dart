import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../bin/git_stamp.dart' as cli;
import '../../../bin/src/git_stamp_build_model.dart';
import '../../../bin/src/git_stamp_file_utils.dart' as file_utils;
import '../../../bin/src/git_stamp_files.dart' as generator_files;

const generatedFilesByOption = <String, List<String>>{
  'commit-list': ['commit_list.dart'],
  'diff-list': ['diff_list.dart'],
  'diff-stat-list': ['diff_stat_list.dart'],
  'build-branch': ['build_branch.dart'],
  'build-date-time': ['build_date_time.dart'],
  'build-system-info': ['build_system_info.dart'],
  'repo-creation-date': ['repo_creation_date.dart'],
  'repo-path': ['repo_path.dart'],
  'observed-files-list': ['observed_files_list.dart'],
  'app-version': ['app_version.dart'],
  'app-build': ['app_build.dart'],
  'app-name': ['app_name.dart'],
  'git-config': [
    'git_config_global_user_name.dart',
    'git_config_global_user_email.dart',
    'git_config_user_name.dart',
    'git_config_user_email.dart',
  ],
  'git-remote': ['git_remote.dart'],
  'git-config-list': ['git_config_list.dart'],
  'git-count-objects': ['git_count_objects.dart'],
  'git-tag-list': ['git_tag_list.dart'],
  'git-branch-list': ['git_branch_list.dart'],
  'git-reflog': ['git_reflog.dart'],
  'packages': ['packages.dart'],
  'deps': ['deps.dart'],
  'build-machine': ['build_machine.dart'],
};

void main() {
  test('generated files cover all supported custom build options', () {
    expect(
      generatedFilesByOption.keys.toSet(),
      equals(GitStampBuildModel.genOnlyOptions.toSet()),
    );

    for (final files in generatedFilesByOption.values) {
      for (final filename in files) {
        final file = File('lib/git_stamp/data/$filename');
        expect(file.existsSync(), isTrue, reason: filename);
        expect(file.readAsStringSync().trim(), isNotEmpty, reason: filename);
      }
    }
  });

  test('custom build model selects only requested data', () {
    final model = GitStampBuildModel.custom(['build-branch', 'app-name']);

    expect(model.buildBranch, isTrue);
    expect(model.appName, isTrue);
    expect(model.commitList, isFalse);
    expect(model.generateFlutterFiles, isFalse);
    expect(model.generateFlutterIcon, isFalse);
  });

  test('CLI limit accepts positive integers and rejects invalid values', () {
    expect(cli.parseLimit(null), isNull);
    expect(cli.parseLimit('1'), 1);
    expect(cli.parseLimit('25'), 25);
    expect(() => cli.parseLimit('0'), throwsFormatException);
    expect(() => cli.parseLimit('-2'), throwsFormatException);
    expect(() => cli.parseLimit('not-a-number'), throwsFormatException);
  });

  test('generated string literals preserve arbitrary content', () {
    const value =
        "quotes: \"double\", '''triple''', dollar: \$value, path: C:\\repo\nnext";
    final source = _TestDataFile(value).generatedContent;
    const prefix = 'const sample = ';
    final encoded = source.substring(prefix.length, source.length - 1);

    expect(jsonDecode(encoded.replaceAll(r'\$', r'$')), value);
  });

  test('Git remote and config output redact URL credentials', () {
    _withTempRepository(() {
      const remote = 'https://user:secret@example.com/repository.git';
      _runGit(['remote', 'add', 'origin', remote]);

      final remotes = generator_files.GitRemote(null).variableContent;
      final config = generator_files.GitConfigList(null).variableContent;

      expect(remotes, contains('https://***@example.com/repository.git'));
      expect(config, contains('https://***@example.com/repository.git'));
      expect(remotes, isNot(contains('secret')));
      expect(config, isNot(contains('secret')));
    });
  });

  test('Git tag names containing punctuation produce valid JSON', () {
    _withTempRepository(() {
      _runGit(['config', 'user.name', 'Git Stamp Test']);
      _runGit(['config', 'user.email', 'git-stamp@example.com']);
      File('tracked.txt').writeAsStringSync('test');
      _runGit(['add', 'tracked.txt']);
      _runGit(['commit', '--quiet', '-m', 'test']);
      _runGit(['tag', 'release-{quoted}']);

      final tags = jsonDecode(generator_files.GitTagList(null).variableContent)
          as List<dynamic>;

      expect(tags, hasLength(1));
      final tag = tags.single as Map<String, dynamic>;
      expect(tag['name'], 'release-{quoted}');
      expect(tag['date'], isNotEmpty);
    });
  });

  test('build machine output remains valid JSON', () {
    final flutterVersion = Process.runSync(
      'flutter',
      ['--no-version-check', '--version', '--machine'],
    );
    expect(flutterVersion.exitCode, 0,
        reason: flutterVersion.stderr.toString());

    final expected = jsonDecode(flutterVersion.stdout.toString());
    final generated =
        jsonDecode(generator_files.BuildMachine(null).variableContent);

    expect(generated, expected);
  });

  test('byte sizes use compact, readable units', () {
    expect(file_utils.formatSize(0), '0 B');
    expect(file_utils.formatSize(1), '1 B');
    expect(file_utils.formatSize(1023), '1023 B');
    expect(file_utils.formatSize(1024), '1 KB');
    expect(file_utils.formatSize(1536), '1.5 KB');
    expect(file_utils.formatSize(2560), '2.5 KB');
  });
}

class _TestDataFile extends file_utils.GitStampDataFile {
  _TestDataFile(this.value);

  final String value;

  @override
  String get filename => 'test.dart';

  @override
  String get variableName => 'sample';

  @override
  String get variableContent => value;

  String get generatedContent => content;
}

void _withTempRepository(void Function() callback) {
  final originalDirectory = Directory.current;
  final repository = Directory.systemTemp.createTempSync('git_stamp_test_');
  try {
    Directory.current = repository.path;
    _runGit(['init', '--quiet']);
    callback();
  } finally {
    Directory.current = originalDirectory;
    repository.deleteSync(recursive: true);
  }
}

void _runGit(List<String> arguments) {
  final result = Process.runSync('git', arguments);
  if (result.exitCode != 0) {
    throw StateError(result.stderr.toString());
  }
}
