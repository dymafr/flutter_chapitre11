void toggleActivityId(List<String> selectedActivityIds, String activityId) {
  if (selectedActivityIds.contains(activityId)) {
    selectedActivityIds.remove(activityId);
  } else {
    selectedActivityIds.add(activityId);
  }
}
