import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flow_app/core/providers/app_providers.dart';
import 'package:flow_app/core/widgets/flow_logo.dart';
import 'package:flow_app/data/models/ride_tier_model.dart';
import 'package:flow_app/data/models/promo_model.dart';
import 'package:flow_app/core/services/routing_service.dart';
import 'package:flow_app/features/auth/screens/splash_screen.dart';
import 'package:flow_app/features/ride/screens/home_screen.dart';
import 'package:latlong2/latlong.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('FlowLogo renders wheel emblem and brand text', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FlowLogo(size: 60, showText: true),
        ),
      ),
    );

    expect(find.text('FLOW'), findsOneWidget);
    expect(find.byType(FlowLogo), findsOneWidget);
  });

  testWidgets('SplashScreen renders electric branding and actions', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SplashScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('FLOW'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
  });

  testWidgets('HomeScreen renders with brand header and search bar', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );
    // Advance timers so async repo futures and GPS resolution settle
    await tester.pump(const Duration(seconds: 1));

    // Verify brand title exists
    expect(find.text('FLOW'), findsOneWidget);
    expect(find.text('Ride'), findsOneWidget);
  });

  test('AuthNotifier state persists across login, logout, and SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({'is_logged_in': true, 'user_phone': '+1 555-999-0000'});
    final prefs = await SharedPreferences.getInstance();

    final auth = AuthNotifier(prefs);
    expect(auth.state.isLoggedIn, isTrue);
    expect(auth.state.phoneNumber, equals('+1 555-999-0000'));

    auth.logout();
    expect(auth.state.isLoggedIn, isFalse);
    expect(prefs.getBool('is_logged_in'), isFalse);

    auth.login('+1 555-111-2222');
    expect(auth.state.isLoggedIn, isTrue);
    expect(prefs.getBool('is_logged_in'), isTrue);
    expect(prefs.getString('user_phone'), equals('+1 555-111-2222'));
  });

  test('RideTier price calculation with surge multiplier', () {
    const tier = RideTier(
      id: 'flow_comfort',
      name: 'Flow Comfort',
      tagline: 'Extra legroom',
      basePrice: 15.0,
      priceMultiplier: 1.2,
      etaMinutes: 4,
      iconType: 'comfort',
      surgeMultiplier: 1.5,
    );

    final price = tier.calculatePrice(20.0);
    expect(price, equals(36.0));
  });

  test('PromoCode discount calculation logic', () {
    final promoPercent = PromoCode(
      id: 'p1',
      code: 'TEST20',
      title: '20% off',
      description: 'Test discount',
      discountPercent: 0.20,
      maxDiscount: 10.0,
      minSpend: 15.0,
      validUntil: DateTime.now().add(const Duration(days: 10)),
    );

    expect(promoPercent.calculateDiscount(10.0), equals(0.0));
    expect(promoPercent.calculateDiscount(30.0), equals(6.0));
    expect(promoPercent.calculateDiscount(100.0), equals(10.0));
  });

  test('RoutingService search ignores input under 3 characters', () async {
    final results1 = await RoutingService.searchPlaces('ab');
    expect(results1.isEmpty, isTrue);

    final results2 = await RoutingService.searchPlaces('  ');
    expect(results2.isEmpty, isTrue);
  });

  test('RoutingService search with 3+ characters returns results within 100km radius', () async {
    const userGps = LatLng(37.7749, -122.4194); // San Francisco
    final results = await RoutingService.searchPlaces(
      'Airport',
      userLocation: userGps,
      maxRadiusKm: 100.0,
    );

    expect(results.isNotEmpty, isTrue);
    for (final r in results) {
      expect(r.distanceKm, lessThanOrEqualTo(100.0));
    }
  });

  test('RoutingService calculates fallback curved driving route', () async {
    const start = LatLng(37.7749, -122.4194);
    const end = LatLng(37.7897, -122.3972);

    final route = await RoutingService.calculateBestRoute(start, end);
    expect(route.polylinePoints.isNotEmpty, isTrue);
    expect(route.distanceKm, greaterThan(0));
    expect(route.durationMinutes, greaterThan(0));
  });
}
