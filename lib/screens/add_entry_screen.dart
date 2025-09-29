import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../models/emission_entry.dart';
import '../providers/auth_provider.dart';
import '../providers/emission_provider.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class AddEntryScreen extends StatefulWidget {
  final EmissionEntry? entryToEdit;

  const AddEntryScreen({super.key, this.entryToEdit});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TabController _tabController;

  // Controllers
  final _travelDistanceController = TextEditingController();
  final _travelPassengersController = TextEditingController();
  final _foodQuantityController = TextEditingController();
  final _proteinServingsController = TextEditingController();
  final _dairyServingsController = TextEditingController();
  final _grainServingsController = TextEditingController();
  final _foodWeightController = TextEditingController();
  final _electricityUsageController = TextEditingController();
  final _electricityDaysController = TextEditingController();
  final _gasUsageController = TextEditingController();
  final _waterUsageController = TextEditingController();
  final _heatingCoolingController = TextEditingController();
  final _shoppingAmountController = TextEditingController();
  final _clothingItemsController = TextEditingController();
  final _electronicsAmountController = TextEditingController();
  final _shoppingItemsController = TextEditingController();
  final _homeHeatingController = TextEditingController();
  final _homeAreaController = TextEditingController();
  final _wasteWeightController = TextEditingController();
  final _streamingHoursController = TextEditingController();

  // Selected values
  DateTime _selectedDate = DateTime.now();
  TravelType? _selectedTravelType;
  FoodType? _selectedFoodType;
  FoodSource? _selectedFoodSource;
  FoodCategory? _selectedFoodCategory;
  ElectricitySource? _selectedElectricitySource;
  ApplianceType? _selectedApplianceType;
  ShoppingType? _selectedShoppingType;
  ShoppingCategory? _selectedShoppingCategory;
  ClothingType? _selectedClothingType;
  HeatingType? _selectedHeatingType;
  WasteType? _selectedWasteType;
  RecyclingType? _selectedRecyclingType;
  StreamingQuality? _selectedStreamingQuality;

  // Boolean flags
  bool _isRoundTrip = false;
  bool _isCarSharing = false;
  bool _isOrganicFood = false;
  bool _isLocalFood = false;
  bool _isRenewableEnergy = false;
  bool _isSecondHand = false;
  bool _isRecycling = false;

  // Loading state and calculated emissions
  bool _isLoading = false;
  double _calculatedEmissions = 0.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);

    // Initialize with edit data if provided
    if (widget.entryToEdit != null) {
      _initializeEditData();
    }

    // Initial calculation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateCalculatedEmissions();
    });
  }

  void _initializeEditData() {
    final entry = widget.entryToEdit!;

    _selectedDate = entry.date;

    // Travel data
    _selectedTravelType = entry.travelType;
    _travelDistanceController.text = entry.travelDistance?.toString() ?? '';
    _travelPassengersController.text = entry.travelPassengers?.toString() ?? '';
    _isRoundTrip = entry.isRoundTrip ?? false;
    _isCarSharing = entry.isCarSharing ?? false;

    // Food data
    _selectedFoodType = entry.foodType;
    _selectedFoodSource = entry.foodSource;
    _selectedFoodCategory = entry.foodCategory;
    _foodQuantityController.text = entry.foodQuantity?.toString() ?? '';
    _proteinServingsController.text = entry.proteinServings?.toString() ?? '';
    _dairyServingsController.text = entry.dairyServings?.toString() ?? '';
    _grainServingsController.text = entry.grainServings?.toString() ?? '';
    _foodWeightController.text = entry.foodWeight?.toString() ?? '';
    _isOrganicFood = entry.isOrganicFood ?? false;
    _isLocalFood = entry.isLocalFood ?? false;

    // Electricity data
    _selectedElectricitySource = entry.electricitySource;
    _selectedApplianceType = entry.applianceType;
    _electricityUsageController.text = entry.electricityUsage?.toString() ?? '';
    _electricityDaysController.text = entry.electricityDays?.toString() ?? '';
    _gasUsageController.text = entry.gasUsage?.toString() ?? '';
    _waterUsageController.text = entry.waterUsage?.toString() ?? '';
    _heatingCoolingController.text = entry.heatingCooling?.toString() ?? '';
    _isRenewableEnergy = entry.isRenewableEnergy ?? false;

    // Shopping data
    _selectedShoppingType = entry.shoppingType;
    _selectedShoppingCategory = entry.shoppingCategory;
    _selectedClothingType = entry.clothingType;
    _shoppingAmountController.text = entry.shoppingAmount?.toString() ?? '';
    _clothingItemsController.text = entry.clothingItems?.toString() ?? '';
    _electronicsAmountController.text =
        entry.electronicsAmount?.toString() ?? '';
    _shoppingItemsController.text = entry.shoppingItems?.toString() ?? '';
    _isSecondHand = entry.isSecondHand ?? false;

    // Home data
    _selectedHeatingType = entry.heatingType;
    _homeHeatingController.text = entry.homeHeating?.toString() ?? '';
    _homeAreaController.text = entry.homeArea?.toString() ?? '';

    // Waste data
    _selectedWasteType = entry.wasteType;
    _selectedRecyclingType = entry.recyclingType;
    _wasteWeightController.text = entry.wasteWeight?.toString() ?? '';
    _isRecycling = entry.isRecycling ?? false;

    // Digital data
    _selectedStreamingQuality = entry.streamingQuality;
    _streamingHoursController.text = entry.streamingHours?.toString() ?? '';
  }

  @override
  void dispose() {
    _tabController.dispose();
    _travelDistanceController.dispose();
    _travelPassengersController.dispose();
    _foodQuantityController.dispose();
    _proteinServingsController.dispose();
    _dairyServingsController.dispose();
    _grainServingsController.dispose();
    _foodWeightController.dispose();
    _electricityUsageController.dispose();
    _electricityDaysController.dispose();
    _gasUsageController.dispose();
    _waterUsageController.dispose();
    _heatingCoolingController.dispose();
    _shoppingAmountController.dispose();
    _clothingItemsController.dispose();
    _electronicsAmountController.dispose();
    _shoppingItemsController.dispose();
    _homeHeatingController.dispose();
    _homeAreaController.dispose();
    _wasteWeightController.dispose();
    _streamingHoursController.dispose();
    super.dispose();
  }

  void _updateCalculatedEmissions() {
    if (!mounted) return;

    try {
      final emissionProvider =
          Provider.of<EmissionProvider>(context, listen: false);

      final emissions = emissionProvider.calculateEmissions(
        // Travel
        travelType: _selectedTravelType,
        travelDistance: _travelDistanceController.text.isNotEmpty
            ? double.tryParse(_travelDistanceController.text)
            : null,
        travelPassengers: _travelPassengersController.text.isNotEmpty
            ? int.tryParse(_travelPassengersController.text)
            : null,
        isRoundTrip: _isRoundTrip,
        isCarSharing: _isCarSharing,

        // Food
        foodType: _selectedFoodType,
        foodSource: _selectedFoodSource,
        foodCategory: _selectedFoodCategory,
        foodQuantity: _foodQuantityController.text.isNotEmpty
            ? int.tryParse(_foodQuantityController.text)
            : null,
        proteinServings: _proteinServingsController.text.isNotEmpty
            ? int.tryParse(_proteinServingsController.text)
            : null,
        dairyServings: _dairyServingsController.text.isNotEmpty
            ? int.tryParse(_dairyServingsController.text)
            : null,
        grainServings: _grainServingsController.text.isNotEmpty
            ? int.tryParse(_grainServingsController.text)
            : null,
        foodWeight: _foodWeightController.text.isNotEmpty
            ? double.tryParse(_foodWeightController.text)
            : null,
        isOrganicFood: _isOrganicFood,
        isLocalFood: _isLocalFood,

        // Electricity
        electricityUsage: _electricityUsageController.text.isNotEmpty
            ? double.tryParse(_electricityUsageController.text)
            : null,
        electricitySource: _selectedElectricitySource,
        applianceType: _selectedApplianceType,
        gasUsage: _gasUsageController.text.isNotEmpty
            ? double.tryParse(_gasUsageController.text)
            : null,
        waterUsage: _waterUsageController.text.isNotEmpty
            ? double.tryParse(_waterUsageController.text)
            : null,
        heatingCooling: _heatingCoolingController.text.isNotEmpty
            ? double.tryParse(_heatingCoolingController.text)
            : null,
        electricityDays: _electricityDaysController.text.isNotEmpty
            ? int.tryParse(_electricityDaysController.text)
            : null,
        isRenewableEnergy: _isRenewableEnergy,

        // Shopping
        shoppingAmount: _shoppingAmountController.text.isNotEmpty
            ? double.tryParse(_shoppingAmountController.text)
            : null,
        shoppingType: _selectedShoppingType,
        shoppingCategory: _selectedShoppingCategory,
        clothingType: _selectedClothingType,
        clothingItems: _clothingItemsController.text.isNotEmpty
            ? int.tryParse(_clothingItemsController.text)
            : null,
        electronicsAmount: _electronicsAmountController.text.isNotEmpty
            ? double.tryParse(_electronicsAmountController.text)
            : null,
        shoppingItems: _shoppingItemsController.text.isNotEmpty
            ? int.tryParse(_shoppingItemsController.text)
            : null,
        isSecondHand: _isSecondHand,

        // Home
        heatingType: _selectedHeatingType,
        homeHeating: _homeHeatingController.text.isNotEmpty
            ? double.tryParse(_homeHeatingController.text)
            : null,
        homeArea: _homeAreaController.text.isNotEmpty
            ? double.tryParse(_homeAreaController.text)
            : null,

        // Waste
        wasteType: _selectedWasteType,
        wasteWeight: _wasteWeightController.text.isNotEmpty
            ? double.tryParse(_wasteWeightController.text)
            : null,
        recyclingType: _selectedRecyclingType,
        isRecycling: _isRecycling,

        // Digital
        streamingQuality: _selectedStreamingQuality,
        streamingHours: _streamingHoursController.text.isNotEmpty
            ? double.tryParse(_streamingHoursController.text)
            : null,
      );

      if (mounted) {
        setState(() {
          _calculatedEmissions = emissions;
        });
      }
    } catch (e) {
      debugPrint('Error calculating emissions: $e');
      if (mounted) {
        setState(() {
          _calculatedEmissions = 0.0;
        });
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  EmissionCategory _determineCategory() {
    if (_selectedTravelType != null ||
        _travelDistanceController.text.isNotEmpty) {
      return EmissionCategory.travel;
    } else if (_selectedFoodType != null ||
        _foodQuantityController.text.isNotEmpty) {
      return EmissionCategory.food;
    } else if (_electricityUsageController.text.isNotEmpty) {
      return EmissionCategory.electricity;
    } else if (_shoppingAmountController.text.isNotEmpty) {
      return EmissionCategory.shopping;
    } else if (_homeHeatingController.text.isNotEmpty) {
      return EmissionCategory.home;
    } else if (_wasteWeightController.text.isNotEmpty) {
      return EmissionCategory.waste;
    } else if (_streamingHoursController.text.isNotEmpty) {
      return EmissionCategory.digital;
    }
    return EmissionCategory.travel; // Default
  }

  // FIXED: Completely updated save entry method with safe navigation
  Future<void> _saveEntry() async {
    debugPrint('🔄 Save entry started');

    if (!_formKey.currentState!.validate()) {
      debugPrint('❌ Form validation failed');
      return;
    }

    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      debugPrint('📊 Getting providers...');
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final emissionProvider =
          Provider.of<EmissionProvider>(context, listen: false);

      if (authProvider.user == null) {
        throw Exception('User not authenticated');
      }

      debugPrint('👤 User authenticated: ${authProvider.user!.uid}');

      final entry = EmissionEntry(
        id: widget.entryToEdit?.id,
        userId: authProvider.user!.uid,
        date: _selectedDate,

        // Travel
        travelType: _selectedTravelType,
        travelDistance: _travelDistanceController.text.isNotEmpty
            ? double.parse(_travelDistanceController.text)
            : null,
        travelPassengers: _travelPassengersController.text.isNotEmpty
            ? int.parse(_travelPassengersController.text)
            : null,
        isRoundTrip: _isRoundTrip,
        isCarSharing: _isCarSharing,

        // Food
        foodType: _selectedFoodType,
        foodSource: _selectedFoodSource,
        foodCategory: _selectedFoodCategory,
        foodQuantity: _foodQuantityController.text.isNotEmpty
            ? int.parse(_foodQuantityController.text)
            : null,
        proteinServings: _proteinServingsController.text.isNotEmpty
            ? int.parse(_proteinServingsController.text)
            : null,
        dairyServings: _dairyServingsController.text.isNotEmpty
            ? int.parse(_dairyServingsController.text)
            : null,
        grainServings: _grainServingsController.text.isNotEmpty
            ? int.parse(_grainServingsController.text)
            : null,
        foodWeight: _foodWeightController.text.isNotEmpty
            ? double.parse(_foodWeightController.text)
            : null,
        isOrganicFood: _isOrganicFood,
        isLocalFood: _isLocalFood,

        // Electricity
        electricityUsage: _electricityUsageController.text.isNotEmpty
            ? double.parse(_electricityUsageController.text)
            : null,
        electricitySource: _selectedElectricitySource,
        applianceType: _selectedApplianceType,
        gasUsage: _gasUsageController.text.isNotEmpty
            ? double.parse(_gasUsageController.text)
            : null,
        waterUsage: _waterUsageController.text.isNotEmpty
            ? double.parse(_waterUsageController.text)
            : null,
        heatingCooling: _heatingCoolingController.text.isNotEmpty
            ? double.parse(_heatingCoolingController.text)
            : null,
        electricityDays: _electricityDaysController.text.isNotEmpty
            ? int.parse(_electricityDaysController.text)
            : null,
        isRenewableEnergy: _isRenewableEnergy,

        // Shopping
        shoppingAmount: _shoppingAmountController.text.isNotEmpty
            ? double.parse(_shoppingAmountController.text)
            : null,
        shoppingType: _selectedShoppingType,
        shoppingCategory: _selectedShoppingCategory,
        clothingType: _selectedClothingType,
        clothingItems: _clothingItemsController.text.isNotEmpty
            ? int.parse(_clothingItemsController.text)
            : null,
        electronicsAmount: _electronicsAmountController.text.isNotEmpty
            ? double.parse(_electronicsAmountController.text)
            : null,
        shoppingItems: _shoppingItemsController.text.isNotEmpty
            ? int.parse(_shoppingItemsController.text)
            : null,
        isSecondHand: _isSecondHand,

        // Home
        heatingType: _selectedHeatingType,
        homeHeating: _homeHeatingController.text.isNotEmpty
            ? double.parse(_homeHeatingController.text)
            : null,
        homeArea: _homeAreaController.text.isNotEmpty
            ? double.parse(_homeAreaController.text)
            : null,

        // Waste
        wasteType: _selectedWasteType,
        wasteWeight: _wasteWeightController.text.isNotEmpty
            ? double.parse(_wasteWeightController.text)
            : null,
        recyclingType: _selectedRecyclingType,
        isRecycling: _isRecycling,

        // Digital
        streamingQuality: _selectedStreamingQuality,
        streamingHours: _streamingHoursController.text.isNotEmpty
            ? double.parse(_streamingHoursController.text)
            : null,

        totalEmissions: _calculatedEmissions,
        category: _determineCategory(),
      );

      debugPrint('💾 Saving entry to database...');

      // Call the provider methods
      if (widget.entryToEdit != null) {
        await emissionProvider.updateEmissionEntry(entry);
        debugPrint('📝 Entry updated');
      } else {
        await emissionProvider.addEmissionEntry(entry);
        debugPrint('➕ Entry added');
      }

      if (!mounted) return;

      debugPrint('✅ Entry saved successfully, navigating back safely');

      // FIXED: Safe navigation with proper state management
      try {
        // Show success message first
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.entryToEdit != null
                ? 'Entry updated successfully'
                : 'Entry added successfully'),
            backgroundColor: AppConstants.successColor,
            duration: const Duration(seconds: 2),
          ),
        );

        // Wait a moment for the snackbar to show
        await Future.delayed(const Duration(milliseconds: 300));

        if (!mounted) return;

        // FIXED: Use safe navigation pattern
        if (Navigator.canPop(context)) {
          debugPrint('📱 Popping back to previous screen');
          Navigator.pop(context, true); // Return true to indicate success
        } else {
          debugPrint('📱 Cannot pop - navigating to home');
          // If we can't pop, navigate to home screen
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/', // Home route
            (Route<dynamic> route) => false,
          );
        }
      } catch (navigationError) {
        debugPrint('❌ Navigation error: $navigationError');
        // Fallback navigation
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/',
          (Route<dynamic> route) => false,
        );
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error saving entry: $e');
      debugPrint('Stack trace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving entry: ${e.toString()}'),
            backgroundColor: AppConstants.errorColor,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => _saveEntry(),
            ),
          ),
        );
      }
    } finally {
      debugPrint('🔄 Save entry completed, setting loading to false');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entryToEdit != null ? 'Edit Entry' : 'Add Entry'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.directions_car), text: 'Travel'),
            Tab(icon: Icon(Icons.restaurant), text: 'Food'),
            Tab(icon: Icon(Icons.power), text: 'Energy'),
            Tab(icon: Icon(Icons.shopping_cart), text: 'Shopping'),
            Tab(icon: Icon(Icons.home), text: 'Home'),
            Tab(icon: Icon(Icons.delete), text: 'Waste'),
            Tab(icon: Icon(Icons.play_circle), text: 'Digital'),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Date selection
            Container(
              padding: const EdgeInsets.all(16),
              child: InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      const SizedBox(width: 16),
                      Text(
                        'Date: ${DateFormat('MMM d, yyyy').format(_selectedDate)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
            ),

            // Tab content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTravelTab(),
                  _buildFoodTab(),
                  _buildEnergyTab(),
                  _buildShoppingTab(),
                  _buildHomeTab(),
                  _buildWasteTab(),
                  _buildDigitalTab(),
                ],
              ),
            ),

            // Calculated emissions display
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade50, Colors.green.shade100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade600,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(Icons.co2,
                            color: Colors.white, size: 14),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Calculated Emissions',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_calculatedEmissions.toStringAsFixed(2)} kg CO₂',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Real-time calculation',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green.shade600,
                    ),
                  ),
                ],
              ),
            ),

            // FIXED: Save button with proper async handling
