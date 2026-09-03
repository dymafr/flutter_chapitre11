class Activity {
  const Activity({
    required this.name,
    required this.city,
    required this.image,
    required this.price,
    this.id,
  });

  final String name;
  final String image;
  final String? id;
  final String city;
  final double price;
}
