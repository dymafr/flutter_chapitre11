import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/models/trip_model.dart';
import 'package:my_travel/views/trips/trips_view.dart';
import 'package:my_travel/views/trips/widgets/trip_list.dart';

void main() {
  testWidgets('TripList affiche un état vide explicite', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TripList(trips: <Trip>[])));

    expect(find.text('Aucun voyage enregistré.'), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('TripList affiche la ville et formate la date présente', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TripList(
            trips: <Trip>[
              Trip(
                city: 'Paris',
                activities: <String>[],
                date: DateTime(2026, 9, 3),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Paris'), findsOneWidget);
    expect(find.text('3/9/2026'), findsOneWidget);
    expect(find.byIcon(Icons.info), findsOneWidget);
  });

  testWidgets("TripList n'affiche aucun sous-titre sans date", (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TripList(
            trips: <Trip>[Trip(city: 'Lyon', activities: <String>[])],
          ),
        ),
      ),
    );

    final ListTile tile = tester.widget<ListTile>(find.byType(ListTile));
    expect(tile.subtitle, isNull);
  });

  test('TripsView protège la collection reçue contre les mutations', () {
    final TripsView view = TripsView(
      trips: <Trip>[Trip(city: 'Nice', activities: <String>[])],
    );

    expect(
      () => view.trips.add(Trip(city: 'Paris', activities: <String>[])),
      throwsUnsupportedError,
    );
  });
}
