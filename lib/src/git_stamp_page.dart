// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:aron_gradient_line/aron_gradient_line.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'model/dateable.dart';
import 'model/commit.dart';
import 'model/package.dart';
import 'model/tag.dart';
import 'git_stamp_node.dart';

part 'git_stamp_page/repository_actions.dart';
part 'git_stamp_page/main_page.dart';
part 'git_stamp_page/commit_views.dart';
part 'git_stamp_page/repository_overview.dart';
part 'git_stamp_page/repository_sheets.dart';
part 'git_stamp_page/diff_and_decryption.dart';
part 'git_stamp_page/sheet_chrome.dart';
