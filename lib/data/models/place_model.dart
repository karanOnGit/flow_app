class SavedPlace {
  final String id;
  final String title;
  final String subtitle;
  final String address;
  final String category; // 'home', 'work', 'gym', 'airport', 'cafe', 'recent'
  final int etaMinutes;
  final double distanceKm;

  const SavedPlace({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.address,
    required this.category,
    this.etaMinutes = 12,
    this.distanceKm = 4.8,
  });
}
