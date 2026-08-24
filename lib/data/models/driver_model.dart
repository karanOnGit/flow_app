class Driver {
  final String id;
  final String name;
  final String photoUrl;
  final double rating;
  final int totalTrips;
  final String carModel;
  final String carPlate;
  final String carColor;
  final String phoneNumber;
  final bool isTopRated;

  const Driver({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.rating,
    required this.totalTrips,
    required this.carModel,
    required this.carPlate,
    required this.carColor,
    required this.phoneNumber,
    this.isTopRated = true,
  });
}
