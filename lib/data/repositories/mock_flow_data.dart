import 'dart:async';
import 'dart:math';
import '../models/driver_model.dart';
import '../models/payment_model.dart';
import '../models/place_model.dart';
import '../models/promo_model.dart';
import '../models/ride_tier_model.dart';
import '../models/trip_model.dart';
import 'flow_repository.dart';

class MockFlowDataSource implements FlowRepository {
  static final MockFlowDataSource instance = MockFlowDataSource._internal();
  factory MockFlowDataSource() => instance;
  MockFlowDataSource._internal();

  final List<RideTier> _tiers = [
    const RideTier(
      id: 'flow_x',
      name: 'FlowX',
      tagline: 'Affordable, everyday rides',
      basePrice: 14.50,
      priceMultiplier: 1.0,
      etaMinutes: 3,
      capacity: 4,
      isPopular: true,
      iconType: 'sedan',
    ),
    const RideTier(
      id: 'flow_comfort',
      name: 'Flow Comfort',
      tagline: 'Newer cars with extra legroom',
      basePrice: 19.20,
      priceMultiplier: 1.32,
      etaMinutes: 5,
      capacity: 4,
      iconType: 'comfort',
    ),
    const RideTier(
      id: 'flow_green',
      name: 'Flow Green',
      tagline: '100% Electric zero-emission vehicles',
      basePrice: 16.80,
      priceMultiplier: 1.15,
      etaMinutes: 4,
      capacity: 4,
      isEco: true,
      iconType: 'electric',
    ),
    const RideTier(
      id: 'flow_black',
      name: 'Flow Black',
      tagline: 'Premium luxury with top-tier chauffeurs',
      basePrice: 32.00,
      priceMultiplier: 2.2,
      etaMinutes: 6,
      capacity: 4,
      iconType: 'black',
    ),
    const RideTier(
      id: 'flow_xl',
      name: 'Flow XL',
      tagline: 'Spacious SUVs for up to 6 people',
      basePrice: 26.50,
      priceMultiplier: 1.82,
      etaMinutes: 7,
      capacity: 6,
      iconType: 'suv',
    ),
  ];

  final List<SavedPlace> _places = [
    const SavedPlace(
      id: 'place_home',
      title: 'Home',
      subtitle: '742 Evergreen Terrace, San Francisco',
      address: '742 Evergreen Terrace, SF, CA 94102',
      category: 'home',
      etaMinutes: 12,
      distanceKm: 4.8,
    ),
    const SavedPlace(
      id: 'place_work',
      title: 'Work (Salesforce Tower)',
      subtitle: '415 Mission St, Financial District',
      address: '415 Mission St, San Francisco, CA 94105',
      category: 'work',
      etaMinutes: 22,
      distanceKm: 8.2,
    ),
    const SavedPlace(
      id: 'place_gym',
      title: 'Equinox Gym',
      subtitle: '301 Pine St, Financial District',
      address: '301 Pine St, San Francisco, CA 94104',
      category: 'gym',
      etaMinutes: 8,
      distanceKm: 2.9,
    ),
    const SavedPlace(
      id: 'place_airport',
      title: 'SFO International Airport',
      subtitle: 'Terminal 2 Departure Level',
      address: 'San Francisco, CA 94128',
      category: 'airport',
      etaMinutes: 34,
      distanceKm: 22.4,
    ),
    const SavedPlace(
      id: 'place_cafe',
      title: 'Blue Bottle Coffee',
      subtitle: '315 Linden St, Hayes Valley',
      address: '315 Linden St, San Francisco, CA 94102',
      category: 'cafe',
      etaMinutes: 6,
      distanceKm: 1.8,
    ),
  ];

  final List<Driver> _drivers = [
    const Driver(
      id: 'drv_01',
      name: 'Marcus Vance',
      photoUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
      rating: 4.97,
      totalTrips: 4820,
      carModel: 'Tesla Model 3',
      carPlate: 'FLOW-982',
      carColor: 'Midnight Silver',
      phoneNumber: '+1 (555) 389-1029',
      isTopRated: true,
    ),
    const Driver(
      id: 'drv_02',
      name: 'Elena Rostova',
      photoUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
      rating: 4.99,
      totalTrips: 6140,
      carModel: 'BMW 5 Series',
      carPlate: 'BAY-7741',
      carColor: 'Mineral White',
      phoneNumber: '+1 (555) 281-9943',
      isTopRated: true,
    ),
    const Driver(
      id: 'drv_03',
      name: 'David Chen',
      photoUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      rating: 4.94,
      totalTrips: 3210,
      carModel: 'Toyota Camry Hybrid',
      carPlate: 'CAL-4402',
      carColor: 'Celestial Silver',
      phoneNumber: '+1 (555) 819-4820',
      isTopRated: false,
    ),
  ];

