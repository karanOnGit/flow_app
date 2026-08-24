import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/payment_model.dart';
import '../../data/models/place_model.dart';
import '../../data/models/promo_model.dart';
import '../../data/models/ride_tier_model.dart';
import '../../data/models/trip_model.dart';
import '../../data/repositories/flow_repository.dart';
import '../../data/repositories/mock_flow_data.dart';
import '../../features/ride/controllers/ride_controller.dart';

// SharedPreferences Provider
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) {
  return null;
});

// Auth State & Controller
class AuthState {
  final bool isLoggedIn;
  final bool isFirstTimeUser;
  final String? phoneNumber;
  final String? userName;

  const AuthState({
    this.isLoggedIn = false,
    this.isFirstTimeUser = true,
    this.phoneNumber,
    this.userName,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isFirstTimeUser,
    String? phoneNumber,
    String? userName,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isFirstTimeUser: isFirstTimeUser ?? this.isFirstTimeUser,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      userName: userName ?? this.userName,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final SharedPreferences? _prefs;

  AuthNotifier([this._prefs])
      : super(
          AuthState(
            isLoggedIn: _prefs?.getBool('is_logged_in') ?? false,
            isFirstTimeUser: _prefs?.getBool('is_first_time') ?? true,
            phoneNumber: _prefs?.getString('user_phone') ?? '+1 555-019-2834',
            userName: _prefs?.getString('user_name') ?? 'Alex Morgan',
          ),
        );

  void login(String phone) {
    _prefs?.setBool('is_logged_in', true);
    _prefs?.setBool('is_first_time', false);
    _prefs?.setString('user_phone', phone);
    _prefs?.setString('user_name', state.userName ?? 'Alex Morgan');

    state = state.copyWith(
      isLoggedIn: true,
      isFirstTimeUser: false,
      phoneNumber: phone,
      userName: state.userName ?? 'Alex Morgan',
    );
  }

  void signup(String name, String phone) {
    _prefs?.setBool('is_logged_in', true);
    _prefs?.setBool('is_first_time', false);
    _prefs?.setString('user_name', name);
    _prefs?.setString('user_phone', phone);

    state = state.copyWith(
      isLoggedIn: true,
      isFirstTimeUser: false,
      phoneNumber: phone,
      userName: name,
    );
  }

  void logout() {
    _prefs?.setBool('is_logged_in', false);

    state = state.copyWith(
      isLoggedIn: false,
    );
  }

  void completeSplash() {
    _prefs?.setBool('is_first_time', false);

    state = state.copyWith(
      isFirstTimeUser: false,
    );
  }
}

final authControllerProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthNotifier(prefs);
});

// Flow Repository Provider
final flowRepositoryProvider = Provider<FlowRepository>((ref) {
  return MockFlowDataSource.instance;
});

// Ride Controller & State Provider
final rideControllerProvider = StateNotifierProvider<RideController, RideState>((ref) {
  final repo = ref.watch(flowRepositoryProvider);
  return RideController(repo);
});

// Theme Mode Notifier
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light);

  void toggleTheme() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  void setTheme(ThemeMode mode) {
    state = mode;
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

// Async Data Providers
final rideTiersProvider = FutureProvider<List<RideTier>>((ref) async {
  final repo = ref.watch(flowRepositoryProvider);
  return repo.getRideTiers();
});

final savedPlacesProvider = FutureProvider<List<SavedPlace>>((ref) async {
  final repo = ref.watch(flowRepositoryProvider);
  return repo.getSavedPlaces();
});

final tripsHistoryProvider = FutureProvider<List<Trip>>((ref) async {
  final repo = ref.watch(flowRepositoryProvider);
  return repo.getTripsHistory();
});

final paymentMethodsProvider = FutureProvider<List<PaymentMethod>>((ref) async {
  final repo = ref.watch(flowRepositoryProvider);
  return repo.getPaymentMethods();
});

final promoCodesProvider = FutureProvider<List<PromoCode>>((ref) async {
  final repo = ref.watch(flowRepositoryProvider);
  return repo.getPromoCodes();
});
