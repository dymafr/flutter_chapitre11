import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/data/data.dart' as data;
import 'package:my_travel/models/activity_model.dart';
import 'package:my_travel/models/trip_model.dart';
import 'package:my_travel/views/city/city_view.dart';
import 'package:my_travel/views/city/widgets/activity_card.dart';
import 'package:my_travel/views/city/widgets/trip_overview.dart';

void configureView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> pumpCity(WidgetTester tester) async {
  configureView(tester);
  await tester.pumpWidget(
    MaterialApp(
      home: CityView(city: data.cities.first, addTrip: (Trip trip) {}),
    ),
  );
}

void main() {
  test('les quatre premières activités gardent leur prix explicite', () {
    final List<Activity> paris = data.cities.first.activities;

    expect(paris.take(4).map((Activity activity) => activity.id), <String?>[
      'a1',
      'a2',
      'a3',
      'a4',
    ]);
    expect(paris.take(4).map((Activity activity) => activity.price), <double>[
      12.0,
      0.0,
      0.0,
      0.0,
    ]);
  });

  testWidgets('le montant part de zéro et ignore un identifiant inconnu', (
    tester,
  ) async {
    await pumpCity(tester);
    final dynamic state = tester.state(find.byType(CityView));

    expect(state.amount, 0.0);
    state.toggleActivity('identifiant-inconnu');
    await tester.pump();

    expect(state.amount, 0.0);
    expect(find.text('0.0 €'), findsOneWidget);
  });

  testWidgets('les sélections gratuite et payante actualisent le montant', (
    tester,
  ) async {
    await pumpCity(tester);
    final dynamic state = tester.state(find.byType(CityView));
    final List<Activity> before = List<Activity>.of(
      data.cities.first.activities,
    );

    state.toggleActivity('a2');
    await tester.pump();
    expect(state.amount, 0.0);

    state.toggleActivity('a1');
    await tester.pump();
    expect(state.amount, 12.0);
    expect(find.text('12.0 €'), findsOneWidget);
    expect(data.cities.first.activities, before);
    expect(find.byType(ActivityCard), findsNWidgets(9));
  });

  testWidgets('TripOverview affiche le montant fourni par son parent', (
    tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TripOverview(
            cityName: 'Paris',
            setDate: () {},
            mytrip: Trip(activities: <String>[], city: 'Paris', date: null),
            amount: 27.5,
          ),
        ),
      ),
    );

    expect(find.text('27.5 €'), findsOneWidget);
  });
}