  final List<PaymentMethod> _payments = [
    const PaymentMethod(
      id: 'pay_apple',
      type: PaymentType.applePay,
      title: 'Apple Pay',
      subtitle: 'Default payment method',
      isDefault: true,
    ),
    const PaymentMethod(
      id: 'pay_card_1',
      type: PaymentType.card,
      title: 'Chase Sapphire Reserve',
      subtitle: 'Expires 08/28',
      cardLast4: '4242',
      cardBrand: 'visa',
      isDefault: false,
    ),
    const PaymentMethod(
      id: 'pay_card_2',
      type: PaymentType.card,
      title: 'Apple Card',
      subtitle: 'Expires 11/27',
      cardLast4: '8819',
      cardBrand: 'mastercard',
      isDefault: false,
    ),
    const PaymentMethod(
      id: 'pay_balance',
      type: PaymentType.flowBalance,
      title: 'Flow Wallet Balance',
      subtitle: 'Auto-refill enabled',
      balance: 64.50,
      isDefault: false,
    ),
    const PaymentMethod(
      id: 'pay_cash',
      type: PaymentType.cash,
      title: 'Cash Payment',
      subtitle: 'Pay driver directly',
      isDefault: false,
    ),
  ];

  final List<PromoCode> _promos = [
    PromoCode(
      id: 'p_flowfirst',
      code: 'FLOWFIRST',
      title: '25% Off First 3 Rides',
      description: 'Save up to \$10 on your next trip with Flow',
      discountPercent: 0.25,
      maxDiscount: 10.0,
      minSpend: 12.0,
      validUntil: DateTime.now().add(const Duration(days: 30)),
      tag: 'POPULAR',
      isApplied: true,
    ),
    PromoCode(
      id: 'p_savenow',
      code: 'SAVENOW',
      title: '\$5.00 Flat Off Any Ride',
      description: 'Applicable on Flow Comfort, Green & Black',
      fixedDiscount: 5.0,
      maxDiscount: 5.0,
      minSpend: 15.0,
      validUntil: DateTime.now().add(const Duration(days: 14)),
      tag: 'NEW',
    ),
    PromoCode(
      id: 'p_eco',
      code: 'GOGREEN',
      title: '20% Off Flow Green EVs',
      description: 'Ride emission-free and save up to \$8',
      discountPercent: 0.20,
      maxDiscount: 8.0,
      minSpend: 10.0,
      validUntil: DateTime.now().add(const Duration(days: 60)),
      tag: 'ECO',
    ),
  ];

  final List<Trip> _trips = [
    Trip(
      id: 'tr_1092',
      pickupAddress: '315 Linden St, Hayes Valley',
      destinationAddress: 'Salesforce Tower, 415 Mission St',
      dateTime: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      amount: 18.75,
      status: TripStatus.completed,
      tierName: 'Flow Comfort',
      driverName: 'Elena Rostova',
      carPlate: 'BAY-7741',
      rating: 5.0,
      durationMinutes: 16,
      distanceKm: 5.2,
      paymentMethodTitle: 'Apple Pay',
    ),
    Trip(
      id: 'tr_1088',
      pickupAddress: 'San Francisco Intl Airport, Terminal 2',
      destinationAddress: '742 Evergreen Terrace, SF',
      dateTime: DateTime.now().subtract(const Duration(days: 3, hours: 6)),
      amount: 42.50,
      status: TripStatus.completed,
      tierName: 'Flow Black',
      driverName: 'Marcus Vance',
      carPlate: 'FLOW-982',
      rating: 5.0,
      durationMinutes: 32,
      distanceKm: 21.8,
      paymentMethodTitle: 'Chase Sapphire •••• 4242',
    ),
    Trip(
      id: 'tr_1074',
      pickupAddress: '301 Pine St, Financial District',
      destinationAddress: '742 Evergreen Terrace, SF',
      dateTime: DateTime.now().subtract(const Duration(days: 6, hours: 2)),
      amount: 15.20,
      status: TripStatus.completed,
      tierName: 'Flow Green',
      driverName: 'David Chen',
      carPlate: 'CAL-4402',
      rating: 4.8,
      durationMinutes: 14,
      distanceKm: 4.6,
      paymentMethodTitle: 'Flow Wallet',
    ),
    Trip(
      id: 'tr_1060',
      pickupAddress: 'Marina Green, SF',
      destinationAddress: 'Palace of Fine Arts',
      dateTime: DateTime.now().subtract(const Duration(days: 9)),
      amount: 12.00,
      status: TripStatus.cancelled,
      tierName: 'FlowX',
      driverName: 'Marcus Vance',
      carPlate: 'FLOW-982',
      rating: null,
      durationMinutes: 0,
      distanceKm: 0,
      paymentMethodTitle: 'Apple Pay',
    ),
  ];

