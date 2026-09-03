import 'package:flutter/material.dart';

import '../../models/trip_model.dart';
import '../../widgets/dyma_drawer.dart';
import '../home/home_view.dart';
import 'widgets/trip_list.dart';

class TripGroups {
  const TripGroups({required this.upcoming, required this.past});

  final List<Trip> upcoming;
  final List<Trip> past;
}

TripGroups partitionTrips(Iterable<Trip> trips, DateTime reference) {
  final List<Trip> upcoming = trips
      .where((Trip trip) {
        final DateTime? date = trip.date;
        return date == null || !date.isBefore(reference);
      })
      .toList(growable: false);
  final List<Trip> past = trips
      .where((Trip trip) {
        final DateTime? date = trip.date;
        return date != null && date.isBefore(reference);
      })
      .toList(growable: false);

  return TripGroups(upcoming: upcoming, past: past);
}

class TripsView extends StatelessWidget {
  TripsView({super.key, required List<Trip> trips})
    : trips = List<Trip>.unmodifiable(trips);

  static const String routeName = '/trips';
  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    final TripGroups groups = partitionTrips(trips, DateTime.now());

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mes voyages'),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: 'À venir'),
              Tab(text: 'Passés'),
            ],
          ),
        ),
        drawer: DymaDrawer(
          onHomeSelected: () {
            Navigator.popUntil(
              context,
              ModalRoute.withName(HomeView.routeName),
            );
          },
          onTripsSelected: () {},
        ),
        body: TabBarView(
          children: <Widget>[
            TripList(trips: groups.upcoming),
            TripList(trips: groups.past),
          ],
        ),
      ),
    );
  }
}
