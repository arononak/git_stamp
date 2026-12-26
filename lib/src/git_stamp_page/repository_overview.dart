// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_page.dart';

class _GitStampDoubleText extends StatelessWidget {
  final String left;
  final String right;

  const _GitStampDoubleText(this.left, this.right);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              left,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SelectableText(
            right,
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: colorScheme.onSurface,
              fontFamily: _looksLikeCodeValue(right) ? 'monospace' : null,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

bool _looksLikeCodeValue(String value) =>
    value.contains('/') || value.length > 24 || value.contains('@');

class _GitStampRepoDetails extends StatelessWidget {
  const _GitStampRepoDetails({
    required this.gitStamp,
    required this.gitStampVersion,
  });

  final GitStampNode gitStamp;
  final String gitStampVersion;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenSize = MediaQuery.sizeOf(context);
    final screenHeight = screenSize.height;

    return SizedBox(
      width: screenSize.width.clamp(0.0, 720.0).toDouble(),
      height: screenHeight * 0.82,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom > 0 ? 16 : 0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.commit_rounded,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Repository overview',
                            maxLines: 1,
                            softWrap: false,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(height: 2),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Text(
                            'GitStamp $gitStampVersion · ${gitStamp.commitCount} commits',
                            maxLines: 1,
                            softWrap: false,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _GitStampBuildTypeBadge(gitStamp: gitStamp),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'QUICK ACCESS',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _GitStampActionChip(
                        icon: Icons.sell_outlined,
                        label: 'Tags',
                        key: const Key('show_tags_icon'),
                        onPressed: () => _showModal(
                          context: context,
                          child: _GitStampRepoTags(gitStamp: gitStamp),
                        ),
                      ),
                      _GitStampActionChip(
                        icon: Icons.call_split_rounded,
                        label: 'Branches',
                        onPressed: () => _showModal(
                          context: context,
                          child: _GitStampRepoBranches(gitStamp: gitStamp),
                        ),
                      ),
                      _GitStampActionChip(
                        icon: Icons.folder_outlined,
                        label: 'Files',
                        onPressed: () => _showModal(
                          context: context,
                          child: _GitStampRepoFiles(gitStamp: gitStamp),
                        ),
                      ),
                      _GitStampActionChip(
                        icon: Icons.history_rounded,
                        label: 'Reflog',
                        onPressed: () => _showModal(
                          context: context,
                          child: _GitStampRepoReflog(gitStamp: gitStamp),
                        ),
                      ),
                      _GitStampActionChip(
                        icon: Icons.inventory_2_outlined,
                        label: 'Packages',
                        onPressed: () => _showPackagesDialog(context, gitStamp),
                      ),
                      _GitStampActionChip(
                        icon: Icons.data_object_rounded,
                        label: 'Dependencies',
                        onPressed: () => _showDepsDialog(context, gitStamp),
                      ),
                      _GitStampActionChip(
                        icon: Icons.insights_rounded,
                        label: 'Statistics',
                        onPressed: () =>
                            _showCommitStatistics(context, gitStamp),
                      ),
                      _GitStampActionChip(
                        icon: Icons.dns_outlined,
                        label: 'Remotes',
                        onPressed: () => _showTextSheet(
                          context,
                          title: 'Git remotes',
                          message: gitStamp.gitRemote,
                        ),
                      ),
                      _GitStampActionChip(
                        icon: Icons.storage_outlined,
                        label: 'Object storage',
                        onPressed: () => _showTextSheet(
                          context,
                          title: 'Git object storage',
                          message: gitStamp.gitCountObjects,
                        ),
                      ),
                      _GitStampActionChip(
                        icon: Icons.settings_outlined,
                        label: 'Git config',
                        onPressed: () => _showTextSheet(
                          context,
                          title: 'Git configuration',
                          message: gitStamp.gitConfigList,
                        ),
                      ),
                      _GitStampActionChip(
                        icon: Icons.computer_outlined,
                        label: 'Build environment',
                        onPressed: () => _showTextSheet(
                          context,
                          title: 'Build environment',
                          message: gitStamp.buildSystemInfo,
                        ),
                      ),
                      _GitStampActionChip(
                        icon: Icons.more_horiz_rounded,
                        label: 'More',
                        onPressed: () => _showModal(
                          context: context,
                          isScrollControlled: true,
                          child: const _GitStampMore(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Divider(height: 1, color: colorScheme.outlineVariant),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GitStampOverviewSection(
                    icon: Icons.rocket_launch_outlined,
                    title: 'Build',
                    summary:
                        '${gitStamp.buildBranch} · ${gitStamp.sha.length > 7 ? gitStamp.sha.substring(0, 7) : gitStamp.sha}',
                    child: _buildBuildSection(context),
                  ),
                  const SizedBox(height: 12),
                  _GitStampOverviewSection(
                    icon: Icons.tune_rounded,
                    title: 'Environment',
                    summary:
                        'Flutter ${gitStamp.buildMachine.frameworkVersion} · Dart ${gitStamp.buildMachine.dartSdkVersion}',
                    child: _buildEnvironmentSection(context),
                  ),
                  const SizedBox(height: 12),
                  _GitStampOverviewSection(
                    icon: Icons.source_outlined,
                    title: 'Repository',
                    summary:
                        '${gitStamp.appName} · ${gitStamp.commitCount} commits',
                    child: _buildRepositorySection(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBuildSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GitStampDoubleText('Date', gitStamp.buildDateTime),
        _GitStampDoubleText('Path', gitStamp.repoPath),
        _GitStampDoubleText('Branch', gitStamp.buildBranch),
        _GitStampDoubleText(
          'Tag',
          gitStamp.tagList.isEmpty ? 'No tags' : gitStamp.tagList.first.name,
        ),
        _GitStampDoubleText('SHA', gitStamp.sha),
      ],
    );
  }

  Widget _buildEnvironmentSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GitStampDoubleText('Global user', gitStamp.gitConfigGlobalUser),
        _GitStampDoubleText('Local user', gitStamp.gitConfigUser),
        _GitStampDoubleText(
          'Framework',
          gitStamp.buildMachine.frameworkVersion,
        ),
        _GitStampDoubleText('Channel', gitStamp.buildMachine.channel),
        _GitStampDoubleText('Dart SDK', gitStamp.buildMachine.dartSdkVersion),
        _GitStampDoubleText('DevTools', gitStamp.buildMachine.devToolsVersion),
        _GitStampDoubleText(
            'Engine revision', gitStamp.buildMachine.engineRevision),
      ],
    );
  }

  Widget _buildRepositorySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GitStampDoubleText('App', gitStamp.appName),
        _GitStampDoubleText('Version', gitStamp.appVersionFull),
        _GitStampDoubleText('Created', gitStamp.repoCreationDate),
        _GitStampDoubleText(
          'Commits',
          gitStamp.isEncrypted ? 'ENCRYPTED' : gitStamp.commitCount.toString(),
        ),
        ...gitStamp.commitCountByAuthor.entries.sortedBy((e) => e.key).map(
              (entry) =>
                  _GitStampDoubleText(entry.key, '${entry.value} commits'),
            ),
      ],
    );
  }
}

