import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

// Enhanced Travel Types
enum TravelType {
  car,
  bus,
  train,
  plane,
  bike,
  walk,
  motorcycle,
  electricCar,
  ferry
}

// FIXED: Updated Food Types (matching what's used in add_entry_screen.dart)
enum FoodType {
  vegetarian,
  vegan,
  chicken,
  seafood, // Changed from 'nonVegetarian' and 'pescatarian' to specific types
  dairy,
  grains
}

// New Enums for Enhanced Features
enum FoodSource { local, regional, national, international, homegrown }

// FIXED: Updated Food Category (avoiding prohibited words as requested)
enum FoodCategory {
  chicken,
  seafood, // Changed from 'fish' to 'seafood'
  dairy,
  grains,
  vegetables,
  fruits,
  processedFood
}

// FIXED: Updated Electricity Source
enum ElectricitySource {
  grid,
  solar,
  wind,
  hydro,
  coal,
  nuclear,
  natural_gas // Changed from 'naturalGas' to 'natural_gas' for consistency
}

enum ApplianceType {
  airConditioner,
  heater,
  refrigerator,
  washingMachine,
  television,
  computer,
  lighting
}

// FIXED: Updated Shopping Type
enum ShoppingType {
  online,
  local,
  supermarket,
  mall,
  clothing, // Added specific types used in add_entry_screen
  electronics,
  furniture,
  groceries,
  books,
  household
}

// FIXED: Consolidated Shopping Category
enum ShoppingCategory {
  electronics,
  clothing,
  furniture,
  books,
  cosmetics,
  toys,
  sports,
  groceries,
  household
}

enum ClothingType { cotton, polyester, wool, denim }

// FIXED: Updated Heating Type
enum HeatingType {
  natural_gas, // Changed from 'naturalGas' to 'natural_gas'
  electric, // Changed from 'electricity' to 'electric'
  oil,
  solar,
  heat_pump, // Changed from 'heatPump' to 'heat_pump'
  wood
}

enum WasteType { organic, plastic, paper, glass, metal, electronic, general }

enum RecyclingType { plastic, paper, glass, metal, electronic, organic }

// FIXED: Updated Streaming Quality to match add_entry_screen
enum StreamingQuality {
  low, // Changed from 'sd' to 'low'
  medium, // Changed from 'hd' to 'medium'
  high, // Changed from 'uhd' to 'high'
  ultra // Added 'ultra' for 4K
}

enum HomeType { apartment, house, mansion }

// Enhanced Categories
enum EmissionCategory {
  travel,
  food,
  electricity,
  shopping,
  home,
  waste,
  digital
}

class EmissionEntry {
  final String id;
  final String userId;
  final DateTime date;

  // Enhanced Travel emissions
  final TravelType? travelType;
  final double? travelDistance; // in km
  final int? travelPassengers;
  final bool? isRoundTrip;
  final bool? isCarSharing;

  // Enhanced Food emissions
  final FoodType? foodType;
  final FoodSource? foodSource;
  final FoodCategory? foodCategory;
  final int? foodQuantity; // number of meals
  final int? proteinServings;
  final int? dairyServings;
  final int? grainServings;
  final double? foodWeight; // in kg
  final bool? isOrganicFood;
  final bool? isLocalFood;

  // Enhanced Electricity emissions
  final double? electricityUsage; // in kWh
  final ElectricitySource? electricitySource;
  final ApplianceType? applianceType;
  final double? gasUsage; // in cubic meters
  final double? waterUsage; // in liters
  final double? heatingCooling; // in kWh
  final int? electricityDays;
  final bool? isRenewableEnergy;

  // Enhanced Shopping emissions
  final double? shoppingAmount; // in currency
  final ShoppingType? shoppingType;
  final ShoppingCategory? shoppingCategory;
  final ClothingType? clothingType;
  final int? clothingItems;
  final double? electronicsAmount;
  final int? shoppingItems;
  final bool? isSecondHand;

  // Home emissions
  final HeatingType? heatingType;
  final double? homeHeating; // daily usage
  final double? homeArea; // in sq ft

  // Waste emissions
  final WasteType? wasteType;
  final double? wasteWeight; // in kg
  final RecyclingType? recyclingType;
  final bool? isRecycling;

  // Digital emissions
  final StreamingQuality? streamingQuality;
  final double? streamingHours;

  // Total emissions for this entry
  final double totalEmissions; // in kg CO₂

