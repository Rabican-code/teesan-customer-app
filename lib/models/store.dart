class Store {
  final String id;
  final String title;
  final String location;
  final String distance;

  Store({
    required this.id,
    required this.title,
    required this.location,
    required this.distance,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id']?.toString() ?? 'Untitled',
      title: json['title']?.toString() ?? 'Untitled',
      location: json['location']?.toString() ?? 'Unknown',
      distance: json['distance']?.toString() ?? '0km',
    );
  }
}
