// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_page.dart';

/// The [GitStampDetailsPage] displays a page with commit diff.
///
/// You should use [GitStampListTile] or the [GitStampNode.showMainPage]
/// function as a GitStamp.showMainPage.
class GitStampDetailsPage extends StatefulWidget {
  /// The [GitStampNode] class contains information provided during generation.
  final GitStampNode gitStamp;

  /// The model used to store information about the [Commit].
  ///
  /// Stores information about the commit.
  final Commit commit;

  /// Font name used to display changes.
  ///
  /// This field is not required, but if we want the changes to be displayed
  /// evenly, we need to pass the font name.
  ///
  /// See for example:
  /// https://github.com/arononak/git_stamp/blob/main/example/lib/main.dart#L9
  final String? monospaceFontFamily;

  const GitStampDetailsPage({
    super.key,
    required this.gitStamp,
    required this.commit,
    this.monospaceFontFamily,
  });

  @override
  State<GitStampDetailsPage> createState() => _GitStampDetailsPageState();
}

class _GitStampDetailsPageState extends State<GitStampDetailsPage> {
  String get _hash => widget.commit.hash;

  String get _diff => widget.gitStamp.diffList.elementForHash(_hash);

  var _fontSize = 12;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 420;
    final shortHash = widget.commit.hash.length <= 7
        ? widget.commit.hash
        : widget.commit.hash.substring(0, 7);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: isCompact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Commit $shortHash',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  Text(
                    widget.commit.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _GitStampCommitListHeader(commit: widget.commit),
              ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(3.0),
          child: AronGradientLine(),
        ),
        actions: [
          IconButton(
            tooltip: 'Decrease font size',
            visualDensity: isCompact ? VisualDensity.compact : null,
            padding: isCompact ? EdgeInsets.zero : null,
            constraints: isCompact
                ? const BoxConstraints.tightFor(width: 36, height: 40)
                : null,
            onPressed: () => setState(
              () => _fontSize = (_fontSize - 1).clamp(1, 32).toInt(),
            ),
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 24,
            child: Center(
              child: Text(
                _fontSize.toString(),
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Increase font size',
            visualDensity: isCompact ? VisualDensity.compact : null,
            padding: isCompact ? EdgeInsets.zero : null,
            constraints: isCompact
                ? const BoxConstraints.tightFor(width: 36, height: 40)
                : null,
            onPressed: () => setState(
              () => _fontSize = (_fontSize + 1).clamp(1, 32).toInt(),
            ),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.of(context).size.width - 32,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _GitStampDetailsPageText(
                        diffList: _diff,
                        monospaceFontFamily: widget.monospaceFontFamily,
                        fontSize: _fontSize.toDouble(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Copy diff',
        onPressed: () => _copyToClipboard(context, _diff),
        child: const Icon(Icons.copy),
      ),
    );
  }
}

class _GitStampTextLabel extends StatelessWidget {
  final String text;
  final bool dense;

  const _GitStampTextLabel({required this.text, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minWidth: 28),
      height: dense ? 22 : 28,
      padding: EdgeInsets.symmetric(horizontal: dense ? 6 : 8),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(dense ? 11 : 14),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontSize: dense ? 10 : 12,
          fontWeight: FontWeight.w800,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}

class _GitStampCommitHeader {
  final String date;
  final int count;

  const _GitStampCommitHeader({required this.date, required this.count});
}

class _GitStampCommitList extends StatelessWidget {
  final GitStampNode gitStamp;
  final String? filterName;
  final bool itemLargeType;
  final String? monospaceFontFamily;

  const _GitStampCommitList({
    required this.gitStamp,
    this.filterName,
    this.itemLargeType = true,
    this.monospaceFontFamily,
  });

  @override
  Widget build(BuildContext context) {
    List<dynamic> listElement = [];

    final commitAndTags = <Dateable>[
      ...gitStamp.tagList,
      ...gitStamp.commitList,
    ];

    commitAndTags.sort(
      (a, b) {
        final first = DateTime.tryParse(b.date);
        final second = DateTime.tryParse(a.date);
        if (first == null || second == null) return b.date.compareTo(a.date);
        return first.compareTo(second);
      },
    );

    groupBy(
      commitAndTags.where(
        (e) => e is! Commit
            ? true
            : filterName == null
                ? true
                : e.authorName == filterName,
      ),
      (e) => e.date.asOnlyDate,
    ).forEach((key, dateable) {
      listElement.add(_GitStampCommitHeader(date: key, count: dateable.length));
      listElement.addAll(dateable);
    });

    return ListView.builder(
      itemCount: listElement.length,
      itemBuilder: (context, index) {
        final element = listElement[index];

        switch (element) {
          case _GitStampCommitHeader():
            return _GitStampDateListElement(
              date: element.date,
              count: element.count,
            );
          case Commit():
            return GitStampCommitListElement(
              gitStamp: gitStamp,
              commit: element,
              itemLargeType: itemLargeType,
              monospaceFontFamily: monospaceFontFamily,
            );
          case Tag():
            return _GitStampTagListElement(
              tag: element,
              itemLargeType: itemLargeType,
            );
          default:
            return SizedBox();
        }
      },
    );
  }
}

class _GitStampDateListElement extends StatelessWidget {
  final String date;
  final int count;

  const _GitStampDateListElement({required this.date, required this.count});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 28),
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Class [GitStampCommitListElement] is public only for tests.
class GitStampCommitListElement extends StatelessWidget {
  final GitStampNode gitStamp;
  final Commit commit;
  final bool itemLargeType;
  final String? monospaceFontFamily;

  const GitStampCommitListElement({
    super.key,
    required this.gitStamp,
    required this.commit,
    required this.itemLargeType,
    this.monospaceFontFamily,
  });

  bool get _isBotCommit => commit.authorEmail.contains('[bot]');

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final shortHash =
        commit.hash.length <= 7 ? commit.hash : commit.hash.substring(0, 7);

    return Card(
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surface,
      margin: EdgeInsets.symmetric(
        horizontal: itemLargeType == false ? 8.0 : 12.0,
        vertical: itemLargeType == false ? 2.0 : 5.0,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(itemLargeType ? 14 : 12),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.65),
          width: 0.5,
        ),
      ),
      elevation: 0,
      child: InkWell(
        onTap: gitStamp.isLiteVersion
            ? null
            : () => showGitDiffStat(context, gitStamp: gitStamp),
        splashColor: colorScheme.primary.withValues(alpha: 0.16),
        highlightColor: colorScheme.primary.withValues(alpha: 0.06),
        hoverColor: colorScheme.primary.withValues(alpha: 0.05),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            itemLargeType ? 14 : 10,
            itemLargeType ? 12 : 8,
            itemLargeType ? 8 : 6,
            itemLargeType ? 12 : 8,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: itemLargeType ? 42 : 34,
                height: itemLargeType ? 42 : 34,
                decoration: BoxDecoration(
                  color: _isBotCommit
                      ? colorScheme.tertiaryContainer
                      : colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(
                    itemLargeType ? 12 : 10,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  _isBotCommit ? Icons.smart_toy_outlined : Icons.code,
                  size: itemLargeType ? 21 : 18,
                  color: _isBotCommit
                      ? colorScheme.onTertiaryContainer
                      : colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      commit.subject,
                      maxLines: itemLargeType ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: itemLargeType ? 15 : 14,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    if (itemLargeType) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            shortHash,
                            style: TextStyle(
                              fontFamily: monospaceFontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                            ),
                          ),
                          Text(
                            commit.authorName.isEmpty
                                ? 'Unknown author'
                                : commit.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            commit.date,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy commit hash',
                visualDensity: VisualDensity.compact,
                onPressed: () => _copyToClipboard(context, commit.hash),
                icon: Icon(
                  Icons.copy_outlined,
                  size: 19,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (!gitStamp.isLiteVersion)
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void showGitDiffStat(BuildContext context, {required GitStampNode gitStamp}) {
    _showModal(
      context: context,
      isScrollControlled: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: _GitStampCommitListHeader(commit: commit),
                  ),
                ),
                IconButton(
                  tooltip: 'Open full diff',
                  onPressed: () {
                    gitStamp.showDetailsPage(
                      context: context,
                      commit: commit,
                      monospaceFontFamily: monospaceFontFamily,
                    );
                  },
                  icon: const Icon(Icons.open_in_new),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SelectableText(
                      gitStamp.diffStatList.elementForHash(commit.hash),
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.45,
                        fontFamily: monospaceFontFamily ?? 'monospace',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GitStampTagListElement extends StatelessWidget {
  final Tag tag;
  final bool itemLargeType;

  const _GitStampTagListElement({
    required this.tag,
    required this.itemLargeType,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surface,
      margin: EdgeInsets.symmetric(
        horizontal: itemLargeType == false ? 8.0 : 12.0,
        vertical: itemLargeType == false ? 2.0 : 4.0,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.18),
          width: 0.75,
        ),
      ),
      elevation: 0,
      child: Container(
        height: itemLargeType ? 58 : 44,
        padding: EdgeInsets.symmetric(horizontal: itemLargeType ? 12 : 10),
        child: Row(
          children: [
            Container(
              width: itemLargeType ? 34 : 30,
              height: itemLargeType ? 34 : 30,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.sell_outlined,
                size: itemLargeType ? 18 : 16,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                tag.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: itemLargeType ? 15 : 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            if (itemLargeType)
              Text(
                tag.date,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GitStampCommitListHeader extends StatelessWidget {
  final Commit commit;

  const _GitStampCommitListHeader({required this.commit});

  @override
  Widget build(BuildContext context) {
    final shortHash =
        commit.hash.length <= 7 ? commit.hash : commit.hash.substring(0, 7);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: shortHash,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
            ),
          ),
          const TextSpan(
            text: ' - ',
            style: TextStyle(fontWeight: FontWeight.normal),
          ),
          TextSpan(
            text: commit.subject,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
