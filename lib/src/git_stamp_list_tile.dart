// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

import 'package:flutter/material.dart';

import 'git_stamp_node.dart';

/// The [GitStampListTile] class used when we want to go to the main screen of the tool.
///
/// Example:
/// ```dart
/// const Row(
///   mainAxisAlignment: MainAxisAlignment.spaceAround,
///   children: <Widget>[
///     GitStampListTile(),
///   ],
/// ),
/// ```
class GitStampListTile extends StatelessWidget {
  /// The [GitStampNode] class contains information provided during generation.
  final GitStampNode gitStamp;

  /// GitStamp version.
  final String gitStampVersion;

  /// Font name used to display changes.
  ///
  /// This field is not required, but if we want the changes to be displayed
  /// evenly, we need to pass the font name.
  ///
  /// See for example:
  /// https://github.com/arononak/git_stamp/blob/main/example/lib/main.dart#L9
  final String? monospaceFontFamily;

  /// Called when the user taps.
  final VoidCallback onPressed;

  const GitStampListTile({
    super.key,
    required this.gitStamp,
    required this.gitStampVersion,
    required this.onPressed,
    this.monospaceFontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        splashColor: Theme.of(context).colorScheme.primaryContainer,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          title: const Text(
            'Git Stamp',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            gitStamp.sha,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
            child: const Icon(Icons.commit),
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
