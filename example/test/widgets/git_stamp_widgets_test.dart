import 'package:example/git_stamp/git_stamp.dart' show GitStamp;
import 'package:example/main.dart' show MainPage;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:git_stamp/git_stamp.dart';

void main() {
  testWidgets('build information tooltip is centered and groups its hash', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            actions: [GitStampIcon(gitStamp: _TooltipTestNode())],
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.developer_board_outlined));
    await tester.pumpAndSettle();

    final tooltip = find.byKey(const Key('git_stamp_info_tooltip'));
    expect(tooltip, findsOneWidget);
    expect(tester.getRect(tooltip).center.dx, closeTo(400, 0.5));
    expect(
      find.text('0123 4567 89ab cdef 0123 4567 89ab cdef 0123 4567'),
      findsOneWidget,
    );
    expect(find.byTooltip('Build information'), findsNothing);
  });

  testWidgets('repository overview scrolls on a compact screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: GitStampPage(
          gitStamp: _TooltipTestNode(),
          gitStampVersion: '5.10.1',
        ),
      ),
    );

    await tester.tap(find.byTooltip('Repository overview'));
    await tester.pumpAndSettle();

    expect(find.text('Repository overview'), findsOneWidget);
    await tester.ensureVisible(find.text('Build').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Build').first);
    await tester.pumpAndSettle();

    final section = find.byKey(const Key('overview_section_scroll_Build'));
    final scrollable = find.descendant(
      of: section,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.right,
      ),
    );
    expect(
      tester.state<ScrollableState>(scrollable.first).position.maxScrollExtent,
      greaterThan(0),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('example landing page shows commits and scrolls on mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MainPage(
          themeMode: ThemeMode.system,
          onThemeModeChanged: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.explore_outlined), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('${GitStamp.commitCount} commits'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

class _TooltipTestNode extends GitStampNode {
  @override
  String get toolVersion => '5.10.1';

  @override
  BuildType get toolBuildType => BuildType.full;

  @override
  String get appVersion => '1.2.3';

  @override
  String get appBuild => '42';

  @override
  String get buildDateTime => '2026-12-26';

  @override
  String get buildBranch => 'main';

  @override
  String get sha => '0123456789abcdef0123456789abcdef01234567';
}
