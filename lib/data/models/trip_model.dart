enum TripStatus { completed, active, cancelled, scheduled }

class Trip {
  final String id;
  final String pickupAddress;
  final String destinationAddress;
  final DateTime dateTime;
  final double amount;
  final TripStatus status;
  final String tierName;
  final String driverName;
  final String carPlate;
  final double? rating;
  final int durationMinutes;
  final double distanceKm;
  final String paymentMethodTitle;

  const Trip({
    required this.id,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.dateTime,
    required this.amount,
    required this.status,
    required this.tierName,
    required this.driverName,
    required this.carPlate,
    this.rating,
    required this.durationMinutes,
    required this.distanceKm,
    required this.paymentMethodTitle,
  });

  bool get isScheduled => status == TripStatus.scheduled;
}
