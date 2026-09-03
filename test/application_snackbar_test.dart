import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/models/activity_model.dart';
import 'package:my_travel/views/city/widgets/trip_activity_list.dart';

void main() {
  final Activity museum = Activity(
    name: 'Le Louvre',
    city: 'Paris',
    id: 'a1',
    image: 'assets/images/activities/louvre.jpg',
    price: 12,
  );
  final Activity park = Activity(
    name: 'Les buttes Chaumont',
    city: 'Paris',
    id: 'a2',
    image: 'assets/images/activities/chaumont.jpg',
    price: 0,
  );

  Future<void> pumpList(
    WidgetTester tester,
    List<Activity> activities,
    ValueChanged<String> onDelete,
  ) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TripActivityList(activities: activities, onDelete: onDelete),
        ),
      ),
    );
  }

  testWidgets('la suppression transmet l’identifiant et affiche le message', (
    WidgetTester tester,
  ) async {
    String? deletedId;
    await pumpList(tester, <Activity>[museum], (String id) {
      deletedId = id;
    });

    await tester.tap(find.byTooltip('Retirer Le Louvre du voyage'));
    await tester.pump();

    expect(deletedId, 'a1');
    expect(find.text('Activité supprimée : Le Louvre'), findsOneWidget);
    final SnackBar snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    final ColorScheme colors = Theme.of(
      tester.element(find.byType(TripActivityList)),
    ).colorScheme;
    final Text content = snackBar.content as Text;
    expect(snackBar.duration, const Duration(seconds: 1));
    expect(snackBar.action, isNull);
    expect(snackBar.persist, isFalse);
    expect(snackBar.backgroundColor, colors.errorContainer);
    expect(content.style?.color, colors.onErrorContainer);
  });

  testWidgets('une suppression rapprochée remplace le message courant', (
    WidgetTester tester,
  ) async {
    await pumpList(tester, <Activity>[museum, park], (_) {});

    await tester.tap(find.byTooltip('Retirer Le Louvre du voyage'));
    await tester.pump();
    expect(find.text('Activité supprimée : Le Louvre'), findsOneWidget);

    await tester.tap(find.byTooltip('Retirer Les buttes Chaumont du voyage'));
    await tester.pump();

    expect(find.text('Activité supprimée : Le Louvre'), findsNothing);
    expect(
      find.text('Activité supprimée : Les buttes Chaumont'),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
