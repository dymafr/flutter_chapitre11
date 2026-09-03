import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/main.dart';
import 'package:my_travel/views/city/city_view.dart';
import 'package:my_travel/views/home/home_view.dart';
import 'package:my_travel/views/trips/trips_view.dart';
import 'package:my_travel/views/trips/widgets/trip_list.dart';
import 'package:my_travel/views/widgets/city_card.dart';

void configureTripsView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> openTripsDrawer(WidgetTester tester) async {
  await tester.tap(find.byType(DrawerButton));
  await tester.pumpAndSettle();
}

Future<void> selectTrips(WidgetTester tester) async {
  await openTripsDrawer(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Mes voyages'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('onGenerateRoute construit la route nommée de TripsView', (
    WidgetTester tester,
  ) async {
    configureTripsView(tester);
    await tester.pumpWidget(const DymaTrip());

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    const RouteSettings settings = RouteSettings(name: TripsView.routeName);
    final Route<dynamic>? route = app.onGenerateRoute!(settings);

    expect(TripsView.routeName, '/trips');
    expect(route, isA<MaterialPageRoute<void>>());
    expect(identical(route!.settings, settings), isTrue);
  });

  testWidgets('le tiroir ouvre les voyages de démonstration puis revient', (
    WidgetTester tester,
  ) async {
    configureTripsView(tester);
    await tester.pumpWidget(const DymaTrip());

    await selectTrips(tester);

    expect(find.byType(HomeView), findsNothing);
    expect(find.byType(TripsView), findsOneWidget);
    expect(find.byType(TabBar), findsOneWidget);
    expect(find.byType(TabBarView), findsOneWidget);
    expect(find.text('Paris'), findsOneWidget);
    expect(find.text('Lyon'), findsOneWidget);
    final ModalRoute<dynamic>? route = ModalRoute.of(
      tester.element(find.byType(TripsView)),
    );
    expect(route?.settings.name, TripsView.routeName);

    Navigator.of(tester.element(find.byType(TripsView))).pop<void>();
    await tester.pumpAndSettle();

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(TripsView), findsNothing);
  });

  testWidgets('un voyage sans date sauvegardé reste dans À venir', (
    WidgetTester tester,
  ) async {
    configureTripsView(tester);
    await tester.pumpWidget(const DymaTrip());

    await tester.tap(
      find.descendant(
        of: find.byType(CityCard).at(1),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.forward));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sauvegarder'));
    await tester.pumpAndSettle();
    await selectTrips(tester);

    expect(find.widgetWithText(Tab, 'À venir'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Lyon'), findsNWidgets(2));
  });

  testWidgets('le tiroir de CityView ouvre TripsView puis revient à la ville', (
    WidgetTester tester,
  ) async {
    configureTripsView(tester);
    await tester.pumpWidget(const DymaTrip());
    await tester.tap(
      find.descendant(
        of: find.byType(CityCard).first,
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CityView), findsOneWidget);

    await selectTrips(tester);
    expect(find.byType(TripsView), findsOneWidget);
    expect(find.byType(CityView), findsNothing);

    Navigator.of(tester.element(find.byType(TripsView))).pop<void>();
    await tester.pumpAndSettle();

    expect(find.byType(CityView), findsOneWidget);
    expect(find.byType(TripsView), findsNothing);
  });

  testWidgets('Mes voyages ferme le tiroir sans empiler TripsView deux fois', (
    WidgetTester tester,
  ) async {
    configureTripsView(tester);
    await tester.pumpWidget(const DymaTrip());
    await selectTrips(tester);

    await selectTrips(tester);
    expect(find.byType(TripsView), findsOneWidget);

    Navigator.of(tester.element(find.byType(TripsView))).pop<void>();
    await tester.pumpAndSettle();

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(TripsView), findsNothing);
  });

  testWidgets('Accueil depuis TripsView revient à la racine sans doublon', (
    WidgetTester tester,
  ) async {
    configureTripsView(tester);
    await tester.pumpWidget(const DymaTrip());
    await selectTrips(tester);

    await openTripsDrawer(tester);
    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(TripsView), findsNothing);
    expect(Navigator.canPop(tester.element(find.byType(HomeView))), isFalse);
  });

  testWidgets('TripsView reste sans état et conserve toutes ses zones', (
    WidgetTester tester,
  ) async {
    configureTripsView(tester);
    await tester.pumpWidget(const DymaTrip());
    await selectTrips(tester);

    expect(
      tester.widget<TripsView>(find.byType(TripsView)),
      isA<StatelessWidget>(),
    );
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(DrawerButton), findsOneWidget);
    expect(find.byType(TabBar), findsOneWidget);
    expect(find.byType(TabBarView), findsOneWidget);
    expect(find.byType(TripList), findsOneWidget);
  });
}
