import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/routing_service.dart';
import '../../../data/models/driver_model.dart';
import '../../../data/models/payment_model.dart';
import '../../../data/models/place_model.dart';
import '../../../data/models/promo_model.dart';
import '../../../data/models/ride_tier_model.dart';
import '../../../data/repositories/flow_repository.dart';

enum RideBookingStatus {
  idle,
  selecting,
  matching,
  driverAssigned,
  enRoute,
  tracking,
  completed,
  cancelled,
}

class RideState {
  final String pickupAddress;
  final String destinationAddress;
  final LatLng pickupCoordinates;
  final LatLng destinationCoordinates;
  final List<LatLng> routeCoordinates;
  final bool isCalculatingRoute;
  final SavedPlace? selectedPlace;
  final RideTier? selectedTier;
  final PaymentMethod? selectedPayment;
  final PromoCode? appliedPromo;
  final Driver? driver;
  final RideBookingStatus status;
  final double distanceKm;
  final int etaMinutes;
  final double baseFare;
  final double driverProgress;
  final double tipAmount;
  final double userRating;
  final List<String> ratingFeedbackTags;
  final bool isSurge;

  const RideState({
    this.pickupAddress = '315 Linden St, Hayes Valley',
    this.destinationAddress = 'Salesforce Tower, 415 Mission St',
    this.pickupCoordinates = const LatLng(37.7765, -122.4243),
    this.destinationCoordinates = const LatLng(37.7897, -122.3972),
    this.routeCoordinates = const [],
    this.isCalculatingRoute = false,
    this.selectedPlace,
    this.selectedTier,
    this.selectedPayment,
    this.appliedPromo,
    this.driver,
    this.status = RideBookingStatus.idle,
    this.distanceKm = 5.4,
    this.etaMinutes = 14,
    this.baseFare = 16.00,
    this.driverProgress = 0.0,
    this.tipAmount = 3.0,
    this.userRating = 5.0,
    this.ratingFeedbackTags = const ['Clean car', 'Smooth driving'],
    this.isSurge = false,
  });

  double get calculatedSubtotal {
    if (selectedTier == null) return baseFare;
    return selectedTier!.calculatePrice(baseFare);
  }

  double get calculatedDiscount {
    if (appliedPromo == null) return 0.0;
    return appliedPromo!.calculateDiscount(calculatedSubtotal);
  }

  double get calculatedTotal {
    final sub = calculatedSubtotal - calculatedDiscount;
    return sub < 3.0 ? 3.0 : sub;
  }

  double get grandTotalWithTip {
    return calculatedTotal + tipAmount;
  }

  RideState copyWith({
    String? pickupAddress,
    String? destinationAddress,
    LatLng? pickupCoordinates,
    LatLng? destinationCoordinates,
    List<LatLng>? routeCoordinates,
    bool? isCalculatingRoute,
    SavedPlace? selectedPlace,
    RideTier? selectedTier,
    PaymentMethod? selectedPayment,
    PromoCode? appliedPromo,
    bool clearPromo = false,
    Driver? driver,
    RideBookingStatus? status,
    double? distanceKm,
    int? etaMinutes,
    double? baseFare,
    double? driverProgress,
    double? tipAmount,
    double? userRating,
    List<String>? ratingFeedbackTags,
    bool? isSurge,
  }) {
    return RideState(
      pickupAddress: pickupAddress ?? this.pickupAddress,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      pickupCoordinates: pickupCoordinates ?? this.pickupCoordinates,
      destinationCoordinates: destinationCoordinates ?? this.destinationCoordinates,
      routeCoordinates: routeCoordinates ?? this.routeCoordinates,
      isCalculatingRoute: isCalculatingRoute ?? this.isCalculatingRoute,
      selectedPlace: selectedPlace ?? this.selectedPlace,
      selectedTier: selectedTier ?? this.selectedTier,
      selectedPayment: selectedPayment ?? this.selectedPayment,
      appliedPromo: clearPromo ? null : (appliedPromo ?? this.appliedPromo),
      driver: driver ?? this.driver,
      status: status ?? this.status,
      distanceKm: distanceKm ?? this.distanceKm,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      baseFare: baseFare ?? this.baseFare,
      driverProgress: driverProgress ?? this.driverProgress,
      tipAmount: tipAmount ?? this.tipAmount,
      userRating: userRating ?? this.userRating,
      ratingFeedbackTags: ratingFeedbackTags ?? this.ratingFeedbackTags,
      isSurge: isSurge ?? this.isSurge,
    );
  }
}

class RideController extends StateNotifier<RideState> {
  final FlowRepository _repository;

  RideController(this._repository) : super(const RideState()) {
    _initDefaults();
  }

