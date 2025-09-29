import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/emission_entry.dart';
import '../services/emission_service.dart';

enum EmissionProviderStatus {
  initial,
  loading,
  loaded,
  error,
}

class EmissionProvider with ChangeNotifier {
  final EmissionService _emissionService = EmissionService();
  StreamSubscription<List<EmissionEntry>>? _emissionsSubscription;

  List<EmissionEntry> _entries = [];
  EmissionProviderStatus _status = EmissionProviderStatus.initial;
  String? _error;
  String? _ecoTips;
  DateTime? _lastSync;
  String? _currentUserId;

  // Pagination and caching
  final Map<String, List<EmissionEntry>> _cache = {};
  DocumentSnapshot<Map<String, dynamic>>? _lastDocument;
  bool _hasMoreData = true;
  static const int pageSize = 10;

  // Getters
  List<EmissionEntry> get entries => _entries;
  bool get loading => _status == EmissionProviderStatus.loading;
  bool get hasError => _status == EmissionProviderStatus.error;
  String? get error => _error;
  String? get ecoTips => _ecoTips;
  DateTime? get lastSync => _lastSync;
  EmissionProviderStatus get status => _status;
  bool get hasMoreData => _hasMoreData;

  @override
  void dispose() {
    _emissionsSubscription?.cancel();
    super.dispose();
  }

  // Calculate total emissions
  double get totalEmissions {
    if (_entries.isEmpty) return 0.0;
    return _entries.fold(0.0, (sum, entry) => sum + entry.totalEmissions);
  }