class _GitStampBuildTypeBadge extends StatelessWidget {
  const _GitStampBuildTypeBadge({required this.gitStamp});

  final GitStampNode gitStamp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        gitStamp.toolBuildType.value.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}

class _GitStampActionChip extends StatelessWidget {
  const _GitStampActionChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ActionChip(
      onPressed: onPressed,
      avatar: Icon(
        icon,
        size: 17,
        color: colorScheme.onSecondaryContainer,
      ),
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: colorScheme.onSecondaryContainer,
      ),
      backgroundColor: colorScheme.secondaryContainer,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  }
}

class _GitStampOverviewSection extends StatelessWidget {
  const _GitStampOverviewSection({
    required this.icon,
    required this.title,
    required this.summary,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String summary;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          collapsedBackgroundColor: colorScheme.surfaceContainerLow,
          backgroundColor: colorScheme.surfaceContainerLow,
          leading: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 17,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          title: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          subtitle: Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          children: [
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                key: Key('overview_section_scroll_$title'),
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: IntrinsicWidth(child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GitStampTextSheet extends StatelessWidget {
  const _GitStampTextSheet({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 32,
      height: MediaQuery.sizeOf(context).height * 0.72,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: _GitStampScrollableText(
                  text: message.isEmpty ? 'No information available.' : message,
                  padding: const EdgeInsets.all(16),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    height: 1.55,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
                label: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GitStampScrollableText extends StatefulWidget {
  const _GitStampScrollableText({
    required this.text,
    required this.style,
    this.padding = EdgeInsets.zero,
  });

  final String text;
  final TextStyle style;
  final EdgeInsetsGeometry padding;

  @override
  State<_GitStampScrollableText> createState() =>
      _GitStampScrollableTextState();
}

class _GitStampScrollableTextState extends State<_GitStampScrollableText> {
  final _verticalController = ScrollController();
  final _horizontalController = ScrollController();

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _verticalController,
      thumbVisibility: true,
      interactive: true,
      child: SingleChildScrollView(
        controller: _verticalController,
        child: Scrollbar(
          controller: _horizontalController,
          thumbVisibility: true,
          interactive: true,
          notificationPredicate: (notification) =>
              notification.metrics.axis == Axis.horizontal,
          child: SingleChildScrollView(
            controller: _horizontalController,
            scrollDirection: Axis.horizontal,
            padding: widget.padding,
            child: SelectionArea(
              child: Text(
                widget.text,
                softWrap: false,
                style: widget.style,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
