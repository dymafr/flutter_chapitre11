import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/data/data.dart' as data;
import 'package:my_travel/main.dart';
import 'package:my_travel/models/city_model.dart';
import 'package:my_travel/views/404/not_found.dart';
import 'package:my_travel/views/city/city_view.dart';
import 'package:my_travel/views/home/home_view.dart';
import 'package:my_travel/views/widgets/city_card.dart';

void configureView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> openCity(WidgetTester tester, int index) async {
  await tester.tap(
    find.descendant(
      of: find.byType(CityCard).at(index),
      matching: find.byType(InkWell),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('DymaTrip transmet les trois villes complètes à HomeView', (
    tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(CityView), findsNothing);
    expect(find.byType(CityCard), findsNWidgets(3));
    final HomeView home = tester.widget<HomeView>(find.byType(HomeView));
    expect(identical(home.cities, data.cities), isTrue);
    expect(home.cities.expand((City city) => city.activities), hasLength(17));
    for (final String city in <String>['Paris', 'Lyon', 'Nice']) {
      expect(find.text(city), findsOneWidget);
    }
  });

  testWidgets('les cartes conservent les trois chemins assets exacts', (
    tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());

    final Set<String> paths = tester
        .widgetList<CityCard>(find.byType(CityCard))
        .map((CityCard card) => card.city.image)
        .toSet();
    expect(paths, <String>{
      'assets/images/paris.jpg',
      'assets/images/lyon.jpg',
      'assets/images/nice.jpg',
    });
  });

  testWidgets('CityCard ouvre la route nommée avec la ville sélectionnée', (
    tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    await openCity(tester, 1);

    expect(tester.takeException(), isNull);
    expect(find.byType(CityView), findsOneWidget);
    expect(find.text('Organisation du voyage'), findsOneWidget);
    expect(find.text('Lyon'), findsOneWidget);
    expect(find.byType(DrawerButton), findsOneWidget);

    Navigator.of(tester.element(find.byType(CityView))).pop<void>();
    await tester.pumpAndSettle();

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(CityView), findsNothing);
  });

  testWidgets('Navigator.pop depuis CityView revient à HomeView', (
    tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    await openCity(tester, 0);

    Navigator.of(tester.element(find.byType(CityView))).pop<void>();
    await tester.pumpAndSettle();

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(CityView), findsNothing);
  });

  testWidgets('routes porte la racine sans initialRoute explicite', (
    tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.home, isNull);
    expect(HomeView.routeName, Navigator.defaultRouteName);
    expect(app.initialRoute, isNull);
    expect(app.routes!.keys, <String>[HomeView.routeName]);
    expect(app.onGenerateRoute, isNotNull);
    expect(app.onUnknownRoute, isNotNull);
  });

  testWidgets('onGenerateRoute conserve les réglages et construit CityView', (
    tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    final City city = tester.widget<CityCard>(find.byType(CityCard).first).city;
    final RouteSettings settings = RouteSettings(
      name: CityView.routeName,
      arguments: city,
    );
    final Route<dynamic>? route = app.onGenerateRoute!(settings);

    expect(route, isA<MaterialPageRoute<void>>());
    expect(identical(route!.settings, settings), isTrue);
    expect(
      app.onGenerateRoute!(const RouteSettings(name: '/inconnue')),
      isNull,
    );
  });

  testWidgets('la route refuse un argument absent avant CityView', (
    tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(
      () => app.onGenerateRoute!(const RouteSettings(name: CityView.routeName)),
      throwsA(isA<ArgumentError>()),
    );
    expect(find.byType(CityView), findsNothing);
  });

  testWidgets('la route refuse un mauvais type avant CityView', (tester) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(
      () => app.onGenerateRoute!(
        const RouteSettings(name: CityView.routeName, arguments: 42),
      ),
      throwsA(isA<ArgumentError>()),
    );
    expect(find.byType(CityView), findsNothing);
  });

  testWidgets('onUnknownRoute conserve les réglages du nom tardif', (
    tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    const RouteSettings settings = RouteSettings(
      name: '/absente',
      arguments: 'temoin',
    );
    final Route<dynamic>? route = app.onUnknownRoute!(settings);

    expect(route, isA<MaterialPageRoute<void>>());
    expect(identical(route!.settings, settings), isTrue);

    Navigator.of(tester.element(find.byType(HomeView)))
        .pushNamed<void>('/absente', arguments: 'temoin');
    await tester.pumpAndSettle();

    expect(find.byType(NotFound), findsOneWidget);
    final ModalRoute<dynamic>? active = ModalRoute.of(
      tester.element(find.byType(NotFound)),
    );
    expect(active?.settings.name, '/absente');
    expect(active?.settings.arguments, 'temoin');
  });
}