  Future<void> _initDefaults() async {
    final tiers = await _repository.getRideTiers();
    final payments = await _repository.getPaymentMethods();
    final promos = await _repository.getPromoCodes();
    final driver = await _repository.getRandomDriver();

    final defaultPayment = payments.firstWhere(
      (p) => p.isDefault,
      orElse: () => payments.first,
    );

    final defaultPromo = promos.firstWhere(
      (p) => p.isApplied,
      orElse: () => promos.first,
    );

    state = state.copyWith(
      selectedTier: tiers.first,
      selectedPayment: defaultPayment,
      appliedPromo: defaultPromo,
      driver: driver,
    );

    // Initialize GPS location and calculate starting route
    await initGpsLocation();
  }

  /// Fetches real device GPS location and updates pickup address via reverse geocoding
  Future<void> initGpsLocation() async {
    try {
      final gps = await LocationService.getCurrentGpsLocation();
      final address = await LocationService.reverseGeocode(gps);

      // Default destination near user's GPS
      final defaultDest = LatLng(gps.latitude + 0.024, gps.longitude + 0.018);

      state = state.copyWith(
        pickupCoordinates: gps,
        pickupAddress: address,
        destinationCoordinates: defaultDest,
      );

      await calculateBestRoute(gps, defaultDest);
    } catch (_) {}
  }

  /// Calculates the best real-world driving route using OSRM
  Future<void> calculateBestRoute(LatLng pickup, LatLng destination) async {
    state = state.copyWith(isCalculatingRoute: true);

    final routeResult = await RoutingService.calculateBestRoute(pickup, destination);

    final calculatedBaseFare = 10.0 + (routeResult.distanceKm * 1.65);

    state = state.copyWith(
      pickupCoordinates: pickup,
      destinationCoordinates: destination,
      routeCoordinates: routeResult.polylinePoints,
      distanceKm: routeResult.distanceKm,
      etaMinutes: routeResult.durationMinutes,
      baseFare: double.parse(calculatedBaseFare.toStringAsFixed(2)),
      isCalculatingRoute: false,
    );
  }

  void setDestinationWithCoordinates(String address, LatLng destCoords, {String? placeName}) {
    state = state.copyWith(
      destinationAddress: address,
      destinationCoordinates: destCoords,
    );

    calculateBestRoute(state.pickupCoordinates, destCoords);
  }

  void setDestination(SavedPlace place) {
    final destCoords = LatLng(
      state.pickupCoordinates.latitude + (place.distanceKm * 0.007),
      state.pickupCoordinates.longitude + (place.distanceKm * 0.006),
    );

    state = state.copyWith(
      destinationAddress: place.subtitle,
      selectedPlace: place,
    );

    calculateBestRoute(state.pickupCoordinates, destCoords);
  }

  void setCustomDestination(String address) {
    final destCoords = LatLng(
      state.pickupCoordinates.latitude + 0.035,
      state.pickupCoordinates.longitude + 0.025,
    );

    state = state.copyWith(
      destinationAddress: address,
    );

    calculateBestRoute(state.pickupCoordinates, destCoords);
  }

  void selectTier(RideTier tier) {
    state = state.copyWith(selectedTier: tier);
  }

  void selectPayment(PaymentMethod method) {
    state = state.copyWith(selectedPayment: method);
  }

  void applyPromo(PromoCode promo) {
    state = state.copyWith(appliedPromo: promo);
  }

  void removePromo() {
    state = state.copyWith(clearPromo: true);
  }

  void setStatus(RideBookingStatus status) {
    state = state.copyWith(status: status);
  }

  void updateDriverProgress(double progress) {
    state = state.copyWith(driverProgress: progress);
  }

  void setTip(double tip) {
    state = state.copyWith(tipAmount: tip);
  }

  void setRating(double rating) {
    state = state.copyWith(userRating: rating);
  }

  void toggleFeedbackTag(String tag) {
    final current = List<String>.from(state.ratingFeedbackTags);
    if (current.contains(tag)) {
      current.remove(tag);
    } else {
      current.add(tag);
    }
    state = state.copyWith(ratingFeedbackTags: current);
  }

  Future<void> completeRide() async {
    if (state.driver != null && state.selectedTier != null && state.selectedPayment != null) {
      await _repository.createTripRecord(
        pickup: state.pickupAddress,
        destination: state.destinationAddress,
        amount: state.grandTotalWithTip,
        tierName: state.selectedTier!.name,
        driver: state.driver!,
        paymentTitle: state.selectedPayment!.title,
        rating: state.userRating,
        durationMinutes: state.etaMinutes,
        distanceKm: state.distanceKm,
      );
    }
  }

  void resetRide() {
    state = state.copyWith(
      status: RideBookingStatus.idle,
      driverProgress: 0.0,
      tipAmount: 3.0,
      userRating: 5.0,
      ratingFeedbackTags: const ['Clean car', 'Smooth driving'],
    );
  }
}
