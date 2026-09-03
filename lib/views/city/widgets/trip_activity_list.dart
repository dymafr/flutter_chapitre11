import 'package:flutter/material.dart';

import '../../../models/activity_model.dart';

class TripActivityList extends StatelessWidget {
  const TripActivityList({
    super.key,
    required this.activities,
    required this.onDelete,
  });

  final List<Activity> activities;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: activities.length,
      itemBuilder: (context, index) {
        final activity = activities[index];
        final activityId = activity.id;

        return Card(
          child: ListTile(
            leading: CircleAvatar(backgroundImage: AssetImage(activity.image)),
            title: Text(activity.name),
            trailing: IconButton(
              tooltip: 'Retirer ${activity.name} du voyage',
              icon: Icon(
                Icons.delete,
                color: Theme.of(context).colorScheme.error,
              ),
              onPressed: activityId == null
                  ? null
                  : () {
                      onDelete(activityId);
                      final ColorScheme colors = Theme.of(context).colorScheme;
                      final ScaffoldMessengerState messenger =
                          ScaffoldMessenger.of(context);
                      messenger
                        ..removeCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Activité supprimée : ${activity.name}',
                              style: TextStyle(color: colors.onErrorContainer),
                            ),
                            backgroundColor: colors.errorContainer,
                            duration: const Duration(seconds: 1),
                          ),
                        );
                    },
            ),
          ),
        );
      },
    );
  }
}