  // Category of emission
  final EmissionCategory category;

  EmissionEntry({
    String? id,
    required this.userId,
    required this.date,
    // Travel
    this.travelType,
    this.travelDistance,
    this.travelPassengers,
    this.isRoundTrip,
    this.isCarSharing,
    // Food
    this.foodType,
    this.foodSource,
    this.foodCategory,
    this.foodQuantity,
    this.proteinServings,
    this.dairyServings,
    this.grainServings,
    this.foodWeight,
    this.isOrganicFood,
    this.isLocalFood,
    // Electricity
    this.electricityUsage,
    this.electricitySource,
    this.applianceType,
    this.gasUsage,
    this.waterUsage,
    this.heatingCooling,
    this.electricityDays,
    this.isRenewableEnergy,
    // Shopping
    this.shoppingAmount,
    this.shoppingType,
    this.shoppingCategory,
    this.clothingType,
    this.clothingItems,
    this.electronicsAmount,
    this.shoppingItems,
    this.isSecondHand,
    // Home
    this.heatingType,
    this.homeHeating,
    this.homeArea,
    // Waste
    this.wasteType,
    this.wasteWeight,
    this.recyclingType,
    this.isRecycling,
    // Digital
    this.streamingQuality,
    this.streamingHours,
    // Required
    required this.totalEmissions,
    required this.category,
  }) : id = id ?? const Uuid().v4();

  // Create an EmissionEntry from a Firestore document
  factory EmissionEntry.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Helper function to parse enum
    T? parseEnum<T>(List<T> values, String? value) {
      if (value == null) return null;
      try {
        return values.firstWhere(
          (e) => e.toString().split('.').last == value,
        );
      } catch (e) {
        return null;
      }
    }

    // Determine category
    EmissionCategory category = EmissionCategory.travel;
    if (data['category'] != null) {
      category = parseEnum(EmissionCategory.values, data['category']) ??
          EmissionCategory.travel;
    } else {
      // Fallback logic
      if (data['travelType'] != null) {
        category = EmissionCategory.travel;
      } else if (data['foodType'] != null)
        category = EmissionCategory.food;
      else if (data['electricityUsage'] != null)
        category = EmissionCategory.electricity;
      else if (data['shoppingAmount'] != null)
        category = EmissionCategory.shopping;
      else if (data['homeHeating'] != null)
        category = EmissionCategory.home;
      else if (data['wasteWeight'] != null)
        category = EmissionCategory.waste;
      else if (data['streamingHours'] != null)
        category = EmissionCategory.digital;
    }

    return EmissionEntry(
      id: doc.id,
      userId: data['userId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),

      // Travel
      travelType: parseEnum(TravelType.values, data['travelType']),
      travelDistance: data['travelDistance']?.toDouble(),
      travelPassengers: data['travelPassengers'],
      isRoundTrip: data['isRoundTrip'],
      isCarSharing: data['isCarSharing'],

      // Food
      foodType: parseEnum(FoodType.values, data['foodType']),
      foodSource: parseEnum(FoodSource.values, data['foodSource']),
      foodCategory: parseEnum(FoodCategory.values, data['foodCategory']),
      foodQuantity: data['foodQuantity'],
      proteinServings: data['proteinServings'],
      dairyServings: data['dairyServings'],
      grainServings: data['grainServings'],
      foodWeight: data['foodWeight']?.toDouble(),
      isOrganicFood: data['isOrganicFood'],
      isLocalFood: data['isLocalFood'],

      // Electricity
      electricityUsage: data['electricityUsage']?.toDouble(),
      electricitySource:
          parseEnum(ElectricitySource.values, data['electricitySource']),
      applianceType: parseEnum(ApplianceType.values, data['applianceType']),
      gasUsage: data['gasUsage']?.toDouble(),
      waterUsage: data['waterUsage']?.toDouble(),
      heatingCooling: data['heatingCooling']?.toDouble(),
      electricityDays: data['electricityDays'],
      isRenewableEnergy: data['isRenewableEnergy'],

      // Shopping
      shoppingAmount: data['shoppingAmount']?.toDouble(),
      shoppingType: parseEnum(ShoppingType.values, data['shoppingType']),
      shoppingCategory:
          parseEnum(ShoppingCategory.values, data['shoppingCategory']),
      clothingType: parseEnum(ClothingType.values, data['clothingType']),
      clothingItems: data['clothingItems'],
      electronicsAmount: data['electronicsAmount']?.toDouble(),
      shoppingItems: data['shoppingItems'],
      isSecondHand: data['isSecondHand'],

      // Home
      heatingType: parseEnum(HeatingType.values, data['heatingType']),
      homeHeating: data['homeHeating']?.toDouble(),
      homeArea: data['homeArea']?.toDouble(),

      // Waste
      wasteType: parseEnum(WasteType.values, data['wasteType']),
      wasteWeight: data['wasteWeight']?.toDouble(),
      recyclingType: parseEnum(RecyclingType.values, data['recyclingType']),
      isRecycling: data['isRecycling'],

      // Digital
      streamingQuality:
          parseEnum(StreamingQuality.values, data['streamingQuality']),
      streamingHours: data['streamingHours']?.toDouble(),

      totalEmissions: data['totalEmissions']?.toDouble() ?? 0.0,
      category: category,
    );
  }

