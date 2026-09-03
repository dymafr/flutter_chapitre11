import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/views/lifecycle/application_lifecycle.dart';
import 'package:my_travel/views/lifecycle/widgets_binding_observer.dart';

Future<void> sendLifecycle(WidgetTester tester, AppLifecycleState state) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.lifecycle.name,
    const StringCodec().encodeMessage('AppLifecycleState.${state.name}'),
    (_) {},
  );
  await tester.pump();
}

Future<void> normalizeToResumed(WidgetTester tester) async {
  await sendLifecycle(tester, AppLifecycleState.resumed);
}

void main() {
  test('AppLifecycleState expose exactement les cinq états', () {
    expect(
      AppLifecycleState.values.map((state) => state.name).toList(),
      <String>['detached', 'resumed', 'inactive', 'hidden', 'paused'],
    );
  });

  testWidgets('le binding synthétise hidden dans les deux sens', (
    tester,
  ) async {
    await normalizeToResumed(tester);
    final journal = LifecycleJournal();
    final observed = <AppLifecycleState>[];

    await tester.pumpWidget(
      MaterialApp(
        home: LifecycleScreen(journal: journal, onObserved: observed.add),
      ),
    );

    await sendLifecycle(tester, AppLifecycleState.inactive);
    await sendLifecycle(tester, AppLifecycleState.paused);
    expect(observed, <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);

    observed.clear();
    await sendLifecycle(tester, AppLifecycleState.resumed);
    expect(observed, <AppLifecycleState>[
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
  });

  testWidgets('detached est observé après la perte de la vue hôte', (
    tester,
  ) async {
    await normalizeToResumed(tester);
    final journal = LifecycleJournal();
    await tester.pumpWidget(
      MaterialApp(home: LifecycleScreen(journal: journal)),
    );

    await sendLifecycle(tester, AppLifecycleState.paused);
    journal.clear();
    await sendLifecycle(tester, AppLifecycleState.detached);

    expect(journal.states, <AppLifecycleState>[AppLifecycleState.detached]);
    expect(journal.states.single.name, 'detached');
  });

  testWidgets('le journal reproduit les quatre lignes de la figure', (
    tester,
  ) async {
    final journal = LifecycleJournal()
      ..record(AppLifecycleState.inactive)
      ..record(AppLifecycleState.paused)
      ..record(AppLifecycleState.inactive)
      ..record(AppLifecycleState.resumed);

    await tester.pumpWidget(
      MaterialApp(
        home: LifecycleScreen(journal: journal, listenToBinding: false),
      ),
    );

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.data)
        .whereType<String>()
        .where((text) => text.startsWith('AppLifecycleState.'))
        .toList();
    expect(texts, <String>[
      'AppLifecycleState.inactive',
      'AppLifecycleState.paused',
      'AppLifecycleState.inactive',
      'AppLifecycleState.resumed',
    ]);
  });

  testWidgets('AppLifecycleListener cesse les rappels après dispose', (
    tester,
  ) async {
    await normalizeToResumed(tester);
    var callbacks = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: LifecycleScreen(
          journal: LifecycleJournal(),
          onObserved: (_) => callbacks += 1,
        ),
      ),
    );

    await sendLifecycle(tester, AppLifecycleState.inactive);
    expect(callbacks, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    final before = callbacks;
    await sendLifecycle(tester, AppLifecycleState.resumed);
    expect(callbacks, before);
  });

  testWidgets('WidgetsBindingObserver cesse les rappels après retrait', (
    tester,
  ) async {
    await normalizeToResumed(tester);
    var callbacks = 0;
    await tester.pumpWidget(
      MaterialApp(home: ObserverScreen(onObserved: (_) => callbacks += 1)),
    );

    await sendLifecycle(tester, AppLifecycleState.inactive);
    expect(callbacks, 1);
    expect(find.text('AppLifecycleState.inactive'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    final before = callbacks;
    await sendLifecycle(tester, AppLifecycleState.resumed);
    expect(callbacks, before);
  });
}