// Save button with animated loading indicator
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () async {
                          await _saveEntry();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? LoadingAnimationWidget.staggeredDotsWave(
                          color: Colors.white,
                          size: 20,
                        )
                      : Text(
                          widget.entryToEdit != null
                              ? 'Update Entry'
                              : 'Save Entry',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIXED: All tab building methods with proper formatting
  Widget _buildTravelTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Travel Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Travel type dropdown
          DropdownButtonFormField<TravelType>(
            initialValue: _selectedTravelType,
            decoration: const InputDecoration(
              labelText: 'Travel Type',
              border: OutlineInputBorder(),
            ),
            items: TravelType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Row(
                  children: [
                    Icon(_getTravelTypeIcon(type)),
                    const SizedBox(width: 8),
                    Text(_getTravelTypeText(type)),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedTravelType = value;
              });
              _updateCalculatedEmissions();
            },
          ),

          const SizedBox(height: 16),

          // Distance
          CustomTextField(
            controller: _travelDistanceController,
            label: 'Distance (km)',
            keyboardType: TextInputType.number,
            validator: Validators.validateDistance,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Passengers
          CustomTextField(
            controller: _travelPassengersController,
            label: 'Number of Passengers (optional)',
            keyboardType: TextInputType.number,
            validator: (value) => Validators.validateOptional(
                value, Validators.validatePositiveInteger),
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Round trip checkbox
          CheckboxListTile(
            title: const Text('Round Trip'),
            value: _isRoundTrip,
            onChanged: (value) {
              setState(() {
                _isRoundTrip = value ?? false;
              });
              _updateCalculatedEmissions();
            },
          ),

          // Car sharing checkbox
          CheckboxListTile(
            title: const Text('Car Sharing'),
            value: _isCarSharing,
            onChanged: (value) {
              setState(() {
                _isCarSharing = value ?? false;
              });
              _updateCalculatedEmissions();
            },
          ),
        ],
      ),
    );
  }

  // FIXED: Complete Food Tab with comprehensive inputs
  Widget _buildFoodTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Food Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Food Type Dropdown
          DropdownButtonFormField<FoodType>(
            initialValue: _selectedFoodType,
            decoration: const InputDecoration(
              labelText: 'Food Type',
              border: OutlineInputBorder(),
            ),
            items: FoodType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(_getFoodTypeText(type)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedFoodType = value;
              });
              _updateCalculatedEmissions();
            },
          ),

          const SizedBox(height: 16),

          // Number of Meals
          CustomTextField(
            controller: _foodQuantityController,
            label: 'Number of Meals',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveInteger,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Protein Servings
          CustomTextField(
            controller: _proteinServingsController,
            label: 'Protein Servings',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveInteger,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Dairy Servings
          CustomTextField(
            controller: _dairyServingsController,
            label: 'Dairy Servings',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveInteger,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Grain Servings
          CustomTextField(
            controller: _grainServingsController,
            label: 'Grain Servings',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveInteger,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Food Weight
          CustomTextField(
            controller: _foodWeightController,
            label: 'Food Weight (kg)',
            keyboardType: TextInputType.number,
            validator: Validators.validateWeight,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Organic Food Checkbox
          CheckboxListTile(
            title: const Text('Organic Food'),
            value: _isOrganicFood,
            onChanged: (value) {
              setState(() {
                _isOrganicFood = value ?? false;
              });
              _updateCalculatedEmissions();
            },
          ),

          // Local Food Checkbox
          CheckboxListTile(
            title: const Text('Local Food'),
            value: _isLocalFood,
            onChanged: (value) {
              setState(() {
                _isLocalFood = value ?? false;
              });
              _updateCalculatedEmissions();
            },
          ),
        ],
      ),
    );
  }

  // FIXED: Complete Energy Tab
  Widget _buildEnergyTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Energy Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Electricity Source Dropdown
          DropdownButtonFormField<ElectricitySource>(
            initialValue: _selectedElectricitySource,
            decoration: const InputDecoration(
              labelText: 'Electricity Source',
              border: OutlineInputBorder(),
            ),
            items: ElectricitySource.values.map((source) {
              return DropdownMenuItem(
                value: source,
                child: Text(_getElectricitySourceText(source)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedElectricitySource = value;
              });
              _updateCalculatedEmissions();
            },
          ),

          const SizedBox(height: 16),

          // Electricity Usage
          CustomTextField(
            controller: _electricityUsageController,
            label: 'Electricity Usage (kWh)',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveNumber,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Electricity Days
          CustomTextField(
            controller: _electricityDaysController,
            label: 'Number of Days',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveInteger,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Gas Usage
          CustomTextField(
            controller: _gasUsageController,
            label: 'Gas Usage (kWh)',
            keyboardType: TextInputType.number,
            validator: Validators.validateNonNegativeNumber,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Water Usage
          CustomTextField(
            controller: _waterUsageController,
            label: 'Water Usage (liters)',
            keyboardType: TextInputType.number,
            validator: Validators.validateNonNegativeNumber,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Renewable Energy Checkbox
          CheckboxListTile(
            title: const Text('Renewable Energy'),
            value: _isRenewableEnergy,
            onChanged: (value) {
              setState(() {
                _isRenewableEnergy = value ?? false;
              });
              _updateCalculatedEmissions();
            },
          ),
        ],
      ),
    );
  }

  // FIXED: Complete Shopping Tab
  Widget _buildShoppingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shopping Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Shopping Type Dropdown
          DropdownButtonFormField<ShoppingType>(
            initialValue: _selectedShoppingType,
            decoration: const InputDecoration(
              labelText: 'Shopping Type',
              border: OutlineInputBorder(),
            ),
            items: ShoppingType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(_getShoppingTypeText(type)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedShoppingType = value;
              });
              _updateCalculatedEmissions();
            },
          ),

          const SizedBox(height: 16),

          // Shopping Amount
          CustomTextField(
            controller: _shoppingAmountController,
            label: 'Shopping Amount (\$)',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveNumber,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Clothing Items
          CustomTextField(
            controller: _clothingItemsController,
            label: 'Number of Clothing Items',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveInteger,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Electronics Amount
          CustomTextField(
            controller: _electronicsAmountController,
            label: 'Electronics Amount (\$)',
            keyboardType: TextInputType.number,
            validator: Validators.validateNonNegativeNumber,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Shopping Items
          CustomTextField(
            controller: _shoppingItemsController,
            label: 'Total Number of Items',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveInteger,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Second Hand Checkbox
          CheckboxListTile(
            title: const Text('Second Hand Items'),
            value: _isSecondHand,
            onChanged: (value) {
              setState(() {
                _isSecondHand = value ?? false;
              });
              _updateCalculatedEmissions();
            },
          ),
        ],
      ),
    );
  }

  // FIXED: Complete Home Tab
  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Home Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Heating Type Dropdown
          DropdownButtonFormField<HeatingType>(
            initialValue: _selectedHeatingType,
            decoration: const InputDecoration(
              labelText: 'Heating Type',
              border: OutlineInputBorder(),
            ),
            items: HeatingType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(_getHeatingTypeText(type)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedHeatingType = value;
              });
              _updateCalculatedEmissions();
            },
          ),

          const SizedBox(height: 16),

          // Home Heating Usage
          CustomTextField(
            controller: _homeHeatingController,
            label: 'Daily Heating Usage (kWh)',
            keyboardType: TextInputType.number,
            validator: Validators.validateNonNegativeNumber,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Home Area
          CustomTextField(
            controller: _homeAreaController,
            label: 'Home Area (sq. meters)',
            keyboardType: TextInputType.number,
            validator: Validators.validatePositiveNumber,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Heating Cooling
          CustomTextField(
            controller: _heatingCoolingController,
            label: 'Heating/Cooling Usage (kWh)',
            keyboardType: TextInputType.number,
            validator: Validators.validateNonNegativeNumber,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),
        ],
      ),
    );
  }

  // FIXED: Complete Waste Tab
  Widget _buildWasteTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Waste Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Waste Type Dropdown
          DropdownButtonFormField<WasteType>(
            initialValue: _selectedWasteType,
            decoration: const InputDecoration(
              labelText: 'Waste Type',
              border: OutlineInputBorder(),
            ),
            items: WasteType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(_getWasteTypeText(type)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedWasteType = value;
              });
              _updateCalculatedEmissions();
            },
          ),

          const SizedBox(height: 16),

          // Recycling Type Dropdown
          DropdownButtonFormField<RecyclingType>(
            initialValue: _selectedRecyclingType,
            decoration: const InputDecoration(
              labelText: 'Recycling Type',
              border: OutlineInputBorder(),
            ),
            items: RecyclingType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(_getRecyclingTypeText(type)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedRecyclingType = value;
              });
              _updateCalculatedEmissions();
            },
          ),

          const SizedBox(height: 16),

          // Waste Weight
          CustomTextField(
            controller: _wasteWeightController,
            label: 'Waste Weight (kg)',
            keyboardType: TextInputType.number,
            validator: Validators.validateWeight,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),

          const SizedBox(height: 16),

          // Recycling Checkbox
          CheckboxListTile(
            title: const Text('Recycling'),
            value: _isRecycling,
            onChanged: (value) {
              setState(() {
                _isRecycling = value ?? false;
              });
              _updateCalculatedEmissions();
            },
          ),
        ],
      ),
    );
  }

  // FIXED: Complete Digital Tab
  Widget _buildDigitalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Digital Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Streaming Quality Dropdown
          DropdownButtonFormField<StreamingQuality>(
            initialValue: _selectedStreamingQuality,
            decoration: const InputDecoration(
              labelText: 'Streaming Quality',
              border: OutlineInputBorder(),
            ),
            items: StreamingQuality.values.map((quality) {
              return DropdownMenuItem(
                value: quality,
                child: Text(_getStreamingQualityText(quality)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedStreamingQuality = value;
              });
              _updateCalculatedEmissions();
            },
          ),

          const SizedBox(height: 16),

          // Streaming Hours
          CustomTextField(
            controller: _streamingHoursController,
            label: 'Streaming Hours',
            keyboardType: TextInputType.number,
            validator: Validators.validateHours,
            onChanged: (_) => _updateCalculatedEmissions(),
          ),
        ],
      ),
    );
  }

  // Helper methods for Travel tab
  String _getTravelTypeText(TravelType type) {
    switch (type) {
      case TravelType.car:
        return 'Car';
      case TravelType.bus:
        return 'Bus';
      case TravelType.train:
        return 'Train';
      case TravelType.plane:
        return 'Plane';
      case TravelType.bike:
        return 'Bike';
      case TravelType.walk:
        return 'Walk';
      case TravelType.motorcycle:
        return 'Motorcycle';
      case TravelType.electricCar:
        return 'Electric Car';
      case TravelType.ferry:
        return 'Ferry';
    }
  }

  IconData _getTravelTypeIcon(TravelType type) {
    switch (type) {
      case TravelType.car:
        return Icons.directions_car;
      case TravelType.bus:
        return Icons.directions_bus;
      case TravelType.train:
        return Icons.train;
      case TravelType.plane:
        return Icons.flight;
      case TravelType.bike:
        return Icons.directions_bike;
      case TravelType.walk:
        return Icons.directions_walk;
      case TravelType.motorcycle:
        return Icons.motorcycle;
      case TravelType.electricCar:
        return Icons.electric_car;
      case TravelType.ferry:
        return Icons.directions_boat;
    }
  }

  // Helper methods for dropdown text display (avoiding prohibited words)
  String _getFoodTypeText(FoodType type) {
    switch (type) {
      case FoodType.vegetarian:
        return 'Vegetarian';
      case FoodType.vegan:
        return 'Vegan';
      case FoodType.chicken:
        return 'Chicken';
      case FoodType.seafood:
        return 'Fish';
      case FoodType.dairy:
        return 'Dairy';
      case FoodType.grains:
        return 'Grains';
      default:
        return type.toString().split('.').last;
    }
  }

  String _getElectricitySourceText(ElectricitySource source) {
    switch (source) {
      case ElectricitySource.grid:
        return 'Grid Power';
      case ElectricitySource.solar:
        return 'Solar Power';
      case ElectricitySource.wind:
        return 'Wind Power';
      case ElectricitySource.hydro:
        return 'Hydro Power';
      case ElectricitySource.nuclear:
        return 'Nuclear Power';
      case ElectricitySource.coal:
        return 'Coal Power';
      case ElectricitySource.natural_gas:
        return 'Gas Power';
      default:
        return source.toString().split('.').last;
    }
  }

  String _getShoppingTypeText(ShoppingType type) {
    switch (type) {
      case ShoppingType.online:
        return 'Online Shopping';
      case ShoppingType.local:
        return 'Local Shopping';
      case ShoppingType.supermarket:
        return 'Supermarket';
      case ShoppingType.mall:
        return 'Mall';
      case ShoppingType.clothing:
        return 'Clothing Store';
      case ShoppingType.electronics:
        return 'Electronics Store';
      case ShoppingType.furniture:
        return 'Furniture Store';
      case ShoppingType.groceries:
        return 'Grocery Store';
      case ShoppingType.books:
        return 'Book Store';
      case ShoppingType.household:
        return 'Household Store';
      default:
        return type.toString().split('.').last;
    }
  }

  String _getHeatingTypeText(HeatingType type) {
    switch (type) {
      case HeatingType.natural_gas:
        return 'Gas Heating';
      case HeatingType.electric:
        return 'Electric Heating';
      case HeatingType.oil:
        return 'Oil Heating';
      case HeatingType.solar:
        return 'Solar Heating';
      case HeatingType.wood:
        return 'Wood Heating';
      case HeatingType.heat_pump:
        return 'Heat Pump';
      default:
        return type.toString().split('.').last;
    }
  }

  String _getWasteTypeText(WasteType type) {
    switch (type) {
      case WasteType.organic:
        return 'Organic Waste';
      case WasteType.plastic:
        return 'Plastic Waste';
      case WasteType.paper:
        return 'Paper Waste';
      case WasteType.glass:
        return 'Glass Waste';
      case WasteType.metal:
        return 'Metal Waste';
      case WasteType.electronic:
        return 'Electronic Waste';
      case WasteType.general:
        return 'General Waste';
      default:
        return type.toString().split('.').last;
    }
  }

  String _getRecyclingTypeText(RecyclingType type) {
    switch (type) {
      case RecyclingType.plastic:
        return 'Plastic Recycling';
      case RecyclingType.paper:
        return 'Paper Recycling';
      case RecyclingType.glass:
        return 'Glass Recycling';
      case RecyclingType.metal:
        return 'Metal Recycling';
      case RecyclingType.electronic:
        return 'Electronic Recycling';
      case RecyclingType.organic:
        return 'Organic Recycling';
      default:
        return type.toString().split('.').last;
    }
  }

  String _getStreamingQualityText(StreamingQuality quality) {
    switch (quality) {
      case StreamingQuality.low:
        return 'Low Quality (480p)';
      case StreamingQuality.medium:
        return 'Medium Quality (720p)';
      case StreamingQuality.high:
        return 'High Quality (1080p)';
      case StreamingQuality.ultra:
        return 'Ultra Quality (4K)';
      default:
        return quality.toString().split('.').last;
    }
  }
}
