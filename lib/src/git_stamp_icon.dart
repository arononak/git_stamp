// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

import 'package:flutter/material.dart';

import 'git_stamp_node.dart';

/// The [GitStampIcon] class used in the application when we want to display an
/// icon with basic build information.
///
/// Such as:
///
///  * [GitStampNode.appVersionFull],
///  * [GitStampNode.buildDateTime],
///  * [GitStampNode.buildBranch],
///  * [GitStampNode.sha].
class GitStampIcon extends StatefulWidget {
  /// The [GitStampNode] class contains information provided during generation.
  final GitStampNode gitStamp;

  const GitStampIcon({super.key, required this.gitStamp});

  @override
  State<GitStampIcon> createState() => _GitStampIconState();
}

class _GitStampIconState extends State<GitStampIcon> {
  OverlayEntry? _overlayEntry;
  final _buttonKey = GlobalKey();

  @override
  void dispose() {
    _hideTooltip();
    super.dispose();
  }

  void _hideTooltip() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _toggleTooltip() {
    if (_overlayEntry != null) {
      _hideTooltip();
      return;
    }

    final buttonContext = _buttonKey.currentContext;
    if (buttonContext?.findRenderObject() is! RenderBox) return;
    final overlay = Overlay.of(context);

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) {
        final overlayRenderObject = overlay.context.findRenderObject();
        final buttonRenderObject =
            _buttonKey.currentContext?.findRenderObject();
        if (overlayRenderObject is! RenderBox ||
            buttonRenderObject is! RenderBox) {
          return const SizedBox.shrink();
        }

        final screen = overlayRenderObject.size;
        final position = buttonRenderObject.localToGlobal(
          Offset.zero,
          ancestor: overlayRenderObject,
        );
        final size = buttonRenderObject.size;
        final tooltipWidth = screen.width < 260
            ? (screen.width - 24).clamp(0.0, 240.0).toDouble()
            : 240.0;
        final maxLeft =
            (screen.width - tooltipWidth - 12).clamp(0.0, screen.width);
        final minLeft = 12.0.clamp(0.0, maxLeft);
        final left = ((screen.width - tooltipWidth) / 2)
            .clamp(minLeft, maxLeft)
            .toDouble();
        final maxTooltipHeight = (screen.height - 24).clamp(0.0, 160.0);
        final maxTop =
            (screen.height - maxTooltipHeight - 12).clamp(0.0, screen.height);
        final minTop = 12.0.clamp(0.0, maxTop);
        final belowTop = position.dy + size.height + 8;
        final top = (belowTop + maxTooltipHeight <= screen.height - minTop
                ? belowTop
                : position.dy - maxTooltipHeight - 8)
            .clamp(minTop, maxTop)
            .toDouble();
        final colorScheme = Theme.of(overlayContext).colorScheme;

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _hideTooltip,
              ),
            ),
            Positioned(
              left: left,
              top: top,
              width: tooltipWidth,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxTooltipHeight),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    key: const Key('git_stamp_info_tooltip'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colorScheme.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 18,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _tooltipRow(
                            'VERSION',
                            widget.gitStamp.appVersionFull,
                            colorScheme,
                          ),
                          _tooltipRow(
                            'DATE',
                            widget.gitStamp.buildDateTime,
                            colorScheme,
                          ),
                          _tooltipRow(
                            'BRANCH',
                            widget.gitStamp.buildBranch,
                            colorScheme,
                          ),
                          _tooltipRow(
                            'SHA',
                            widget.gitStamp.sha,
                            colorScheme,
                            mono: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(_overlayEntry!);
  }

  Widget _tooltipRow(
    String label,
    String value,
    ColorScheme colorScheme, {
    bool mono = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Text(
              label,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty
                  ? '—'
                  : mono
                      ? _groupHash(value)
                      : value,
              softWrap: true,
              style: TextStyle(
                fontFamily: mono ? 'monospace' : null,
                fontSize: mono ? 10 : 11,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _groupHash(String value) {
    if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(value)) return value;

    return RegExp(r'.{1,4}')
        .allMatches(value)
        .map((match) => match[0]!)
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return IconButton(
      key: _buttonKey,
      onPressed: _toggleTooltip,
      color: colorScheme.onSurfaceVariant,
      icon: const Icon(
        Icons.developer_board_outlined,
        size: 19,
        semanticLabel: 'Build information',
      ),
    );
  }
}