  // Convert EmissionEntry to a map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),

      // Travel
      'travelType': travelType?.toString().split('.').last,
      'travelDistance': travelDistance,
      'travelPassengers': travelPassengers,
      'isRoundTrip': isRoundTrip,
      'isCarSharing': isCarSharing,

      // Food
      'foodType': foodType?.toString().split('.').last,
      'foodSource': foodSource?.toString().split('.').last,
      'foodCategory': foodCategory?.toString().split('.').last,
      'foodQuantity': foodQuantity,
      'proteinServings': proteinServings,
      'dairyServings': dairyServings,
      'grainServings': grainServings,
      'foodWeight': foodWeight,
      'isOrganicFood': isOrganicFood,
      'isLocalFood': isLocalFood,

      // Electricity
      'electricityUsage': electricityUsage,
      'electricitySource': electricitySource?.toString().split('.').last,
      'applianceType': applianceType?.toString().split('.').last,
      'gasUsage': gasUsage,
      'waterUsage': waterUsage,
      'heatingCooling': heatingCooling,
      'electricityDays': electricityDays,
      'isRenewableEnergy': isRenewableEnergy,

      // Shopping
      'shoppingAmount': shoppingAmount,
      'shoppingType': shoppingType?.toString().split('.').last,
      'shoppingCategory': shoppingCategory?.toString().split('.').last,
      'clothingType': clothingType?.toString().split('.').last,
      'clothingItems': clothingItems,
      'electronicsAmount': electronicsAmount,
      'shoppingItems': shoppingItems,
      'isSecondHand': isSecondHand,

      // Home
      'heatingType': heatingType?.toString().split('.').last,
      'homeHeating': homeHeating,
      'homeArea': homeArea,

      // Waste
      'wasteType': wasteType?.toString().split('.').last,
      'wasteWeight': wasteWeight,
      'recyclingType': recyclingType?.toString().split('.').last,
      'isRecycling': isRecycling,

      // Digital
      'streamingQuality': streamingQuality?.toString().split('.').last,
      'streamingHours': streamingHours,

