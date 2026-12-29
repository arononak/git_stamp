// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_page.dart';

class _GitStampStatisticsSheet extends StatelessWidget {
  const _GitStampStatisticsSheet({required this.gitStamp});

  final GitStampNode gitStamp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final entries = gitStamp.commitCountByAuthor.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final colors = _statisticsPalette(colorScheme);

    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 32,
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Commit statistics',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${gitStamp.commitCount} commits',
                    style: TextStyle(
                      color: colorScheme.onSecondaryContainer,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${entries.length} authors in this repository',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            if (entries.isEmpty) ...[
              const SizedBox(height: 28),
              Icon(
                Icons.pie_chart_outline_rounded,
                size: 42,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              const Center(child: Text('No commit statistics available')),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                'Commits by author',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Center(
                child: _GitStampCommitChart(
                  entries: entries,
                  commitCount: gitStamp.commitCount,
                ),
              ),
              const SizedBox(height: 12),
              Divider(color: colorScheme.outlineVariant),
              const SizedBox(height: 4),
              const SizedBox(height: 12),
              _GitStampChartCard(
                title: 'Commit activity',
                subtitle: 'Full repository history',
                child:
                    _GitStampMonthlyBarChart(commitList: gitStamp.commitList),
              ),
              const SizedBox(height: 12),
              _GitStampChartCard(
                title: 'Commit growth',
                subtitle: 'Cumulative commits across full history',
                child: _GitStampCumulativeLineChart(
                    commitList: gitStamp.commitList),
              ),
              const SizedBox(height: 12),
              _GitStampChartCard(
                title: 'Commits by weekday',
                subtitle: 'All recorded commits',
                child:
                    _GitStampWeekdayBarChart(commitList: gitStamp.commitList),
              ),
              const SizedBox(height: 16),
              ...entries.indexed.map((entry) {
                final index = entry.$1;
                final author = entry.$2;
                final percent = gitStamp.commitCount == 0
                    ? 0.0
                    : author.value * 100 / gitStamp.commitCount;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors[index % colors.length],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Text(
                            author.key,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${author.value} · ${percent.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

List<Color> _statisticsPalette(ColorScheme colorScheme) => [
      colorScheme.primary,
      colorScheme.tertiary,
      colorScheme.secondary,
      colorScheme.error,
      colorScheme.onSurfaceVariant,
      colorScheme.primaryContainer,
      colorScheme.tertiaryContainer,
    ];

class _GitStampCommitChart extends StatelessWidget {
  final List<MapEntry<String, int>> entries;
  final int commitCount;

  const _GitStampCommitChart({
    required this.entries,
    required this.commitCount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _statisticsPalette(Theme.of(context).colorScheme);
    return SizedBox(
      width: 190,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 52,
              sections: entries.indexed.map((entry) {
                return PieChartSectionData(
                  value: entry.$2.value.toDouble(),
                  title: '',
                  color: colors[entry.$1 % colors.length],
                  radius: 22,
                );
              }).toList(),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$commitCount',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                'commits',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GitStampChartCard extends StatelessWidget {
  const _GitStampChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

List<DateTime> _commitDates(List<Commit> commits) {
  final dates = commits
      .map((commit) => DateTime.tryParse(commit.date))
      .whereType<DateTime>()
      .toList()
    ..sort();
  return dates;
}

class _GitStampMonthlyBarChart extends StatefulWidget {
  const _GitStampMonthlyBarChart({required this.commitList});

  final List<Commit> commitList;

  @override
  State<_GitStampMonthlyBarChart> createState() =>
      _GitStampMonthlyBarChartState();
}

class _GitStampMonthlyBarChartState extends State<_GitStampMonthlyBarChart> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dates = _commitDates(widget.commitList);
    if (dates.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('No dated commits')),
      );
    }

    final start = dates.first;
    final end = dates.last;
    final monthCount =
        (end.year - start.year) * 12 + end.month - start.month + 1;
    final months = List.generate(
      monthCount,
      (index) => DateTime(start.year, start.month + index, 1),
    );
    final counts = [
      for (final month in months)
        dates
            .where(
                (date) => date.year == month.year && date.month == month.month)
            .length,
    ];
    final maxCount =
        counts.isEmpty ? 1 : counts.reduce((a, b) => a > b ? a : b);
    final colorScheme = Theme.of(context).colorScheme;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.hasClients) {
        _controller.jumpTo(_controller.position.maxScrollExtent);
      }
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        final chartWidth = math.max(constraints.maxWidth, months.length * 40.0);
        return SizedBox(
          height: 180,
          child: SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: chartWidth,
              child: BarChart(
                BarChartData(
                  maxY: (maxCount + 1).toDouble(),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: (maxCount / 4).clamp(1, 100).toDouble(),
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: colorScheme.outlineVariant,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) => Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= months.length) {
                            return const SizedBox.shrink();
                          }
                          final labelInterval = months.length > 24 ? 6 : 2;
                          if (index % labelInterval != 0 &&
                              index != months.length - 1) {
                            return const SizedBox.shrink();
                          }
                          final month = months[index];
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${month.month.toString().padLeft(2, '0')}/${month.year.toString().substring(2)}',
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 9,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(enabled: false),
                  barGroups: counts.indexed
                      .map(
                        (entry) => BarChartGroupData(
                          x: entry.$1,
                          barRods: [
                            BarChartRodData(
                              toY: entry.$2.toDouble(),
                              width: 10,
                              borderRadius: BorderRadius.circular(3),
                              color: colorScheme.primary,
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GitStampCumulativeLineChart extends StatefulWidget {
  const _GitStampCumulativeLineChart({required this.commitList});

  final List<Commit> commitList;

  @override
  State<_GitStampCumulativeLineChart> createState() =>
      _GitStampCumulativeLineChartState();
}

class _GitStampCumulativeLineChartState
    extends State<_GitStampCumulativeLineChart> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dates = _commitDates(widget.commitList);
    final colorScheme = Theme.of(context).colorScheme;

    if (dates.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('No dated commits')),
      );
    }

    final start = dates.first;
    final end = dates.last;
    final monthCount =
        (end.year - start.year) * 12 + end.month - start.month + 1;
    final months = List.generate(
      monthCount,
      (index) => DateTime(start.year, start.month + index, 1),
    );
    final spots = <FlSpot>[];
    for (var index = 0; index < months.length; index++) {
      final month = months[index];
      final cumulative = dates
          .where((date) =>
              date.year < month.year ||
              (date.year == month.year && date.month <= month.month))
          .length;
      spots.add(FlSpot(index.toDouble(), cumulative.toDouble()));
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.hasClients) {
        _controller.jumpTo(_controller.position.maxScrollExtent);
      }
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        final chartWidth = math.max(constraints.maxWidth, months.length * 40.0);
        return SizedBox(
          height: 180,
          child: SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: chartWidth,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: colorScheme.outlineVariant,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) => Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= months.length) {
                            return const SizedBox.shrink();
                          }
                          final labelInterval = months.length > 24 ? 6 : 2;
                          if (index % labelInterval != 0 &&
                              index != months.length - 1) {
                            return const SizedBox.shrink();
                          }
                          final month = months[index];
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${month.month.toString().padLeft(2, '0')}/${month.year.toString().substring(2)}',
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 9,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(enabled: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      barWidth: 3,
                      color: colorScheme.tertiary,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: colorScheme.tertiary.withAlpha(38),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GitStampWeekdayBarChart extends StatelessWidget {
  const _GitStampWeekdayBarChart({required this.commitList});

  final List<Commit> commitList;

  @override
  Widget build(BuildContext context) {
    final counts = List<int>.filled(7, 0);
    for (final date in _commitDates(commitList)) {
      counts[date.weekday - 1]++;
    }
    final maxCount =
        counts.isEmpty ? 1 : counts.reduce((a, b) => a > b ? a : b);
    final colorScheme = Theme.of(context).colorScheme;
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          maxY: (maxCount + 1).toDouble(),
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: colorScheme.outlineVariant,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 9,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= labels.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      labels[index],
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 9,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(enabled: false),
          barGroups: counts.indexed
              .map(
                (entry) => BarChartGroupData(
                  x: entry.$1,
                  barRods: [
                    BarChartRodData(
                      toY: entry.$2.toDouble(),
                      width: 14,
                      borderRadius: BorderRadius.circular(4),
                      color: colorScheme.secondary,
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _GitStampRepoFiles extends StatelessWidget {
  const _GitStampRepoFiles({required this.gitStamp});

  final GitStampNode gitStamp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GitStampLabel(
            first: 'Repository files',
            second: !gitStamp.isEncrypted
                ? gitStamp.observedFilesCount.toString()
                : 'ENCRYPTED',
          ),
          const SizedBox(height: 12),
          if (!gitStamp.isEncrypted)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: _GitStampScrollableText(
                  text: gitStamp.observedFiles,
                  padding: const EdgeInsets.all(14),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GitStampRepoTags extends StatelessWidget {
  const _GitStampRepoTags({required this.gitStamp});

  final GitStampNode gitStamp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GitStampLabel(
            first: 'Repository tags',
            second: !gitStamp.isEncrypted
                ? gitStamp.tagListCount.toString()
                : 'ENCRYPTED',
          ),
          const SizedBox(height: 12),
          if (!gitStamp.isEncrypted)
            Expanded(
              child: ListView.separated(
                itemCount: gitStamp.tagList.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final tag = gitStamp.tagList[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.sell_outlined,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            tag.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          tag.date,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _GitStampRepoReflog extends StatelessWidget {
  const _GitStampRepoReflog({required this.gitStamp});

  final GitStampNode gitStamp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GitStampLabel(first: 'Repository reflog'),
          const SizedBox(height: 12),
          if (!gitStamp.isEncrypted)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: _GitStampScrollableText(
                  text: gitStamp.gitReflog,
                  padding: const EdgeInsets.all(14),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GitStampRepoBranches extends StatelessWidget {
  const _GitStampRepoBranches({required this.gitStamp});

  final GitStampNode gitStamp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GitStampLabel(
            first: 'Repository branches',
            second: !gitStamp.isEncrypted
                ? gitStamp.branchListCount.toString()
                : 'ENCRYPTED',
          ),
          const SizedBox(height: 12),
          if (!gitStamp.isEncrypted)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: gitStamp.branchList.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 12),
                  itemBuilder: (context, index) => Row(
                    children: [
                      Icon(
                        Icons.call_split,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          gitStamp.branchList[index],
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GitStampFilterList extends StatelessWidget {
  final GitStampNode gitStamp;
  final String? selectedUser;
  final void Function(String? commiter) onFilterPressed;

  const _GitStampFilterList({
    required this.gitStamp,
    required this.selectedUser,
    required this.onFilterPressed,
  });

  @override
  Widget build(BuildContext context) {
    final commitCount = gitStamp.commitCountByAuthor;

    final users = <String?>[null, ...gitStamp.commitAuthors];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'Filter by author',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: users.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final user = users[index];
                final count = commitCount[user];
                final isSelected = user == selectedUser;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: isSelected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(
                      user != null ? Icons.person_outline : Icons.close,
                    ),
                  ),
                  title: Text(user ?? 'All authors', style: _textBold),
                  subtitle: count == null ? null : Text('$count commits'),
                  trailing: isSelected ? const Icon(Icons.check_circle) : null,
                  onTap: () => onFilterPressed(user),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GitStampMoreTile extends StatelessWidget {
  const _GitStampMoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: ListTile(
        minVerticalPadding: 12,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: colorScheme.onPrimaryContainer),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }
}

class _GitStampMore extends StatelessWidget {
  const _GitStampMore();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              'More',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          _GitStampMoreTile(
            icon: Icons.lightbulb_outline,
            title: 'Share an idea',
            subtitle: 'Send feedback to the GitStamp author.',
            onTap: () => _openEmail(email: 'arononak@gmail.com'),
          ),
          _GitStampMoreTile(
            icon: Icons.star_outline,
            title: 'Love GitStamp?',
            subtitle: 'Open the project on GitHub.',
            onTap: () => _openProjectHomepage(),
          ),
          _GitStampMoreTile(
            icon: Icons.volunteer_activism_outlined,
            title: 'Become a contributor',
            subtitle: 'Create a pull request and join the contributors.',
            onLongPress: () => _openProjectHomepage(),
          ),
          const SizedBox(height: 4),
          Text(
            'GitStamp · aroncode.com',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _GitStampLabel extends StatelessWidget {
  final String first;
  final String? second;

  const _GitStampLabel({required this.first, this.second});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(first, style: TextStyle(fontSize: 20)),
        if (second != null) ...[
          SizedBox(width: 8.0),
          _GitStampTextLabel(text: second!),
        ],
      ],
    );
  }
}