  // Enhanced emissions by category with new categories
  Map<String, double> getEmissionsByCategory({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final Map<String, double> result = {
      'Travel': 0.0,
      'Food': 0.0,
      'Electricity': 0.0,
      'Shopping': 0.0,
      'Home': 0.0,
      'Waste': 0.0,
      'Digital': 0.0,
    };

    final filteredEntries = _entries.where((entry) {
      if (startDate != null && entry.date.isBefore(startDate)) return false;
      if (endDate != null && entry.date.isAfter(endDate)) return false;
      return true;
    }).toList();

    for (var entry in filteredEntries) {
      switch (entry.category) {
        case EmissionCategory.travel:
          result['Travel'] = (result['Travel'] ?? 0) + entry.totalEmissions;
          break;
        case EmissionCategory.food:
          result['Food'] = (result['Food'] ?? 0) + entry.totalEmissions;
          break;
        case EmissionCategory.electricity:
          result['Electricity'] =
              (result['Electricity'] ?? 0) + entry.totalEmissions;
          break;
        case EmissionCategory.shopping:
          result['Shopping'] = (result['Shopping'] ?? 0) + entry.totalEmissions;
          break;
        case EmissionCategory.home:
          result['Home'] = (result['Home'] ?? 0) + entry.totalEmissions;
          break;
        case EmissionCategory.waste:
          result['Waste'] = (result['Waste'] ?? 0) + entry.totalEmissions;
          break;
        case EmissionCategory.digital:
          result['Digital'] = (result['Digital'] ?? 0) + entry.totalEmissions;
          break;
      }
    }

    return result;
  }

  // Enhanced emissions calculation with all new parameters
  double calculateEmissions({
    // Travel
    TravelType? travelType,
    double? travelDistance,
    int? travelPassengers,
    bool? isRoundTrip,
    bool? isCarSharing,

    // Food
    FoodType? foodType,
    FoodSource? foodSource,
    FoodCategory? foodCategory,
    int? foodQuantity,
    int? proteinServings,
    int? dairyServings,
    int? grainServings,
    double? foodWeight,
    bool? isOrganicFood,
    bool? isLocalFood,

    // Electricity
    double? electricityUsage,
    ElectricitySource? electricitySource,
    ApplianceType? applianceType,
    double? gasUsage,
    double? waterUsage,
    double? heatingCooling,
    int? electricityDays,
    bool? isRenewableEnergy,

    // Shopping
    double? shoppingAmount,
    ShoppingType? shoppingType,
    ShoppingCategory? shoppingCategory,
    ClothingType? clothingType,
    int? clothingItems,
    double? electronicsAmount,
    int? shoppingItems,
    bool? isSecondHand,

    // Home
    HeatingType? heatingType,
    double? homeHeating,
    double? homeArea,

    // Waste
    WasteType? wasteType,
    double? wasteWeight,
    RecyclingType? recyclingType,
    bool? isRecycling,

    // Digital
    StreamingQuality? streamingQuality,
    double? streamingHours,
  }) {
    return EmissionEntry.calculateEmissions(
      // Travel
      travelType: travelType,
      travelDistance: travelDistance,
      travelPassengers: travelPassengers,
      isRoundTrip: isRoundTrip,
      isCarSharing: isCarSharing,

      // Food
      foodType: foodType,
      foodSource: foodSource,
      foodCategory: foodCategory,
      foodQuantity: foodQuantity,
      proteinServings: proteinServings,
      dairyServings: dairyServings,
      grainServings: grainServings,
      foodWeight: foodWeight,
      isOrganicFood: isOrganicFood,
      isLocalFood: isLocalFood,

      // Electricity
      electricityUsage: electricityUsage,
      electricitySource: electricitySource,
      applianceType: applianceType,
      gasUsage: gasUsage,
      waterUsage: waterUsage,
      heatingCooling: heatingCooling,
      electricityDays: electricityDays,
      isRenewableEnergy: isRenewableEnergy,

      // Shopping
      shoppingAmount: shoppingAmount,
      shoppingType: shoppingType,
      shoppingCategory: shoppingCategory,
      clothingType: clothingType,
      clothingItems: clothingItems,
      electronicsAmount: electronicsAmount,
      shoppingItems: shoppingItems,
      isSecondHand: isSecondHand,

      // Home
      heatingType: heatingType,
      homeHeating: homeHeating,
      homeArea: homeArea,

      // Waste
      wasteType: wasteType,
      wasteWeight: wasteWeight,
      recyclingType: recyclingType,
      isRecycling: isRecycling,

      // Digital
      streamingQuality: streamingQuality,
      streamingHours: streamingHours,
    );
  }

  // Load user emissions with pagination and proper error handling
  Future<void> loadUserEmissions(
    String userId, {
    String timeFilter = 'all',
    int limit = pageSize,
    bool forceRefresh = false,
  }) async {
    if (_status == EmissionProviderStatus.loading && !forceRefresh) {
      return;
    }

    if (!forceRefresh &&
        _currentUserId == userId &&
        _status == EmissionProviderStatus.loaded &&
        _cache.containsKey('${userId}_$timeFilter')) {
      _entries = _cache['${userId}_$timeFilter'] ?? [];
      return;
    }

    try {
      _status = EmissionProviderStatus.loading;
      _error = null;
      _currentUserId = userId;
      _lastDocument = null;
      _hasMoreData = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      await _emissionsSubscription?.cancel();

      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('entries')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .limit(limit);

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last;
        _entries = snapshot.docs
            .map((doc) => EmissionEntry.fromDocument(doc))
            .toList();

        _entries.sort((a, b) => b.date.compareTo(a.date));
        _cache['${userId}_$timeFilter'] = List.from(_entries);
      } else {
        _entries = [];
        _hasMoreData = false;
      }

      _status = EmissionProviderStatus.loaded;
      _lastSync = DateTime.now();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Error loading emissions: $e');
      _status = EmissionProviderStatus.error;
      _error = 'Error loading emissions: $e';

      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      if (e.toString().contains('network')) {
        Future.delayed(const Duration(seconds: 5), () {
          if (_status == EmissionProviderStatus.error) {
            loadUserEmissions(userId, timeFilter: timeFilter, limit: limit);
          }
        });
      }
    }
  }

  Future<void> loadMoreEmissions(
    String userId, {
    String timeFilter = 'all',
    int limit = pageSize,
  }) async {
    if (!_hasMoreData || _lastDocument == null || loading) return;

    try {
      _status = EmissionProviderStatus.loading;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('entries')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .startAfterDocument(_lastDocument!)
          .limit(limit);

      final snapshot = await query.get();
      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last;
        final newEntries = snapshot.docs
            .map((doc) => EmissionEntry.fromDocument(doc))
            .toList();

        _entries.addAll(newEntries);

        final cacheKey = '${userId}_$timeFilter';
        _cache[cacheKey] = List.from(_entries);
      } else {
        _hasMoreData = false;
      }

      _status = EmissionProviderStatus.loaded;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    } catch (e) {
      _error = 'Error loading more emissions: $e';
      _status = EmissionProviderStatus.error;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }

  void _clearCache() {
    _cache.clear();
  }