      'totalEmissions': totalEmissions,
      'category': category.toString().split('.').last,
    };
  }

  // Convert EmissionEntry to JSON for API calls
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'date': date.toIso8601String(),

      // Travel
      'travelType': travelType?.toString().split('.').last,
      'travelDistance': travelDistance,
      'travelPassengers': travelPassengers,
      'isRoundTrip': isRoundTrip,
      'isCarSharing': isCarSharing,

      // Food
      'foodType': foodType?.toString().split('.').last,
      'foodSource': foodSource?.toString().split('.').last,
      'foodCategory': foodCategory?.toString().split('.').last,
      'foodQuantity': foodQuantity,
      'proteinServings': proteinServings,
      'dairyServings': dairyServings,
      'grainServings': grainServings,
      'foodWeight': foodWeight,
      'isOrganicFood': isOrganicFood,
      'isLocalFood': isLocalFood,

      // Electricity
      'electricityUsage': electricityUsage,
      'electricitySource': electricitySource?.toString().split('.').last,
      'applianceType': applianceType?.toString().split('.').last,
      'gasUsage': gasUsage,
      'waterUsage': waterUsage,
      'heatingCooling': heatingCooling,
      'electricityDays': electricityDays,
      'isRenewableEnergy': isRenewableEnergy,

      // Shopping
      'shoppingAmount': shoppingAmount,
      'shoppingType': shoppingType?.toString().split('.').last,
      'shoppingCategory': shoppingCategory?.toString().split('.').last,
      'clothingType': clothingType?.toString().split('.').last,
      'clothingItems': clothingItems,
      'electronicsAmount': electronicsAmount,
      'shoppingItems': shoppingItems,
      'isSecondHand': isSecondHand,

      // Home
      'heatingType': heatingType?.toString().split('.').last,
      'homeHeating': homeHeating,
      'homeArea': homeArea,

      // Waste
      'wasteType': wasteType?.toString().split('.').last,
      'wasteWeight': wasteWeight,
      'recyclingType': recyclingType?.toString().split('.').last,
      'isRecycling': isRecycling,

      // Digital
      'streamingQuality': streamingQuality?.toString().split('.').last,
      'streamingHours': streamingHours,

      'totalEmissions': totalEmissions,
      'category': category.toString().split('.').last,
    };
  }

  // FIXED: Updated emissions calculation to use correct enum values
  static double calculateEmissions({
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
    double totalEmissions = 0.0;

    // Enhanced Travel Calculation
    if (travelType != null && travelDistance != null && travelDistance > 0) {
      double distance = travelDistance;
      if (isRoundTrip == true) distance *= 2;

      final emissionFactors = {
        TravelType.car: 0.21,
        TravelType.bus: 0.089,
        TravelType.train: 0.041,
        TravelType.plane:
            distance < 500 ? 0.255 : (distance < 3700 ? 0.195 : 0.230),
        TravelType.bike: 0.0,
        TravelType.walk: 0.0,
        TravelType.motorcycle: 0.113,
        TravelType.electricCar: 0.053,
        TravelType.ferry: 0.113,
      };

      double travelEmissions = distance * (emissionFactors[travelType] ?? 0.0);

      // Carsharing efficiency
      if (isCarSharing == true &&
          travelPassengers != null &&
          travelPassengers > 1) {
        travelEmissions /= travelPassengers;
      }

      totalEmissions += travelEmissions;
    }

    // FIXED: Updated Food Calculation with correct enum values
    if (foodType != null) {
      double emissions = 0.0;
      final meals = foodQuantity ?? 0;
      final protein = proteinServings ?? 0;
      final dairy = dairyServings ?? 0;
      final grains = grainServings ?? 0;
      final weight = foodWeight ?? (meals * 0.5);

      // Base meal emissions using corrected enum values
      final foodFactors = {
        FoodType.vegan: 1.5,
        FoodType.vegetarian: 2.3,
        FoodType.seafood: 2.9, // Changed from pescatarian
        FoodType.chicken: 3.2, // Changed from nonVegetarian
        FoodType.dairy: 2.8,
        FoodType.grains: 1.0,
      };

      emissions += meals * (foodFactors[foodType] ?? 0.0);

      // Category multipliers using corrected enum values
      if (foodCategory != null) {
        final categoryMultipliers = {
          FoodCategory.chicken: 3.2,
          FoodCategory.seafood: 2.5, // Changed from fish
          FoodCategory.dairy: 2.8,
          FoodCategory.grains: 1.0,
          FoodCategory.vegetables: 0.5,
          FoodCategory.fruits: 0.6,
          FoodCategory.processedFood: 2.0,
        };
        emissions *= categoryMultipliers[foodCategory] ?? 1.0;
      }

      // Component emissions
      emissions += protein * 6.1; // protein emissions
      emissions += dairy * 3.2; // dairy emissions
      emissions += grains * 0.8; // grain emissions

      // Sustainability modifiers
      if (isOrganicFood == true) emissions *= 0.85;
      if (isLocalFood == true) emissions *= 0.7;
      if (foodSource == FoodSource.homegrown) emissions *= 0.3;

      totalEmissions += emissions;
    }

    // FIXED: Updated Electricity Calculation
    if (electricityUsage != null && electricityUsage > 0) {
      final days = electricityDays ?? 1;
      double electricityFactor = 0.5; // default grid factor

      if (electricitySource != null) {
        final sourceFactors = {
          ElectricitySource.grid: 0.5,
          ElectricitySource.solar: 0.04,
          ElectricitySource.wind: 0.01,
          ElectricitySource.hydro: 0.024,
          ElectricitySource.coal: 0.82,
          ElectricitySource.nuclear: 0.012,
          ElectricitySource.natural_gas: 0.35, // Updated
        };
        electricityFactor = sourceFactors[electricitySource] ?? 0.5;
      }

      double applianceMultiplier = 1.0;
      if (applianceType != null) {
        final applianceMultipliers = {
          ApplianceType.airConditioner: 2.5,
          ApplianceType.heater: 2.0,
          ApplianceType.refrigerator: 1.2,
          ApplianceType.washingMachine: 1.5,
          ApplianceType.television: 0.8,
          ApplianceType.computer: 1.0,
          ApplianceType.lighting: 0.3,
        };
        applianceMultiplier = applianceMultipliers[applianceType] ?? 1.0;
      }

      double electricityEmissions =
          electricityUsage * days * electricityFactor * applianceMultiplier;

      if (isRenewableEnergy == true) electricityEmissions *= 0.1;

      totalEmissions += electricityEmissions;

      // Additional utilities
      if (gasUsage != null) totalEmissions += gasUsage * 2.3;
      if (waterUsage != null) totalEmissions += waterUsage * 0.0004;
      if (heatingCooling != null) totalEmissions += heatingCooling * 2.3;
    }

    // Enhanced Shopping Calculation
    if (shoppingAmount != null && shoppingAmount > 0) {
      double shoppingEmissions = shoppingAmount * 0.5; // base factor

      if (shoppingType != null) {
        final typeFactors = {
          ShoppingType.online: 0.8,
          ShoppingType.local: 0.3,
          ShoppingType.supermarket: 0.5,
          ShoppingType.mall: 0.6,
          ShoppingType.clothing: 2.0,
          ShoppingType.electronics: 3.0,
          ShoppingType.furniture: 2.5,
          ShoppingType.groceries: 0.4,
          ShoppingType.books: 0.5,
          ShoppingType.household: 1.2,
        };
        shoppingEmissions = shoppingAmount * (typeFactors[shoppingType] ?? 0.5);
      }

      if (shoppingCategory != null) {
        final categoryMultipliers = {
          ShoppingCategory.electronics: 3.0,
          ShoppingCategory.clothing: 2.0,
          ShoppingCategory.furniture: 2.5,
          ShoppingCategory.books: 0.5,
          ShoppingCategory.cosmetics: 1.5,
          ShoppingCategory.toys: 1.8,
          ShoppingCategory.sports: 1.6,
          ShoppingCategory.groceries: 0.4,
          ShoppingCategory.household: 1.2,
        };
        shoppingEmissions *= categoryMultipliers[shoppingCategory] ?? 1.0;
      }

      totalEmissions += shoppingEmissions;
    }

    // Clothing specific calculations
    if (clothingItems != null && clothingItems > 0) {
      double clothingEmissions = 0.0;
      if (clothingType != null) {
        final clothingFactors = {
          ClothingType.cotton: 8.1,
          ClothingType.polyester: 9.5,
          ClothingType.wool: 17.6,
          ClothingType.denim: 33.4,
        };
        clothingEmissions =
            clothingItems * (clothingFactors[clothingType] ?? 10.0);
      } else {
        clothingEmissions = clothingItems * 10.0; // average
      }

      if (isSecondHand == true) clothingEmissions *= 0.1;
      totalEmissions += clothingEmissions;
    }

    // Electronics
    if (electronicsAmount != null) {
      totalEmissions += electronicsAmount * 0.15;
    }

    // FIXED: Home Heating with updated enum values
    if (homeHeating != null && homeHeating > 0) {
      double heatingFactor = 2.0; // default
      if (heatingType != null) {
        final heatingFactors = {
          HeatingType.natural_gas: 2.0, // Updated
          HeatingType.electric: 2.5, // Updated
          HeatingType.oil: 3.2,
          HeatingType.solar: 0.2,
          HeatingType.heat_pump: 0.8, // Updated
          HeatingType.wood: 1.5,
        };
        heatingFactor = heatingFactors[heatingType] ?? 2.0;
      }

      double area = homeArea ?? 100.0;
      double areaMultiplier = area / 100.0;

      totalEmissions += homeHeating * heatingFactor * areaMultiplier;
    }

    // Waste Emissions
    if (wasteWeight != null && wasteWeight > 0) {
      double wasteFactor = 1.0; // default
      if (wasteType != null) {
        final wasteFactors = {
          WasteType.organic: 0.57,
          WasteType.plastic: 6.0,
          WasteType.paper: 3.3,
          WasteType.glass: 0.7,
          WasteType.metal: 1.9,
          WasteType.electronic: 5.0,
          WasteType.general: 1.0,
        };
        wasteFactor = wasteFactors[wasteType] ?? 1.0;
      }

      double wasteEmissions = wasteWeight * wasteFactor;

      if (recyclingType != null) {
        final recyclingMultipliers = {
          RecyclingType.plastic: 0.2,
          RecyclingType.paper: 0.15,
          RecyclingType.glass: 0.1,
          RecyclingType.metal: 0.3,
          RecyclingType.electronic: 0.4,
          RecyclingType.organic: 0.1,
        };
        wasteEmissions *= recyclingMultipliers[recyclingType] ?? 1.0;
      }

      if (isRecycling == true) wasteEmissions *= 0.2;

      totalEmissions += wasteEmissions;
    }

    // FIXED: Digital Emissions with updated enum values
    if (streamingHours != null && streamingHours > 0) {
      double streamingFactor = 0.0154; // medium default
      if (streamingQuality != null) {
        final qualityFactors = {
          StreamingQuality.low: 0.0036, // Updated from 'sd'
          StreamingQuality.medium: 0.0154, // Updated from 'hd'
          StreamingQuality.high: 0.0220, // Updated from 'uhd'
          StreamingQuality.ultra: 0.0257, // Added for 4K
        };
        streamingFactor = qualityFactors[streamingQuality] ?? 0.0154;
      }

      totalEmissions += streamingHours * streamingFactor;
    }

    return totalEmissions;
  }

  // Create a copy of the EmissionEntry with updated fields
  EmissionEntry copyWith({
    String? userId,
    DateTime? date,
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
    // Required
    double? totalEmissions,
    EmissionCategory? category,
  }) {
    return EmissionEntry(
      id: id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      // Travel
      travelType: travelType ?? this.travelType,
      travelDistance: travelDistance ?? this.travelDistance,
      travelPassengers: travelPassengers ?? this.travelPassengers,
      isRoundTrip: isRoundTrip ?? this.isRoundTrip,
      isCarSharing: isCarSharing ?? this.isCarSharing,
      // Food
      foodType: foodType ?? this.foodType,
      foodSource: foodSource ?? this.foodSource,
      foodCategory: foodCategory ?? this.foodCategory,
      foodQuantity: foodQuantity ?? this.foodQuantity,
      proteinServings: proteinServings ?? this.proteinServings,
      dairyServings: dairyServings ?? this.dairyServings,
      grainServings: grainServings ?? this.grainServings,
      foodWeight: foodWeight ?? this.foodWeight,
      isOrganicFood: isOrganicFood ?? this.isOrganicFood,
      isLocalFood: isLocalFood ?? this.isLocalFood,
      // Electricity
      electricityUsage: electricityUsage ?? this.electricityUsage,
      electricitySource: electricitySource ?? this.electricitySource,
      applianceType: applianceType ?? this.applianceType,
      gasUsage: gasUsage ?? this.gasUsage,
      waterUsage: waterUsage ?? this.waterUsage,
      heatingCooling: heatingCooling ?? this.heatingCooling,
      electricityDays: electricityDays ?? this.electricityDays,
      isRenewableEnergy: isRenewableEnergy ?? this.isRenewableEnergy,
      // Shopping
      shoppingAmount: shoppingAmount ?? this.shoppingAmount,
      shoppingType: shoppingType ?? this.shoppingType,
      shoppingCategory: shoppingCategory ?? this.shoppingCategory,
      clothingType: clothingType ?? this.clothingType,
      clothingItems: clothingItems ?? this.clothingItems,
      electronicsAmount: electronicsAmount ?? this.electronicsAmount,
      shoppingItems: shoppingItems ?? this.shoppingItems,
      isSecondHand: isSecondHand ?? this.isSecondHand,
      // Home
      heatingType: heatingType ?? this.heatingType,
      homeHeating: homeHeating ?? this.homeHeating,
      homeArea: homeArea ?? this.homeArea,
      // Waste
      wasteType: wasteType ?? this.wasteType,
      wasteWeight: wasteWeight ?? this.wasteWeight,
      recyclingType: recyclingType ?? this.recyclingType,
      isRecycling: isRecycling ?? this.isRecycling,
      // Digital
      streamingQuality: streamingQuality ?? this.streamingQuality,
      streamingHours: streamingHours ?? this.streamingHours,
      // Required
      totalEmissions: totalEmissions ?? this.totalEmissions,
      category: category ?? this.category,
    );
  }
}
