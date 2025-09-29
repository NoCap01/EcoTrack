import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../models/emission_entry.dart';
import '../providers/auth_provider.dart';
import '../providers/emission_provider.dart';
import 'add_entry_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'all';
  String _sortOrder = 'newest';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _loadData().then((_) {
      _animationController.forward();
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final emissionProvider = Provider.of<EmissionProvider>(
      context,
      listen: false,
    );

    if (authProvider.user != null) {
      await emissionProvider.loadUserEmissions(authProvider.user!.uid);
    }
  }

  void _editEntry(EmissionEntry entry) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEntryScreen(entryToEdit: entry),
      ),
    );
  }

  Future<void> _deleteEntry(EmissionEntry entry) async {
    final emissionProvider = Provider.of<EmissionProvider>(
      context,
      listen: false,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('Are you sure you want to delete this entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await emissionProvider.deleteEmissionEntry(entry.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Entry deleted successfully'),
              backgroundColor: AppConstants.successColor,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting entry: $e'),
              backgroundColor: AppConstants.errorColor,
            ),
          );
        }
      }
    }
  }

  List<EmissionEntry> _getFilteredEntries(List<EmissionEntry> allEntries) {
    // Enhanced category filter with new categories
    List<EmissionEntry> filteredEntries;

    switch (_selectedFilter) {
      case 'travel':
        filteredEntries = allEntries
            .where((e) =>
                e.category == EmissionCategory.travel || e.travelType != null)
            .toList();
        break;
      case 'food':
        filteredEntries = allEntries
            .where((e) =>
                e.category == EmissionCategory.food || e.foodType != null)
            .toList();
        break;
      case 'electricity':
        filteredEntries = allEntries
            .where((e) =>
                e.category == EmissionCategory.electricity ||
                e.electricityUsage != null)
            .toList();
        break;
      case 'shopping':
        filteredEntries = allEntries
            .where((e) =>
                e.category == EmissionCategory.shopping ||
                e.shoppingAmount != null)
            .toList();
        break;
      case 'home':
        filteredEntries = allEntries
            .where((e) =>
                e.category == EmissionCategory.home || e.homeHeating != null)
            .toList();
        break;
      case 'waste':
        filteredEntries = allEntries
            .where((e) =>
                e.category == EmissionCategory.waste || e.wasteWeight != null)
            .toList();
        break;
      case 'digital':
        filteredEntries = allEntries
            .where((e) =>
                e.category == EmissionCategory.digital ||
                e.streamingHours != null)
            .toList();
        break;
      default:
        filteredEntries = allEntries;
    }

    // Enhanced search functionality
    if (_searchQuery.isNotEmpty) {
      filteredEntries = filteredEntries.where((entry) {
        // Search by date
        final dateStr =
            DateFormat('MMM d, yyyy').format(entry.date).toLowerCase();
        if (dateStr.contains(_searchQuery)) return true;

        // Search by category name
        final categoryStr = _getCategoryText(entry.category).toLowerCase();
        if (categoryStr.contains(_searchQuery)) return true;

        // Search by travel type
        if (entry.travelType != null &&
            _getTravelTypeText(entry.travelType!)
                .toLowerCase()
                .contains(_searchQuery)) {
          return true;
        }

        // Search by food type
        if (entry.foodType != null &&
            _getFoodTypeText(entry.foodType!)
                .toLowerCase()
                .contains(_searchQuery)) {
          return true;
        }

        // Search by food category
        if (entry.foodCategory != null &&
            _getFoodCategoryText(entry.foodCategory!)
                .toLowerCase()
                .contains(_searchQuery)) {
          return true;
        }

        // Search by electricity source
        if (entry.electricitySource != null &&
            _getElectricitySourceText(entry.electricitySource!)
                .toLowerCase()
                .contains(_searchQuery)) {
          return true;
        }

        // Search by shopping category
        if (entry.shoppingCategory != null &&
            _getShoppingCategoryText(entry.shoppingCategory!)
                .toLowerCase()
                .contains(_searchQuery)) {
          return true;
        }

        // Search by emissions value
        final emissionsStr = entry.totalEmissions.toStringAsFixed(2);
        if (emissionsStr.contains(_searchQuery)) return true;

        return false;
      }).toList();
    }

    // Apply sorting
    filteredEntries.sort((a, b) {
      if (_sortOrder == 'newest') {
        return b.date.compareTo(a.date);
      } else if (_sortOrder == 'oldest') {
        return a.date.compareTo(b.date);
      } else if (_sortOrder == 'highest') {
        return b.totalEmissions.compareTo(a.totalEmissions);
      } else {
        return a.totalEmissions.compareTo(b.totalEmissions);
      }
    });

    return filteredEntries;
  }

  @override
  Widget build(BuildContext context) {
    final emissionProvider = Provider.of<EmissionProvider>(context);
    final theme = Theme.of(context);
    final filteredEntries = _getFilteredEntries(emissionProvider.entries);

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: emissionProvider.loading ? null : _loadData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEntryScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _buildContent(emissionProvider, theme, filteredEntries),
      ),
    );
  }

  Widget _buildContent(
    EmissionProvider emissionProvider,
    ThemeData theme,
    List<EmissionEntry> filteredEntries,
  ) {
    if (emissionProvider.status == EmissionProviderStatus.loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (emissionProvider.status == EmissionProviderStatus.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading entries',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              emissionProvider.error ?? 'Unknown error occurred',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search entries...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: theme.cardColor,
            ),
          ),
        ),

        // Enhanced Filters with all categories
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingMedium,
          ),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', 'all'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Travel', 'travel'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Food', 'food'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Energy', 'electricity'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Shopping', 'shopping'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Home', 'home'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Waste', 'waste'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Digital', 'digital'),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                tooltip: 'Sort',
                onSelected: (value) {
                  setState(() {
                    _sortOrder = value;
                  });
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'newest',
                    child: Text('Newest First'),
                  ),
                  const PopupMenuItem(
                    value: 'oldest',
                    child: Text('Oldest First'),
                  ),
                  const PopupMenuItem(
                    value: 'highest',
                    child: Text('Highest Emissions'),
                  ),
                  const PopupMenuItem(
                    value: 'lowest',
                    child: Text('Lowest Emissions'),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Entries list
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: emissionProvider.entries.isEmpty
                ? _buildEmptyState(theme)
                : filteredEntries.isEmpty
                    ? _buildNoResultsState(theme)
                    : FadeTransition(
                        opacity: _fadeAnimation,
                        child: ListView.builder(
                          key: ValueKey<String>(
                              'entries_list_${filteredEntries.length}'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.paddingMedium,
                            vertical: AppConstants.paddingSmall,
                          ),
                          itemCount: filteredEntries.length,
                          itemBuilder: (context, index) {
                            final entry = filteredEntries[index];
                            return _buildEntryCard(entry, theme, index);
                          },
                        ),
                      ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    final theme = Theme.of(context);

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedFilter = value;
        });
      },
      backgroundColor: theme.cardColor,
      selectedColor: theme.colorScheme.primary.withOpacity(0.2),
      checkmarkColor: theme.colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: theme.colorScheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No entries yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first emission entry',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddEntryScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Entry'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No matching entries found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'Try changing your search or filters',
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(EmissionEntry entry, ThemeData theme, int index) {
    // Staggered animation delay based on index
    Future.delayed(Duration(milliseconds: 50 * index), () {
      if (mounted && _animationController.status != AnimationStatus.forward) {
        _animationController.forward();
      }
    });

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date, category badge, and emissions
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('MMM d, yyyy').format(entry.date),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Category Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(entry.category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getCategoryText(entry.category),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _getCategoryColor(entry.category),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.co2,
                        size: 16,
                        color: theme.colorScheme.onPrimary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${entry.totalEmissions.toStringAsFixed(2)} kg',
                        style: TextStyle(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Enhanced Entry details for all categories
            ..._buildEntryDetails(entry),

            const SizedBox(height: 16),
            const Divider(),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _editEntry(entry),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _deleteEntry(entry),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildEntryDetails(EmissionEntry entry) {
    List<Widget> details = [];

    // Travel details
    if (entry.travelType != null && entry.travelDistance != null) {
      String travelDetail = '${entry.travelDistance!.toStringAsFixed(1)} km';
      if (entry.travelPassengers != null && entry.travelPassengers! > 1) {
        travelDetail += ' (${entry.travelPassengers} passengers)';
      }
      if (entry.isRoundTrip == true) {
        travelDetail += ' • Round Trip';
      }

      details.add(_buildDetailRow(
        Icons.directions_car,
        'Travel (${_getTravelTypeText(entry.travelType!)})',
        travelDetail,
        Colors.blue.shade400,
      ));
    }

    // Food details
    if (entry.foodType != null && entry.foodQuantity != null) {
      String foodDetail = '${entry.foodQuantity!} meals';
      if (entry.foodCategory != null) {
        foodDetail += ' • ${_getFoodCategoryText(entry.foodCategory!)}';
      }
      if (entry.isOrganicFood == true) {
        foodDetail += ' • Organic';
      }
      if (entry.isLocalFood == true) {
        foodDetail += ' • Local';
      }

      details.add(_buildDetailRow(
        Icons.restaurant,
        'Food (${_getFoodTypeText(entry.foodType!)})',
        foodDetail,
        Colors.green.shade400,
      ));
    }

    // Electricity details
    if (entry.electricityUsage != null) {
      String electricityDetail =
          '${entry.electricityUsage!.toStringAsFixed(1)} kWh';
      if (entry.electricityDays != null && entry.electricityDays! > 1) {
        electricityDetail += ' over ${entry.electricityDays} days';
      }
      if (entry.electricitySource != null) {
        electricityDetail +=
            ' • ${_getElectricitySourceText(entry.electricitySource!)}';
      }
      if (entry.isRenewableEnergy == true) {
        electricityDetail += ' • Renewable';
      }

      details.add(_buildDetailRow(
        Icons.power,
        'Electricity',
        electricityDetail,
        Colors.orange.shade400,
      ));
    }

    // Shopping details
    if (entry.shoppingAmount != null) {
      String shoppingDetail = '\$${entry.shoppingAmount!.toStringAsFixed(2)}';
      if (entry.shoppingCategory != null) {
        shoppingDetail +=
            ' • ${_getShoppingCategoryText(entry.shoppingCategory!)}';
      }
      if (entry.clothingItems != null && entry.clothingItems! > 0) {
        shoppingDetail += ' • ${entry.clothingItems} items';
      }
      if (entry.isSecondHand == true) {
        shoppingDetail += ' • Second-hand';
      }

      details.add(_buildDetailRow(
        Icons.shopping_cart,
        'Shopping',
        shoppingDetail,
        Colors.purple.shade400,
      ));
    }

    // Home details
    if (entry.homeHeating != null) {
      String homeDetail = '${entry.homeHeating!.toStringAsFixed(1)} kWh';
      if (entry.homeArea != null) {
        homeDetail += ' • ${entry.homeArea!.toStringAsFixed(0)} sq ft';
      }
      if (entry.heatingType != null) {
        homeDetail += ' • ${_getHeatingTypeText(entry.heatingType!)}';
      }

      details.add(_buildDetailRow(
        Icons.home,
        'Home Heating',
        homeDetail,
        Colors.brown.shade400,
      ));
    }

    // Waste details
    if (entry.wasteWeight != null) {
      String wasteDetail = '${entry.wasteWeight!.toStringAsFixed(1)} kg';
      if (entry.wasteType != null) {
        wasteDetail += ' • ${_getWasteTypeText(entry.wasteType!)}';
      }
      if (entry.recyclingType != null) {
        wasteDetail += ' • ${_getRecyclingTypeText(entry.recyclingType!)}';
      }

      details.add(_buildDetailRow(
        Icons.delete,
        'Waste',
        wasteDetail,
        Colors.red.shade400,
      ));
    }

    // Digital details
    if (entry.streamingHours != null) {
      String digitalDetail =
          '${entry.streamingHours!.toStringAsFixed(1)} hours';
      if (entry.streamingQuality != null) {
        digitalDetail +=
            ' • ${_getStreamingQualityText(entry.streamingQuality!)}';
      }

      details.add(_buildDetailRow(
        Icons.play_circle,
        'Digital Streaming',
        digitalDetail,
        Colors.indigo.shade400,
      ));
    }

    return details;
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color.withOpacity(0.2),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for displaying enum values
  String _getCategoryText(EmissionCategory category) {
    switch (category) {
      case EmissionCategory.travel:
        return 'Travel';
      case EmissionCategory.food:
        return 'Food';
      case EmissionCategory.electricity:
        return 'Energy';
      case EmissionCategory.shopping:
        return 'Shopping';
      case EmissionCategory.home:
        return 'Home';
      case EmissionCategory.waste:
        return 'Waste';
      case EmissionCategory.digital:
        return 'Digital';
    }
  }

  Color _getCategoryColor(EmissionCategory category) {
    switch (category) {
      case EmissionCategory.travel:
        return Colors.blue.shade400;
      case EmissionCategory.food:
        return Colors.green.shade400;
      case EmissionCategory.electricity:
        return Colors.orange.shade400;
      case EmissionCategory.shopping:
        return Colors.purple.shade400;
      case EmissionCategory.home:
        return Colors.brown.shade400;
      case EmissionCategory.waste:
        return Colors.red.shade400;
      case EmissionCategory.digital:
        return Colors.indigo.shade400;
    }
  }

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

  String _getFoodTypeText(FoodType type) {
    switch (type) {
      case FoodType.vegetarian:
        return 'Vegetarian';
      case FoodType.vegan:
        return 'Vegan';
      case FoodType.chicken: // Added missing case
        return 'Chicken';
      case FoodType.seafood: // Added missing case
        return 'Seafood';
      case FoodType.dairy: // Added missing case
        return 'Dairy';
      case FoodType.grains: // Added missing case
        return 'Grains';
      default:
        return type.toString().split('.').last;
    }
  }

  String _getFoodCategoryText(FoodCategory category) {
    switch (category) {
      case FoodCategory.chicken:
        return 'Chicken';
      case FoodCategory.seafood: // Changed from 'fish'
        return 'Seafood';
      case FoodCategory.dairy:
        return 'Dairy';
      case FoodCategory.grains:
        return 'Grains';
      case FoodCategory.vegetables:
        return 'Vegetables';
      case FoodCategory.fruits:
        return 'Fruits';
      case FoodCategory.processedFood:
        return 'Processed Food';
      default:
        return category.toString().split('.').last;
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
      case ElectricitySource.coal:
        return 'Coal Power';
      case ElectricitySource.nuclear:
        return 'Nuclear Power';
      case ElectricitySource.natural_gas: // Changed from 'naturalGas'
        return 'Natural Gas Power';
      default:
        return source.toString().split('.').last;
    }
  }

  String _getShoppingCategoryText(ShoppingCategory category) {
    switch (category) {
      case ShoppingCategory.electronics:
        return 'Electronics';
      case ShoppingCategory.clothing:
        return 'Clothing';
      case ShoppingCategory.furniture:
        return 'Furniture';
      case ShoppingCategory.books:
        return 'Books';
      case ShoppingCategory.cosmetics:
        return 'Cosmetics';
      case ShoppingCategory.toys:
        return 'Toys';
      case ShoppingCategory.sports:
        return 'Sports';
      case ShoppingCategory.groceries: // Added missing case
        return 'Groceries';
      case ShoppingCategory.household: // Added missing case
        return 'Household Items';
      default:
        return category.toString().split('.').last;
    }
  }

  String _getHeatingTypeText(HeatingType type) {
    switch (type) {
      case HeatingType.natural_gas: // Changed from 'naturalGas'
        return 'Natural Gas Heating';
      case HeatingType.electric: // Changed from 'electricity'
        return 'Electric Heating';
      case HeatingType.oil:
        return 'Oil Heating';
      case HeatingType.solar:
        return 'Solar Heating';
      case HeatingType.heat_pump: // Changed from 'heatPump'
        return 'Heat Pump';
      case HeatingType.wood:
        return 'Wood Heating';
      default:
        return type.toString().split('.').last;
    }
  }

  String _getWasteTypeText(WasteType type) {
    switch (type) {
      case WasteType.organic:
        return 'Organic';
      case WasteType.plastic:
        return 'Plastic';
      case WasteType.paper:
        return 'Paper';
      case WasteType.glass:
        return 'Glass';
      case WasteType.metal:
        return 'Metal';
      case WasteType.electronic:
        return 'Electronic';
      case WasteType.general:
        return 'General';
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
      case StreamingQuality.low: // Changed from 'sd'
        return 'Low Quality (480p)';
      case StreamingQuality.medium: // Changed from 'hd'
        return 'Medium Quality (720p)';
      case StreamingQuality.high: // Changed from 'uhd'
        return 'High Quality (1080p)';
      case StreamingQuality.ultra: // Added missing case
        return 'Ultra Quality (4K)';
      default:
        return quality.toString().split('.').last;
    }
  }
}
