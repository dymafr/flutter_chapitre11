import 'package:flutter/material.dart';

import 'data/data.dart' as data;
import 'models/city_model.dart';
import 'models/trip_model.dart';
import 'views/404/not_found.dart';
import 'views/city/city_view.dart';
import 'views/home/home_view.dart';
import 'views/trips/trips_view.dart';

void main() => runApp(const DymaTrip());

List<Trip> createSampleTrips(DateTime reference) {
  return <Trip>[
    Trip(
      city: 'Paris',
      activities: <String>[],
      date: reference.add(const Duration(days: 1)),
    ),
    Trip(
      city: 'Lyon',
      activities: <String>[],
      date: reference.add(const Duration(days: 2)),
    ),
    Trip(
      city: 'Nice',
      activities: <String>[],
      date: reference.subtract(const Duration(days: 1)),
    ),
  ];
}

class DymaTrip extends StatefulWidget {
  const DymaTrip({super.key});

  @override
  State<DymaTrip> createState() => _DymaTripState();
}

class _DymaTripState extends State<DymaTrip> {
  final List<Trip> trips = createSampleTrips(DateTime.now());

  void addTrip(Trip trip) {
    setState(() {
      trips.add(trip);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: <String, WidgetBuilder>{
        HomeView.routeName: (BuildContext context) {
          return HomeView(cities: data.cities);
        },
      },
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == TripsView.routeName) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (BuildContext context) => TripsView(trips: trips),
          );
        }
        if (settings.name != CityView.routeName) return null;

        final Object? arguments = settings.arguments;
        if (arguments is! City) {
          throw ArgumentError.value(
            arguments,
            'settings.arguments',
            'Un objet City est requis pour /city.',
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) {
            return CityView(city: arguments, addTrip: addTrip);
          },
        );
      },
      onUnknownRoute: (RouteSettings settings) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) => const NotFound(),
        );
      },
    );
  }
}
