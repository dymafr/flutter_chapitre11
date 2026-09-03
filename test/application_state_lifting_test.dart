import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/data/data.dart' as data;
import 'package:my_travel/main.dart';
import 'package:my_travel/models/activity_model.dart';
import 'package:my_travel/models/city_model.dart';
import 'package:my_travel/views/city/city_view.dart';
import 'package:my_travel/views/home/home_view.dart';
import 'package:my_travel/views/widgets/city_card.dart';

void configureView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  test('les trois villes regroupent leurs dix-sept activités', () {
    expect(data.cities.map((City city) => city.name), <String>[
      'Paris',
      'Lyon',
      'Nice',
    ]);
    expect(data.cities.map((City city) => city.activities.length), <int>[
      9,
      4,
      4,
    ]);
    expect(data.cities.expand((City city) => city.activities), hasLength(17));

    for (final City city in data.cities) {
      expect(
        city.activities.every(
          (Activity activity) => activity.city == city.name,
        ),
        isTrue,
      );
    }
  });

  test('les frontières des listes de villes et d’activités sont protégées', () {
    expect(
      () => data.cities.add(
        City(name: 'Test', image: 'test.jpg', activities: <Activity>[]),
      ),
      throwsUnsupportedError,
    );
    expect(
      () => data.cities.first.activities.add(
        Activity(name: 'Test', city: 'Paris', image: 'test.jpg', price: 0),
      ),
      throwsUnsupportedError,
    );
  });

  testWidgets('la racine transmet les villes à HomeView', (
    WidgetTester tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());

    expect(
      tester.widget<DymaTrip>(find.byType(DymaTrip)),
      isA<StatefulWidget>(),
    );
    final HomeView home = tester.widget<HomeView>(find.byType(HomeView));
    expect(identical(home.cities, data.cities), isTrue);
    expect(find.byType(CityCard), findsNWidgets(3));
  });

  testWidgets('la sauvegarde conserve la ville réellement ouverte', (
    WidgetTester tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    final dynamic appState = tester.state(find.byType(DymaTrip));
    final int initialLength = appState.trips.length as int;

    await tester.tap(
      find.descendant(
        of: find.byType(CityCard).at(1),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CityView), findsOneWidget);
    expect(find.text('Opéra'), findsOneWidget);
    expect(find.text('Place Bellecour'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.forward));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sauvegarder'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeView), findsOneWidget);
    expect(appState.trips, hasLength(initialLength + 1));
    expect(appState.trips.last.city, 'Lyon');
  });

  testWidgets('une annulation ne modifie pas la collection de la racine', (
    WidgetTester tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    final dynamic appState = tester.state(find.byType(DymaTrip));
    final int initialLength = appState.trips.length as int;

    await tester.tap(
      find.descendant(
        of: find.byType(CityCard).last,
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.forward));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.byType(CityView), findsOneWidget);
    expect(appState.trips, hasLength(initialLength));
  });
}
