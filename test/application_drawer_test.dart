import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/main.dart';
import 'package:my_travel/views/city/city_view.dart';
import 'package:my_travel/views/home/home_view.dart';
import 'package:my_travel/views/trips/trips_view.dart';
import 'package:my_travel/views/widgets/city_card.dart';
import 'package:my_travel/widgets/dyma_drawer.dart';

void configureView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> openDrawer(WidgetTester tester) async {
  await tester.tap(find.byType(DrawerButton));
  await tester.pumpAndSettle();
  expect(find.byType(DymaDrawer), findsOneWidget);
  expect(
    tester.state<ScaffoldState>(find.byType(Scaffold)).isDrawerOpen,
    isTrue,
  );
}

Future<void> openCity(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(CityCard).first,
      matching: find.byType(InkWell),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(CityView), findsOneWidget);
}

void main() {
  testWidgets("HomeView reçoit le bouton de menu automatique de l'AppBar", (
    WidgetTester tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(DrawerButton), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    await openDrawer(tester);
  });

  testWidgets("Accueil ferme le panneau sans empiler une seconde HomeView", (
    WidgetTester tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    await openDrawer(tester);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(DymaDrawer), findsNothing);
    expect(Navigator.canPop(tester.element(find.byType(HomeView))), isFalse);
  });

  testWidgets("Accueil ferme le panneau de CityView puis ouvre l'accueil", (
    WidgetTester tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    await openCity(tester);
    await openDrawer(tester);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();

    expect(find.byType(DymaDrawer), findsNothing);
    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(CityView), findsNothing);
    expect(Navigator.canPop(tester.element(find.byType(HomeView))), isFalse);
  });

  testWidgets("Mes voyages ferme le panneau puis ouvre TripsView", (
    WidgetTester tester,
  ) async {
    configureView(tester);
    await tester.pumpWidget(const DymaTrip());
    await openDrawer(tester);

    await tester.tap(find.text('Mes voyages'));
    await tester.pumpAndSettle();

    expect(find.byType(DymaDrawer), findsNothing);
    expect(find.byType(HomeView), findsNothing);
    expect(find.byType(TripsView), findsOneWidget);
    expect(Navigator.canPop(tester.element(find.byType(TripsView))), isTrue);
  });
}
