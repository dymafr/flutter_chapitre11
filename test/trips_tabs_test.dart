import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/models/trip_model.dart';
import 'package:my_travel/views/trips/trips_view.dart';
import 'package:my_travel/views/trips/widgets/trip_list.dart';

Trip trip(String city, DateTime? date) {
  return Trip(city: city, activities: <String>[], date: date);
}

void main() {
  final DateTime reference = DateTime.utc(2026, 9, 3, 12);

  test(
    'le partitionnement est exhaustif à la frontière et avec une date nulle',
    () {
      final TripGroups groups = partitionTrips(<Trip>[
        trip('Avant', reference.subtract(const Duration(microseconds: 1))),
        trip('Égale', reference),
        trip('Après', reference.add(const Duration(microseconds: 1))),
        trip('Sans date', null),
      ], reference);

      expect(groups.past.map((Trip item) => item.city), <String>['Avant']);
      expect(groups.upcoming.map((Trip item) => item.city), <String>[
        'Égale',
        'Après',
        'Sans date',
      ]);
      expect(groups.past.length + groups.upcoming.length, 4);
      expect(() => groups.past.clear(), throwsUnsupportedError);
      expect(
        () => groups.upcoming.add(trip('Rome', reference)),
        throwsUnsupportedError,
      );
    },
  );

  testWidgets('la barre et la vue partagent exactement deux index', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: TripsView(trips: <Trip>[])));

    final TabController controller = DefaultTabController.of(
      tester.element(find.byType(TabBar)),
    );
    final TabBar bar = tester.widget<TabBar>(find.byType(TabBar));
    final TabBarView view = tester.widget<TabBarView>(find.byType(TabBarView));

    expect(controller.length, 2);
    expect(bar.tabs, hasLength(2));
    expect(view.children, hasLength(2));
    expect(find.byType(TripList), findsOneWidget);
    expect(find.text('À venir'), findsOneWidget);
    expect(find.text('Passés'), findsOneWidget);
  });

  testWidgets('chaque onglet affiche le groupe de voyages de même index', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TripsView(
          trips: <Trip>[
            trip('Futur', DateTime(2100)),
            trip('Passé', DateTime(2000)),
            trip('Sans date', null),
          ],
        ),
      ),
    );

    expect(find.text('Futur'), findsOneWidget);
    expect(find.text('Sans date'), findsOneWidget);
    expect(find.text('Passé'), findsNothing);

    await tester.tap(find.text('Passés'));
    await tester.pumpAndSettle();

    expect(find.text('Passé'), findsOneWidget);
    expect(find.text('Futur'), findsNothing);
    expect(find.text('Sans date'), findsNothing);
  });

  testWidgets('le glissement change de page sans rendre la barre défilante', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: TripsView(trips: <Trip>[])));
    final TabController controller = DefaultTabController.of(
      tester.element(find.byType(TabBar)),
    );
    final TabBar bar = tester.widget<TabBar>(find.byType(TabBar));

    expect(bar.isScrollable, isFalse);
    await tester.drag(find.byType(TabBarView), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(controller.index, 1);
  });
}
