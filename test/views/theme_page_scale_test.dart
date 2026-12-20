import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:fl_clash/views/theme_page_scale.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(TestProfiles.new)],
    );
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(1400, 2400);
  });

  tearDown(() => container.dispose());

  Future<void> pumpThemeView(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ThemeView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  ThemeProps readTheme() => container.read(themeSettingProvider);

  group('page scale', () {
    testWidgets('updates and resets custom page scale', (tester) async {
      container
          .read(themeSettingProvider.notifier)
          .update((state) => state.copyWith(pageScale: 0.85));

      await pumpThemeView(tester);

      final pageScaleItem = find.byType(ThemePageScaleItem);
      await tester.scrollUntilVisible(
        pageScaleItem,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: pageScaleItem, matching: find.text('85%')),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(of: pageScaleItem, matching: find.byTooltip('Reset')),
      );
      await tester.pumpAndSettle();

      expect(readTheme().pageScale, defaultPageScale);
      expect(
        find.descendant(of: pageScaleItem, matching: find.text('100%')),
        findsOneWidget,
      );
    });
  });
}
