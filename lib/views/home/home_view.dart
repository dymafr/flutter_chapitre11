import 'package:flutter/material.dart';

import '../../models/city_model.dart';
import '../../widgets/dyma_drawer.dart';
import '../trips/trips_view.dart';
import '../widgets/city_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({required this.cities, super.key});

  static const String routeName = '/';

  final List<City> cities;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dyma Trip'),
        actions: const <Widget>[Icon(Icons.more_vert)],
      ),
      drawer: DymaDrawer(
        onHomeSelected: () {},
        onTripsSelected: () {
          Navigator.pushNamed<void>(context, TripsView.routeName);
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: cities.map((city) => CityCard(city: city)).toList(),
      ),
    );
  }
}
