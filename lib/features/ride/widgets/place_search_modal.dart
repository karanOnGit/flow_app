import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/routing_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/place_model.dart';

class PlaceSearchModal extends ConsumerStatefulWidget {
  const PlaceSearchModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const PlaceSearchModal(),
    );
  }

  @override
  ConsumerState<PlaceSearchModal> createState() => _PlaceSearchModalState();
}

class _PlaceSearchModalState extends ConsumerState<PlaceSearchModal> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  List<PlaceSearchResult> _searchResults = [];
  bool _isSearching = false;

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    final cleanQuery = query.trim();

    // 3-character threshold
    if (cleanQuery.length < 3) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      final userGps = ref.read(rideControllerProvider).pickupCoordinates;
      final results = await RoutingService.searchPlaces(
        cleanQuery,
        userLocation: userGps,
        maxRadiusKm: 100.0,
      );

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    });
  }

  void _selectSavedPlace(SavedPlace place) {
    final currentGps = ref.read(rideControllerProvider).pickupCoordinates;
    final destCoords = LatLng(
      currentGps.latitude + (place.distanceKm * 0.007),
      currentGps.longitude + (place.distanceKm * 0.006),
    );

    ref.read(rideControllerProvider.notifier).setDestinationWithCoordinates(
      place.subtitle,
      destCoords,
      placeName: place.title,
    );

    Navigator.pop(context);
    context.push('/ride');
  }

  void _selectSearchResult(PlaceSearchResult result) {
    ref.read(rideControllerProvider.notifier).setDestinationWithCoordinates(
      result.subtitle,
      result.location,
      placeName: result.title,
    );

    Navigator.pop(context);
    context.push('/ride');
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final savedPlacesAsync = ref.watch(savedPlacesProvider);
    final queryText = _searchController.text.trim();

    return Material(
      color: isDark ? AppColors.surfaceDark : Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      elevation: 16,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.88,
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.borderDark : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Search Visiting Place',
                    style: AppTypography.titleMedium(
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Search Input Field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: _onSearchChanged,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Type 3+ letters (e.g. airport, cafe, mall)...',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          filled: false,
                        ),
                      ),
                    ),
                    if (_isSearching)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else if (_searchController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                        child: const Icon(Icons.clear_rounded, size: 18, color: Colors.grey),
                      ),
                  ],
                ),
              ),
            ),

            // Proximity Filter Badge (<100km radius from GPS)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.primary.withAlpha(30) : AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.radar_rounded, size: 15, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              queryText.isNotEmpty && queryText.length < 3
                                  ? 'Type ${3 - queryText.length} more letter(s) to search (<100 km)'
                                  : 'Searching within 100 km radius of your GPS',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '<100 KM',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),

            // Search Results or Saved Places
            Expanded(
              child: _isSearching && _searchResults.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Scanning places within 100 km radius...',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _searchResults.isNotEmpty
                      ? ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          itemCount: _searchResults.length,
                          separatorBuilder: (_, _) => const Divider(indent: 48),
                          itemBuilder: (context, index) {
                            final item = _searchResults[index];
                            return ListTile(
                              onTap: () => _selectSearchResult(item),
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  item.type == 'airport'
                                      ? Icons.flight_rounded
                                      : (item.type == 'cafe'
                                          ? Icons.local_cafe_rounded
                                          : (item.type == 'commercial'
                                              ? Icons.business_rounded
                                              : Icons.place_rounded)),
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                item.subtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isDark ? AppColors.borderDark : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Text(
                                  '${item.distanceKm} km',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          children: [
                            if (queryText.isNotEmpty && queryText.length < 3) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline_rounded, size: 18, color: Colors.grey),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Enter at least 3 characters to search',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white70 : AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            Text(
                              'Saved Places',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            savedPlacesAsync.when(
                              data: (places) {
                                return Column(
                                  children: places.map((place) {
                                    return ListTile(
                                      onTap: () => _selectSavedPlace(place),
                                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                                      leading: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          place.category == 'home'
                                              ? Icons.home_rounded
                                              : (place.category == 'work'
                                                  ? Icons.work_rounded
                                                  : (place.category == 'airport'
                                                      ? Icons.flight_rounded
                                                      : Icons.place_rounded)),
                                          color: AppColors.primary,
                                          size: 20,
                                        ),
                                      ),
                                      title: Text(
                                        place.title,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : AppColors.textPrimary,
                                        ),
                                      ),
                                      subtitle: Text(
                                        place.subtitle,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '${place.distanceKm} km',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                              loading: () => const Center(child: CircularProgressIndicator()),
                              error: (_, _) => const SizedBox(),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