  @override
  Future<List<RideTier>> getRideTiers() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.from(_tiers);
  }

  @override
  Future<List<SavedPlace>> getSavedPlaces() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.from(_places);
  }

  @override
  Future<List<Trip>> getTripsHistory() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.from(_trips);
  }

  @override
  Future<List<PaymentMethod>> getPaymentMethods() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.from(_payments);
  }

  @override
  Future<void> addPaymentMethod(PaymentMethod method) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _payments.add(method);
  }

  @override
  Future<void> setDefaultPayment(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    for (int i = 0; i < _payments.length; i++) {
      _payments[i] = _payments[i].copyWith(isDefault: _payments[i].id == id);
    }
  }

  @override
  Future<List<PromoCode>> getPromoCodes() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.from(_promos);
  }

  @override
  Future<PromoCode?> validatePromoCode(String code) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _promos.firstWhere(
        (p) => p.code.toUpperCase() == code.trim().toUpperCase(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Driver> getRandomDriver() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _drivers[Random().nextInt(_drivers.length)];
  }

  @override
  Future<Trip> createTripRecord({
    required String pickup,
    required String destination,
    required double amount,
    required String tierName,
    required Driver driver,
    required String paymentTitle,
    required double rating,
    required int durationMinutes,
    required double distanceKm,
  }) async {
    final trip = Trip(
      id: 'tr_${Random().nextInt(9000) + 1000}',
      pickupAddress: pickup,
      destinationAddress: destination,
      dateTime: DateTime.now(),
      amount: amount,
      status: TripStatus.completed,
      tierName: tierName,
      driverName: driver.name,
      carPlate: driver.carPlate,
      rating: rating,
      durationMinutes: durationMinutes,
      distanceKm: distanceKm,
      paymentMethodTitle: paymentTitle,
    );
    _trips.insert(0, trip);
    return trip;
  }

  @override
  Future<Trip> scheduleTripRecord({
    required String pickup,
    required String destination,
    required DateTime scheduledDateTime,
    required double amount,
    required String tierName,
  }) async {
    final trip = Trip(
      id: 'sch_${Random().nextInt(9000) + 1000}',
      pickupAddress: pickup,
      destinationAddress: destination,
      dateTime: scheduledDateTime,
      amount: amount,
      status: TripStatus.scheduled,
      tierName: tierName,
      driverName: 'Assigned 15m before pickup',
      carPlate: 'Pending Allocation',
      rating: null,
      durationMinutes: 18,
      distanceKm: 5.4,
      paymentMethodTitle: 'Flow Wallet / Card',
    );
    _trips.insert(0, trip);
    return trip;
  }

  @override
  Future<void> cancelTrip(String tripId) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final old = _trips[index];
      _trips[index] = Trip(
        id: old.id,
        pickupAddress: old.pickupAddress,
        destinationAddress: old.destinationAddress,
        dateTime: old.dateTime,
        amount: 0.0,
        status: TripStatus.cancelled,
        tierName: old.tierName,
        driverName: old.driverName,
        carPlate: old.carPlate,
        rating: null,
        durationMinutes: old.durationMinutes,
        distanceKm: old.distanceKm,
        paymentMethodTitle: old.paymentMethodTitle,
      );
    }
  }
}
