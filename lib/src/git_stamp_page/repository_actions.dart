// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_page.dart';

const _textBold = TextStyle(fontSize: 12, fontWeight: FontWeight.bold);

extension _GitStampNode on GitStampNode {
  Map<String, int> get commitCountByAuthor {
    Map<String, int> map = {};

    for (Commit commit in commitList) {
      map.update(commit.authorName, (value) => (value) + 1, ifAbsent: () => 1);
    }

    return map;
  }

  List<String> get commitAuthors {
    Set<String> authors = {};

    for (Commit commit in commitList) {
      authors.add(commit.authorName);
    }

    return authors.toList();
  }
}

extension _Color on Color {
  Color changeOpacity(double opacity) => withAlpha((255.0 * opacity).round());
}

void _showDetailsBottomSheet(
  BuildContext context, {
  required GitStampNode gitStamp,
  required String gitStampVersion,
}) {
  _showModal(
    context: context,
    isScrollControlled: true,
    child: _GitStampRepoDetails(
      gitStamp: gitStamp,
      gitStampVersion: gitStampVersion,
    ),
  );
}

void _showTextSheet(
  BuildContext context, {
  required String title,
  required String message,
}) {
  _showModal(
    context: context,
    isScrollControlled: true,
    child: _GitStampTextSheet(title: title, message: message),
  );
}

void _showCommitStatistics(BuildContext context, GitStampNode gitStamp) {
  _showModal(
    context: context,
    isScrollControlled: true,
    child: _GitStampStatisticsSheet(gitStamp: gitStamp),
  );
}

void _showPackagesDialog(BuildContext context, GitStampNode gitStamp) {
  Widget buildItem(Package item) {
    final version = item.current?.version;
    final latest = item.latest?.version;
    final possibleUpdate =
        version != null && latest != null && version != latest;

    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: possibleUpdate
                  ? colorScheme.tertiaryContainer
                  : colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              possibleUpdate ? Icons.arrow_upward_rounded : Icons.check_rounded,
              size: 18,
              color: possibleUpdate
                  ? colorScheme.onTertiaryContainer
                  : colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.package ?? 'Unknown package',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  possibleUpdate ? 'Latest: $latest' : 'Up to date',
                  style: TextStyle(
                    fontSize: 11,
                    color: possibleUpdate
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: possibleUpdate
                  ? colorScheme.tertiaryContainer
                  : colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              version ?? '-',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: possibleUpdate
                    ? colorScheme.onTertiaryContainer
                    : colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  final items = gitStamp.packageList.toList();
  items.sort((a, b) => a.kind?.compareTo(b.kind ?? '') ?? 0);
  final groupedItems = groupBy(items, (item) => item.kind);
  final categories = <String, String>{
    'direct': 'Dependencies',
    'dev': 'Development',
    'transitive': 'Transitive',
  };

  _showDialog(
    context: context,
    titleFirst: 'Packages',
    titleSecond: '${items.length}',
    child: items.isEmpty
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 38,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 10),
                const Text('No packages found'),
              ],
            ),
          )
        : ListView(
            children: [
              ...categories.entries.where((entry) {
                return groupedItems[entry.key]?.isNotEmpty ?? false;
              }).map((entry) {
                final values = groupedItems[entry.key]!;
                final colorScheme = Theme.of(context).colorScheme;
                final icon = switch (entry.key) {
                  'direct' => Icons.layers_outlined,
                  'dev' => Icons.build_outlined,
                  _ => Icons.account_tree_outlined,
                };
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                    childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    backgroundColor: colorScheme.surfaceContainerLow,
                    collapsedBackgroundColor: colorScheme.surfaceContainerLow,
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        icon,
                        size: 19,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(
                      entry.value,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      '${values.length} ${values.length == 1 ? 'package' : 'packages'}',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    children: values.map(buildItem).toList(),
                  ),
                );
              }),
            ],
          ),
  );
}

void _showDepsDialog(BuildContext context, GitStampNode gitStamp) {
  _showDialog(
    context: context,
    titleFirst: 'Deps',
    titleSecond: 'pubspec.yaml',
    child: Container(
      width: double.maxFinite,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: _GitStampScrollableText(
        text: gitStamp.deps,
        padding: const EdgeInsets.all(16),
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 12,
          height: 1.5,
        ),
      ),
    ),
  );
}
