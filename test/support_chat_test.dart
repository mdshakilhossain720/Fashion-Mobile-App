import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nova_fashion/app/app.dart';
import 'package:nova_fashion/app/router/app_router.dart';
import 'package:nova_fashion/core/providers/shared_prefs_provider.dart';
import 'package:nova_fashion/features/support/support_chat_provider.dart';
import 'package:nova_fashion/features/support/widgets/chat_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  for (final (mode, width) in [
    ('light', 390.0),
    ('dark', 390.0),
    ('dark', 320.0),
  ]) {
    testWidgets('support chat ($mode, ${width.toInt()}px)', (tester) async {
      final onError = FlutterError.onError;
      FlutterError.onError = (d) {
        if ('${d.exception}'.contains('GoogleFonts')) return;
        if ('${d.exception}'.contains('overflowed')) {
          debugPrint(d.toString().split('\n').take(30).join('\n'));
        }
        onError?.call(d);
      };
      addTearDown(() => FlutterError.onError = onError);

      tester.view.physicalSize = Size(width * 3, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({PrefKeys.themeMode: mode});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const NovaApp()),
      );
      Future<void> settle([int frames = 40]) async {
        for (var i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      container.read(routerProvider).go('/support');
      await settle();

      expect(find.text('Shop Assistant'), findsOneWidget);
      expect(find.text('Hi! How can I help you today?'), findsOneWidget);
      expect(find.byType(SuggestionChip), findsNWidgets(6));

      await tester.tap(find.text('Find Products Under ৳1,000'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(TypingIndicator), findsOneWidget);
      await settle();
      expect(find.byType(TypingIndicator), findsNothing);
      expect(find.byType(ChatProductStrip), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Where is my order?');
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await settle();
      expect(find.text('Where is my order?'), findsOneWidget);
      expect(find.byType(ChatOrderCard), findsOneWidget);
      expect(container.read(supportChatProvider).messages, hasLength(4));

      // Follow-up chip on the latest reply.
      await tester.ensureVisible(find.byType(SuggestionChip).last);
      await tester.pump();
      await tester.tap(find.byType(SuggestionChip).last);
      await settle();
      expect(container.read(supportChatProvider).messages, hasLength(6));

      await tester.tap(find.byTooltip('More options'));
      await settle(10);
      await tester.tap(find.text('Clear Chat'));
      await settle(10);
      await tester.tap(find.text('Clear'));
      await settle();
      expect(find.text('Hi! How can I help you today?'), findsOneWidget);

      await tester.tap(find.byTooltip('More options'));
      await settle(10);
      await tester.tap(find.text('Help'));
      await settle(10);
      expect(find.text('Need more help?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
