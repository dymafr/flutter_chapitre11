import 'package:flutter/material.dart';

import '../../models/activity_model.dart';
import '../../models/city_model.dart';
import '../../models/trip_model.dart';
import '../../widgets/dyma_drawer.dart';
import '../home/home_view.dart';
import '../trips/trips_view.dart';
import 'toggle_activity.dart';
import 'widgets/activity_list.dart';
import 'widgets/responsive_travel_layout.dart';
import 'widgets/trip_activity_list.dart';
import 'widgets/trip_overview.dart';

enum SaveDecision { save }

Future<SaveDecision?> askToSave(BuildContext context) {
  final ColorScheme colors = Theme.of(context).colorScheme;

  return showDialog<SaveDecision>(
    context: context,
    builder: (BuildContext dialogContext) {
      return SimpleDialog(
        title: const Text('Voulez-vous sauvegarder ?'),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outline),
        ),
        children: <Widget>[
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(dialogContext, SaveDecision.save);
            },
            child: const Text('Sauvegarder'),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Annuler'),
          ),
        ],
      );
    },
  );
}

class CityView extends StatefulWidget {
  const CityView({required this.city, required this.addTrip, super.key});

  static const String routeName = '/city';

  final City city;
  final ValueChanged<Trip> addTrip;

  List<Activity> get activities => city.activities;

  @override
  State<CityView> createState() => _CityViewState();
}

class _CityViewState extends State<CityView> {
  late Trip mytrip;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    mytrip = Trip(activities: <String>[], city: widget.city.name, date: null);
    _selectedIndex = 0;
  }

  void _selectDestination(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  List<Activity> get tripActivities {
    return widget.activities.where((activity) {
      final String? activityId = activity.id;
      return activityId != null && mytrip.activities.contains(activityId);
    }).toList();
  }

  double get amount {
    return tripActivities.fold<double>(
      0.0,
      (double total, Activity activity) => total + activity.price,
    );
  }

  Future<void> setDate() async {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime lastDate = DateTime(today.year + 2, 12, 31);
    final DateTime? currentTripDate = mytrip.date;
    final DateTime? normalizedTripDate = currentTripDate == null
        ? null
        : DateUtils.dateOnly(currentTripDate);
    final DateTime initialDate =
        normalizedTripDate == null ||
            normalizedTripDate.isBefore(today) ||
            normalizedTripDate.isAfter(lastDate)
        ? today
        : normalizedTripDate;

    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: lastDate,
    );
    if (!mounted || selectedDate == null) return;

    setState(() {
      mytrip.date = selectedDate;
    });
  }

  void toggleActivity(String activityId) {
    setState(() {
      toggleActivityId(mytrip.activities, activityId);
    });
  }

  void deleteTripActivity(String id) {
    setState(() {
      mytrip.activities.remove(id);
    });
  }

  Future<void> saveTrip() async {
    final SaveDecision? decision = await askToSave(context);
    if (!mounted || decision != SaveDecision.save) return;

    widget.addTrip(mytrip);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Organisation du voyage'),
        actions: const <Widget>[Icon(Icons.more_vert)],
      ),
      drawer: DymaDrawer(
        onHomeSelected: () {
          Navigator.popUntil(context, ModalRoute.withName(HomeView.routeName));
        },
        onTripsSelected: () {
          Navigator.pushNamed<void>(context, TripsView.routeName);
        },
      ),
      body: ResponsiveTravelLayout(
        summary: TripOverview(
          cityName: widget.city.name,
          mytrip: mytrip,
          amount: amount,
          setDate: setDate,
        ),
        activities: _selectedIndex == 0
            ? ActivityList(
                activities: widget.activities,
                selectedActivityIds: mytrip.activities,
                onToggle: toggleActivity,
              )
            : TripActivityList(
                activities: tripActivities,
                onDelete: deleteTripActivity,
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: saveTrip,
        child: const Icon(Icons.forward),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _selectDestination,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Découverte'),
          BottomNavigationBarItem(
            icon: Icon(Icons.stars),
            label: 'Mes activités',
          ),
        ],
      ),
    );
  }
}
