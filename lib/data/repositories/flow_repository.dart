import '../models/driver_model.dart';
import '../models/place_model.dart';
import '../models/ride_tier_model.dart';
import '../models/trip_model.dart';
import '../models/payment_model.dart';
import '../models/promo_model.dart';

abstract class FlowRepository {
  Future<List<RideTier>> getRideTiers();
  Future<List<SavedPlace>> getSavedPlaces();
  Future<List<Trip>> getTripsHistory();
  Future<List<PaymentMethod>> getPaymentMethods();
  Future<void> addPaymentMethod(PaymentMethod method);
  Future<void> setDefaultPayment(String id);
  Future<List<PromoCode>> getPromoCodes();
  Future<PromoCode?> validatePromoCode(String code);
  Future<Driver> getRandomDriver();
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
  });
  Future<Trip> scheduleTripRecord({
    required String pickup,
    required String destination,
    required DateTime scheduledDateTime,
    required double amount,
    required String tierName,
  });
  Future<void> cancelTrip(String tripId);
}
