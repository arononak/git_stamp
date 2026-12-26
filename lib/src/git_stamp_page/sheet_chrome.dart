// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

part of '../git_stamp_page.dart';

extension _String on String {
  String get asOnlyDate {
    final parsed = DateTime.tryParse(this);
    if (parsed == null) {
      return length >= 10 ? substring(0, 10) : this;
    }
    final date = parsed;

    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

Future<void> _showModal({
  required BuildContext context,
  bool isScrollControlled = false,
  required Widget child,
}) async {
  showModalBottomSheet(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    constraints: BoxConstraints(
      maxHeight: isScrollControlled
          ? MediaQuery.sizeOf(context).height * 0.92
          : MediaQuery.sizeOf(context).height * 0.82,
    ),
    builder: (BuildContext context) {
      final colorScheme = Theme.of(context).colorScheme;
      final screen = MediaQuery.sizeOf(context);
      final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
      final availableHeight = (screen.height - keyboardInset - 16)
          .clamp(0.0, screen.height * (isScrollControlled ? 0.92 : 0.82))
          .toDouble();
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: availableHeight),
          child: Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: _GitStampSheetMotion(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Flexible(child: child),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _GitStampSheetMotion extends StatefulWidget {
  const _GitStampSheetMotion({required this.child});

  final Widget child;

  @override
  State<_GitStampSheetMotion> createState() => _GitStampSheetMotionState();
}

class _GitStampSheetMotionState extends State<_GitStampSheetMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  var _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;

    _hasStarted = true;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final progress = Curves.easeOutCubic.transform(_controller.value);
        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _GitStampSheetParticlePainter(
                    progress: _controller.value,
                    primary: colorScheme.primary,
                    secondary: colorScheme.tertiary,
                    outline: colorScheme.outlineVariant,
                  ),
                ),
              ),
            ),
            Opacity(
              opacity: progress,
              child: Transform.translate(
                offset: Offset(0, (1 - progress) * 10),
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GitStampSheetParticlePainter extends CustomPainter {
  const _GitStampSheetParticlePainter({
    required this.progress,
    required this.primary,
    required this.secondary,
    required this.outline,
  });

  final double progress;
  final Color primary;
  final Color secondary;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final easedProgress = Curves.easeOutCubic.transform(progress);
    final particleAlpha = (1 - easedProgress) * 0.8;
    if (particleAlpha > 0) {
      const particleCount = 18;
      final origin = Offset(size.width / 2, 18);
      final spread = 8 + easedProgress * 40;

      for (var index = 0; index < particleCount; index++) {
        final angle = math.pi * 2 * index / particleCount;
        final position = Offset(
          origin.dx + math.cos(angle) * spread,
          origin.dy + math.sin(angle) * spread * 0.45,
        );
        final color = index.isEven ? primary : secondary;
        final paint = Paint()
          ..color = color.withValues(alpha: particleAlpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
        canvas.drawCircle(position, 1 + (1 - easedProgress) * 1.4, paint);

        if (index % 4 == 0) {
          final sparkle = Paint()
            ..color = color.withValues(alpha: particleAlpha * 0.75)
            ..strokeWidth = 1
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(
            position.translate(-3, 0),
            position.translate(3, 0),
            sparkle,
          );
          canvas.drawLine(
            position.translate(0, -3),
            position.translate(0, 3),
            sparkle,
          );
        }
      }
    }

    final borderRect = Rect.fromLTWH(
      0.5,
      0.5,
      size.width - 1,
      size.height - 1,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(borderRect, const Radius.circular(24)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = outline.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_GitStampSheetParticlePainter oldDelegate) =>
      progress != oldDelegate.progress ||
      primary != oldDelegate.primary ||
      secondary != oldDelegate.secondary ||
      outline != oldDelegate.outline;
}

void _showDialog({
  required BuildContext context,
  required String titleFirst,
  required String titleSecond,
  required Widget child,
}) {
  showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      final colorScheme = Theme.of(context).colorScheme;
      final screen = MediaQuery.sizeOf(context);

      return Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 720,
            maxHeight: screen.height * 0.78,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            titleFirst,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          if (titleSecond.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              height: 26,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                titleSecond,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void _copyToClipboard(BuildContext context, String text) {
  Clipboard.setData(ClipboardData(text: text));
  _showSnackbar(
    context: context,
    message: 'Copied to clipboard!',
    isSuccess: true,
  );
}
