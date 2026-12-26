// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_page.dart';

/// The [GitStampPage] displays a main GitStamp page.
///
/// You should use [GitStampNode.listTile] as a GitStamp.listTile or the
/// [GitStampNode.showMainPage] as a GitStamp.showMainPage function.
class GitStampPage extends StatefulWidget {
  const GitStampPage({
    super.key,
    required this.gitStamp,
    required this.gitStampVersion,
    this.showDetails = false,
    this.showFiles = false,
    this.monospaceFontFamily,
    this.encryptDebugKey,
    this.encryptDebugIv,
  });

  /// The [GitStampNode] class contains information provided during generation.
  final GitStampNode gitStamp;

  /// GitStamp version.
  final String gitStampVersion;

  /// For debug version only.
  final bool showDetails;

  /// For debug version only.
  final bool showFiles;

  /// Font name used to display changes.
  ///
  /// This field is not required, but if we want the changes to be displayed
  /// evenly, we need to pass the font name.
  ///
  /// See for example:
  /// https://github.com/arononak/git_stamp/blob/main/example/lib/main.dart#L9
  final String? monospaceFontFamily;

  /// For debug version only.
  final String? encryptDebugKey;

  /// For debug version only.
  final String? encryptDebugIv;

  @override
  State<GitStampPage> createState() => _GitStampPageState();
}

class _GitStampPageState extends State<GitStampPage> {
  bool itemLargeType = true;
  String? _filterAuthorName;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.showDetails) {
        _showDetailsBottomSheet(
          context,
          gitStamp: widget.gitStamp,
          gitStampVersion: widget.gitStampVersion,
        );
      }

      if (widget.showFiles) {
        _showModal(
          context: context,
          child: _GitStampRepoFiles(gitStamp: widget.gitStamp),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isVeryCompact = MediaQuery.sizeOf(context).width < 360;

    void showAuthorFilter() {
      _showModal(
        context: context,
        isScrollControlled: true,
        child: _GitStampFilterList(
          gitStamp: widget.gitStamp,
          selectedUser: _filterAuthorName,
          onFilterPressed: (author) {
            Navigator.pop(context);
            setState(() => _filterAuthorName = author);
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        toolbarHeight: 56,
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Git Stamp',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: isVeryCompact ? 14 : null,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
            ),
            const SizedBox(width: 6),
            _GitStampTextLabel(
              text: widget.gitStamp.commitCount.toString(),
              dense: isVeryCompact,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: itemLargeType ? 'Compact list' : 'Expanded list',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            onPressed: () => setState(() => itemLargeType = !itemLargeType),
            icon: Icon(
              itemLargeType ? Icons.view_agenda_outlined : Icons.view_list,
            ),
          ),
          IconButton(
            tooltip: 'Filter by author',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            onPressed: showAuthorFilter,
            icon: Icon(
              Icons.filter_list,
              color: _filterAuthorName == null
                  ? null
                  : Theme.of(context).colorScheme.primary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              tooltip: 'Repository overview',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              onPressed: () => _showDetailsBottomSheet(
                context,
                gitStamp: widget.gitStamp,
                gitStampVersion: widget.gitStampVersion,
              ),
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
          ),
        ],
      ),
      body: widget.gitStamp.isEncrypted
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  margin: const EdgeInsets.all(24),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 32,
                      horizontal: 24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_outline,
                          size: 56,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Encrypted build',
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enter the key and initialization vector to display repository data.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () {
                            _showModal(
                              context: context,
                              isScrollControlled: true,
                              child: _GitStampDecryptForm(
                                gitStamp: widget.gitStamp,
                                startKey: widget.encryptDebugKey,
                                startIv: widget.encryptDebugIv,
                                onSuccess: () => setState(() {}),
                              ),
                            );
                          },
                          icon: const Icon(Icons.lock_open),
                          label: const Text('Decrypt data'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: _GitStampCommitList(
                  gitStamp: widget.gitStamp,
                  filterName: _filterAuthorName,
                  itemLargeType: itemLargeType,
                  monospaceFontFamily: widget.monospaceFontFamily,
                ),
              ),
            ),
    );
  }
}
