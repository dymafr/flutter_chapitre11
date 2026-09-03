import 'package:flutter_test/flutter_test.dart';
import 'package:my_travel/data/data.dart' as data;
import 'package:my_travel/models/activity_model.dart';

void main() {
  test('Activity accepte une construction constante et canonique', () {
    const Activity first = Activity(
      name: 'Le Louvre',
      city: 'Paris',
      image: 'louvre.jpg',
      price: 12,
      id: 'a1',
    );
    const Activity second = Activity(
      name: 'Le Louvre',
      city: 'Paris',
      image: 'louvre.jpg',
      price: 12,
      id: 'a1',
    );

    expect(identical(first, second), isTrue);
  });

  test('les activités du jeu de données sont toutes présentes', () {
    final List<Activity> activities = data.cities
        .expand((city) => city.activities)
        .toList(growable: false);

    expect(activities, hasLength(17));
    expect(activities.every((activity) => activity.price >= 0), isTrue);
  });
}
