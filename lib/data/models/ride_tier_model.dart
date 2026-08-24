class RideTier {
  final String id;
  final String name;
  final String tagline;
  final double basePrice;
  final double priceMultiplier;
  final int etaMinutes;
  final int capacity;
  final bool isEco;
  final bool isPopular;
  final String iconType; // 'sedan', 'comfort', 'black', 'electric', 'suv'
  final double surgeMultiplier;

  const RideTier({
    required this.id,
    required this.name,
    required this.tagline,
    required this.basePrice,
    required this.priceMultiplier,
    required this.etaMinutes,
    this.capacity = 4,
    this.isEco = false,
    this.isPopular = false,
    required this.iconType,
    this.surgeMultiplier = 1.0,
  });

  double calculatePrice(double baseTripFare) {
    return (baseTripFare * priceMultiplier * surgeMultiplier);
  }
}
