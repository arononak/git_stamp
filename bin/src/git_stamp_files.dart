// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pubspec_parse/pubspec_parse.dart';
import 'package:pub_semver/pub_semver.dart';

import 'raw_git_stamp.dart';
import 'git_stamp_file_utils.dart';
import 'git_stamp_build_model.dart';

part 'git_stamp_files/commands.dart';
part 'git_stamp_files/main_files.dart';
part 'git_stamp_files/history_files.dart';
part 'git_stamp_files/build_metadata.dart';
part 'git_stamp_files/git_metadata.dart';
part 'git_stamp_files/references.dart';
part 'git_stamp_files/pubspec_data.dart';
