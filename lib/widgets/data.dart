import 'package:flutter/widgets.dart';

import '../models/activity_model.dart';

class Data extends InheritedWidget {
  const Data({required this.activities, required super.child, super.key});

  final List<Activity> activities;

  static Data? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<Data>();
  }

  static Data of(BuildContext context) {
    final result = maybeOf(context);
    assert(result != null, 'Aucun Data trouvé dans ce contexte');
    return result!;
  }

  @override
  bool updateShouldNotify(Data oldWidget) {
    return activities != oldWidget.activities;
  }
}
