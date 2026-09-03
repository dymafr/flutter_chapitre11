import 'activity_model.dart';

class City {
  City({
    required this.name,
    required this.image,
    required List<Activity> activities,
  }) : activities = List<Activity>.unmodifiable(activities);

  final String name;
  final String image;
  final List<Activity> activities;
}