  // FIXED: Changed return type from void to Future<bool>
  Future<bool> addEmissionEntry(EmissionEntry entry) async {
    try {
      debugPrint('📝 EmissionProvider: Adding emission entry...');

      _status = EmissionProviderStatus.loading;
      _error = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      await _emissionService.addEmissionEntry(entry);
      debugPrint('✅ EmissionProvider: Entry added to service successfully');

      _clearCache();
      await loadUserEmissions(_currentUserId ?? entry.userId,
          forceRefresh: true);

      debugPrint('✅ EmissionProvider: Entry added and data refreshed');
      return true; // Return success
    } catch (e) {
      debugPrint('❌ EmissionProvider: Error adding emission entry: $e');

      _status = EmissionProviderStatus.error;
      _error = 'Error adding emission entry: $e';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      return false; // Return failure
    }
  }

  // FIXED: Changed return type from void to Future<bool>
  Future<bool> updateEmissionEntry(EmissionEntry entry) async {
    try {
      debugPrint('📝 EmissionProvider: Updating emission entry...');

      _status = EmissionProviderStatus.loading;
      _error = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      final oldEntryIndex = _entries.indexWhere((e) => e.id == entry.id);
      final oldEntry = oldEntryIndex != -1 ? _entries[oldEntryIndex] : null;

      // Optimistic update
      if (oldEntryIndex != -1) {
        _entries[oldEntryIndex] = entry;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });
      }

      try {
        await _emissionService.updateEmissionEntry(entry);
        debugPrint('✅ EmissionProvider: Entry updated in service successfully');

        _status = EmissionProviderStatus.loaded;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });

        debugPrint('✅ EmissionProvider: Entry updated successfully');
        return true; // Return success
      } catch (e) {
        // Revert optimistic update on failure
        if (oldEntry != null && oldEntryIndex != -1) {
          _entries[oldEntryIndex] = oldEntry;
        }
        rethrow;
      }
    } catch (e) {
      debugPrint('❌ EmissionProvider: Error updating emission entry: $e');

      _status = EmissionProviderStatus.error;
      _error = 'Error updating emission entry: $e';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      return false; // Return failure
    }
  }

  // FIXED: Changed return type from void to Future<bool>
  Future<bool> deleteEmissionEntry(String entryId) async {
    try {
      debugPrint('🗑️ EmissionProvider: Deleting emission entry...');

      _status = EmissionProviderStatus.loading;
      _error = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      final deletedEntry = _entries.firstWhere((e) => e.id == entryId);
      final entryIndex = _entries.indexOf(deletedEntry);

      // Optimistic delete
      _entries.removeWhere((e) => e.id == entryId);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      try {
        await _emissionService.deleteEmissionEntry(entryId);
        debugPrint(
            '✅ EmissionProvider: Entry deleted from service successfully');

        _status = EmissionProviderStatus.loaded;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });

        debugPrint('✅ EmissionProvider: Entry deleted successfully');
        return true; // Return success
      } catch (e) {
        // Revert optimistic delete on failure
        if (entryIndex >= 0) {
          _entries.insert(entryIndex, deletedEntry);
        }
        rethrow;
      }
    } catch (e) {
      debugPrint('❌ EmissionProvider: Error deleting emission entry: $e');

      _status = EmissionProviderStatus.error;
      _error = 'Error deleting emission entry: $e';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      return false; // Return failure
    }
  }

  // FIXED: Changed return type from void to Future<bool>
  Future<bool> generateEcoTips() async {
    try {
      debugPrint('💡 EmissionProvider: Generating eco tips...');

      _status = EmissionProviderStatus.loading;
      _error = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      if (_entries.isNotEmpty) {
        const maxRetries = 3;
        int retryCount = 0;
        String? tips;

        while (retryCount < maxRetries && tips == null) {
          try {
            tips = await _emissionService.generateEcoTips(_entries);
          } catch (e) {
            retryCount++;
            if (retryCount == maxRetries) rethrow;
            await Future.delayed(Duration(seconds: retryCount * 2));
          }
        }

        _ecoTips = tips;
      } else {
        _ecoTips =
            "Add some emission entries to get personalized eco-friendly tips!";
      }

      _status = EmissionProviderStatus.loaded;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      debugPrint('✅ EmissionProvider: Eco tips generated successfully');
      return true; // Return success
    } catch (e) {
      debugPrint('❌ EmissionProvider: Error generating eco tips: $e');

      _status = EmissionProviderStatus.error;
      _error = 'Error generating eco tips: $e';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      return false; // Return failure
    }
  }

  void clearError() {
    _error = null;
    if (_status == EmissionProviderStatus.error) {
      _status = _entries.isEmpty
          ? EmissionProviderStatus.initial
          : EmissionProviderStatus.loaded;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  Future<void> refresh() async {
    if (_currentUserId != null) {
      await loadUserEmissions(_currentUserId!, forceRefresh: true);
    }
  }
}
