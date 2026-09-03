import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/main.dart';
import 'package:my_travel/views/city/city_view.dart';
import 'package:my_travel/views/widgets/city_card.dart';

void main() {
  Future<void> openCity(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const DymaTrip());
    await tester.tap(
      find.descendant(
        of: find.byType(CityCard).first,
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CityView), findsOneWidget);
  }

  testWidgets('le bouton ouvre un SimpleDialog aux choix typés', (
    WidgetTester tester,
  ) async {
    await openCity(tester);

    await tester.tap(find.byIcon(Icons.forward));
    await tester.pumpAndSettle();

    expect(find.byType(SimpleDialog), findsOneWidget);
    expect(find.text('Voulez-vous sauvegarder ?'), findsOneWidget);
    expect(find.text('Sauvegarder'), findsOneWidget);
    expect(find.text('Annuler'), findsOneWidget);
    final SimpleDialog dialog = tester.widget(find.byType(SimpleDialog));
    final RoundedRectangleBorder shape =
        dialog.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(16));
    expect(shape.side.style, BorderStyle.solid);
    expect(shape.side.color, isNot(Colors.black));
  });

  testWidgets('askToSave transmet SaveDecision.save', (
    WidgetTester tester,
  ) async {
    SaveDecision? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            return TextButton(
              onPressed: () async {
                result = await askToSave(context);
              },
              child: const Text('Ouvrir'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sauvegarder'));
    await tester.pumpAndSettle();

    expect(result, SaveDecision.save);
  });

  testWidgets('le choix Annuler rend null et conserve CityView', (
    WidgetTester tester,
  ) async {
    await openCity(tester);

    await tester.tap(find.byIcon(Icons.forward));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.byType(SimpleDialog), findsNothing);
    expect(find.byType(CityView), findsOneWidget);
  });

  testWidgets('la barrière rend null et conserve CityView', (
    WidgetTester tester,
  ) async {
    await openCity(tester);

    await tester.tap(find.byIcon(Icons.forward));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byType(SimpleDialog), findsNothing);
    expect(find.byType(CityView), findsOneWidget);
  });

  testWidgets('seule la confirmation poursuit vers HomeView', (
    WidgetTester tester,
  ) async {
    await openCity(tester);

    await tester.tap(find.byIcon(Icons.forward));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sauvegarder'));
    await tester.pumpAndSettle();

    expect(find.byType(CityView), findsNothing);
    expect(find.text('Dyma Trip'), findsOneWidget);
  });
}
