import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/emission_provider.dart';
import '../widgets/custom_button.dart';
import '../models/emission_entry.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String _timeFilter = 'all';
  bool _isRefreshing = false;
  bool _showEcoTips = false;
  bool _isLoadingMore = false;
  final int _pageSize = 10;
  bool _dataLoaded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    if (_dataLoaded) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final emissionProvider =
        Provider.of<EmissionProvider>(context, listen: false);

    if (authProvider.user != null) {
      setState(() => _isRefreshing = true);

      try {
        await emissionProvider.loadUserEmissions(
          authProvider.user!.uid,
          limit: _pageSize,
          timeFilter: _timeFilter,
        );

        _animationController.forward();
        _dataLoaded = true;
      } catch (e) {
        debugPrint('Error loading initial data: $e');
      } finally {
        if (mounted) {
          setState(() => _isRefreshing = false);
        }
      }
    }
  }

  Future<void> _loadMoreData() async {
    if (_isLoadingMore) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final emissionProvider =
        Provider.of<EmissionProvider>(context, listen: false);

    if (authProvider.user != null) {
      setState(() => _isLoadingMore = true);

      try {
        await emissionProvider.loadMoreEmissions(
          authProvider.user!.uid,
          limit: _pageSize,
          timeFilter: _timeFilter,
        );
      } catch (e) {
        debugPrint('Error loading more data: $e');
      } finally {
        if (mounted) {
          setState(() => _isLoadingMore = false);
        }
      }
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
      _dataLoaded = false;
    });

    try {
      await _loadInitialData();
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  void _filterData(String filter) {
    setState(() {
      _timeFilter = filter;
      _dataLoaded = false;
    });
    _loadInitialData();
  }

  void _navigateTo(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }

  List<EmissionEntry> _getFilteredEntries(List<EmissionEntry> allEntries) {
    final now = DateTime.now();

    switch (_timeFilter) {
      case 'week':
        final weekAgo = now.subtract(const Duration(days: 7));
        return allEntries
            .where((entry) => entry.date.isAfter(weekAgo))
            .toList();
      case 'month':
        final monthAgo = DateTime(now.year, now.month - 1, now.day);
        return allEntries
            .where((entry) => entry.date.isAfter(monthAgo))
            .toList();
      case 'year':
        final yearAgo = DateTime(now.year - 1, now.month, now.day);
        return allEntries
            .where((entry) => entry.date.isAfter(yearAgo))
            .toList();
      default:
        return allEntries;
    }
  }

  double _calculateTotalEmissions(List<EmissionEntry> entries) {
    return entries.fold(0.0, (sum, entry) => sum + entry.totalEmissions);
  }

  // ✅ UPDATED: Now includes all 7 categories
  Map<String, double> _calculateEmissionsByCategory(
      List<EmissionEntry> entries) {
    final Map<String, double> result = {
      'Travel': 0.0,
      'Food': 0.0,
      'Energy': 0.0,
      'Shopping': 0.0,
      'Home': 0.0,
      'Waste': 0.0,
      'Digital': 0.0,
    };

    for (final entry in entries) {
      // Travel emissions
      if (entry.travelType != null && entry.travelDistance != null) {
        result['Travel'] = (result['Travel'] ?? 0.0) +
            EmissionEntry.calculateEmissions(
              travelType: entry.travelType,
              travelDistance: entry.travelDistance,
            );
      }

      // Food emissions
      if (entry.foodType != null && entry.foodQuantity != null) {
        result['Food'] = (result['Food'] ?? 0.0) +
            EmissionEntry.calculateEmissions(
              foodType: entry.foodType,
              foodQuantity: entry.foodQuantity,
            );
      }

      // Energy emissions (renamed from Electricity)
      if (entry.electricityUsage != null) {
        result['Energy'] = (result['Energy'] ?? 0.0) +
            EmissionEntry.calculateEmissions(
              electricityUsage: entry.electricityUsage,
            );
      }

      // Shopping emissions
      if (entry.shoppingAmount != null) {
        result['Shopping'] = (result['Shopping'] ?? 0.0) +
            EmissionEntry.calculateEmissions(
              shoppingAmount: entry.shoppingAmount,
            );
      }

      // Home emissions
      if (entry.homeHeating != null) {
        result['Home'] = (result['Home'] ?? 0.0) +
            EmissionEntry.calculateEmissions(
              homeHeating: entry.homeHeating,
            );
      }

      // Waste emissions
      if (entry.wasteWeight != null) {
        result['Waste'] = (result['Waste'] ?? 0.0) +
            EmissionEntry.calculateEmissions(
              wasteWeight: entry.wasteWeight,
            );
      }

      // Digital emissions
      if (entry.streamingHours != null) {
        result['Digital'] = (result['Digital'] ?? 0.0) +
            EmissionEntry.calculateEmissions(
              streamingHours: entry.streamingHours,
            );
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (!_isLoadingMore &&
              scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
            _loadMoreData();
          }
          return true;
        },
        child: Consumer<EmissionProvider>(
          builder: (context, emissionProvider, _) {
            if (_isRefreshing && emissionProvider.entries.isEmpty) {
              return const Scaffold(
                appBar: null,
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final theme = Theme.of(context);
            final filteredEntries =
                _getFilteredEntries(emissionProvider.entries);
            final totalEmissions = _calculateTotalEmissions(filteredEntries);
            final emissionsByCategory =
                _calculateEmissionsByCategory(filteredEntries);

            final hasData = filteredEntries.isNotEmpty;

            return Scaffold(
              // ❌ REMOVED: AppBar with "Dashboard" title and refresh button
              body: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Time filter
                        SizedBox(
                          height: 40,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildFilterChip('All Time', 'all'),
                                const SizedBox(width: 8),
                                _buildFilterChip('This Week', 'week'),
                                const SizedBox(width: 8),
                                _buildFilterChip('This Month', 'month'),
                                const SizedBox(width: 8),
                                _buildFilterChip('This Year', 'year'),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: AppConstants.paddingMedium),

                        // AI Eco Tips Section
                        if (emissionProvider.ecoTips != null && hasData)
                          Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusLarge,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(
                                AppConstants.paddingMedium,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.eco,
                                            color: theme.colorScheme.primary,
                                          ),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'Gemini AI Eco Tips',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          _showEcoTips
                                              ? Icons.expand_less
                                              : Icons.expand_more,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _showEcoTips = !_showEcoTips;
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                  if (_showEcoTips) ...[
                                    const Divider(),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppConstants.paddingSmall,
                                      ),
                                      child: Text(
                                        emissionProvider.ecoTips!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        icon: const Icon(Icons.refresh),
                                        label: const Text('Refresh Tips'),
                                        onPressed: () async {
                                          await emissionProvider
                                              .generateEcoTips();
                                        },
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),

                        if (emissionProvider.ecoTips != null && hasData)
                          const SizedBox(height: AppConstants.paddingMedium),

                        // Quick action buttons
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusLarge,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(
                              AppConstants.paddingMedium,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildActionButton(
                                  context,
                                  'Add Entry',
                                  Icons.add_circle,
                                  theme.colorScheme.primary,
                                  () => _navigateTo(
                                    context,
                                    AppConstants.addEntryRoute,
                                  ),
                                ),
                                _buildActionButton(
                                  context,
                                  'History',
                                  Icons.history,
                                  theme.colorScheme.secondary,
                                  () => _navigateTo(
                                    context,
                                    AppConstants.historyRoute,
                                  ),
                                ),
                                _buildActionButton(
                                  context,
                                  'Profile',
                                  Icons.person,
                                  theme.colorScheme.tertiary,
                                  () => _navigateTo(
                                    context,
                                    AppConstants.profileRoute,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: AppConstants.paddingMedium),

                        // Total emissions card
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusLarge,
                            ),
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(
                              AppConstants.paddingMedium,
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Total Carbon Emissions',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Icon(
                                      Icons.co2,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '${totalEmissions.toStringAsFixed(2)} kg CO₂',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Your carbon footprint ${_getTimeFilterText()}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: theme.colorScheme.onSurface
                                        .withOpacity(0.6),
                                  ),
                                ),
                                if (hasData) ...[
                                  const SizedBox(height: 16),
                                  const Divider(),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildEmissionStat(
                                        'Daily Average',
                                        _calculateDailyAverage(
                                          filteredEntries,
                                          totalEmissions,
                                        ),
                                        theme,
                                      ),
                                      Container(
                                        height: 40,
                                        width: 1,
                                        color: theme.dividerColor,
                                      ),
                                      _buildEmissionStat(
                                        'Entries',
                                        filteredEntries.length.toString(),
                                        theme,
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: AppConstants.paddingMedium),

                        // ✅ UPDATED: Pie chart card with all 7 categories
                        if (hasData)
                          Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusLarge,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(
                                AppConstants.paddingMedium,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Emissions by Category',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Icon(
                                        Icons.pie_chart,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    height: 220,
                                    child: _buildPieChart(
                                      emissionsByCategory,
                                      totalEmissions,
                                      theme,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildLegend(
                                    emissionsByCategory,
                                    totalEmissions,
                                    theme,
                                  ),
                                ],
                              ),
                            ),
                          ),

                        // ✅ NEW: Global Impact Card (added right after emissions by category)
                        if (hasData)
                          const SizedBox(height: AppConstants.paddingMedium),
                        if (hasData)
                          Card(
                            elevation: 6,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusLarge,
                              ),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusLarge,
                                ),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.green.shade400,
                                    Colors.green.shade600,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  AppConstants.paddingMedium,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.public,
                                                color: Colors.white,
                                                size: 24,
                                              ),
                                              const SizedBox(width: 8),
                                              const Text(
                                                'Global Impact',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'See your emissions on the world map and compare with others',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.pushNamed(
                                                  context, '/global-impact');
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.white,
                                              foregroundColor:
                                                  Colors.green.shade600,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 20,
                                                vertical: 12,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(25),
                                              ),
                                            ),
                                            child: const Text(
                                              'View Global Map',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.map,
                                        color: Colors.white,
                                        size: 40,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: AppConstants.paddingMedium),

                        // Recent entries card
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusLarge,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(
                              AppConstants.paddingMedium,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Recent Entries',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          AppConstants.historyRoute,
                                        );
                                      },
                                      child: const Text('View All'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                filteredEntries.isEmpty
                                    ? _buildEmptyState(theme)
                                    : ListView.separated(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: filteredEntries.length > 5
                                            ? 5
                                            : filteredEntries.length,
                                        separatorBuilder: (context, index) =>
                                            const Divider(),
                                        itemBuilder: (context, index) {
                                          final entry = filteredEntries[index];
                                          return _buildEntryListItem(
                                            entry,
                                            theme,
                                          );
                                        },
                                      ),
                                if (filteredEntries.isNotEmpty) ...[
                                  const SizedBox(height: 16),
                                  CustomButton(
                                    text: 'Add New Entry',
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        AppConstants.addEntryRoute,
                                      );
                                    },
                                    type: ButtonType.outline,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // [Rest of your existing methods remain the same - _buildActionButton, _buildFilterChip, etc.]

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingSmall),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _timeFilter == value;
    final theme = Theme.of(context);

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => _filterData(value),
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

  String _getTimeFilterText() {
    switch (_timeFilter) {
      case 'week':
        return 'for this week';
      case 'month':
        return 'for this month';
      case 'year':
        return 'for this year';
      default:
        return 'for all time';
    }
  }

  String _calculateDailyAverage(
    List<EmissionEntry> entries,
    double totalEmissions,
  ) {
    if (entries.isEmpty) return '0.00';

    final now = DateTime.now();
    DateTime? oldestDate;

    for (final entry in entries) {
      if (oldestDate == null || entry.date.isBefore(oldestDate)) {
        oldestDate = entry.date;
      }
    }

    if (oldestDate == null) return '0.00';

    final daysDifference = now.difference(oldestDate).inDays + 1;
    final dailyAverage = totalEmissions / daysDifference;

    return dailyAverage.toStringAsFixed(2);
  }

  Widget _buildEmissionStat(String label, String value, ThemeData theme) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ✅ UPDATED: Pie chart with all 7 categories and their colors
  Widget _buildPieChart(
    Map<String, double> emissionsByCategory,
    double totalEmissions,
    ThemeData theme,
  ) {
    if (totalEmissions <= 0) {
      return _buildEmptyState(theme);
    }

    final sections = <PieChartSectionData>[];
    final categoryColors = {
      'Travel': Colors.blue.shade400,
      'Food': Colors.green.shade400,
      'Energy': Colors.orange.shade400,
      'Shopping': Colors.purple.shade400,
      'Home': Colors.brown.shade400,
      'Waste': Colors.red.shade400,
      'Digital': Colors.indigo.shade400,
    };

    emissionsByCategory.forEach((category, value) {
      if (value > 0) {
        final percentage = (value / totalEmissions * 100).toStringAsFixed(1);
        sections.add(
          PieChartSectionData(
            value: value,
            title: '$percentage%',
            color: categoryColors[category],
            radius: 80,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            badgeWidget: value / totalEmissions > 0.15
                ? Icon(
                    _getCategoryIcon(category),
                    size: 20,
                    color: Colors.white,
                  )
                : null,
            badgePositionPercentageOffset: 0.8,
          ),
        );
      }
    });

    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 40,
        sectionsSpace: 2,
        centerSpaceColor: theme.colorScheme.surface,
        pieTouchData: PieTouchData(
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            // Could implement touch interactions here
          },
        ),
      ),
    );
  }

  // ✅ UPDATED: Legend with all 7 categories
  Widget _buildLegend(
    Map<String, double> emissionsByCategory,
    double totalEmissions,
    ThemeData theme,
  ) {
    final categoryColors = {
      'Travel': Colors.blue.shade400,
      'Food': Colors.green.shade400,
      'Energy': Colors.orange.shade400,
      'Shopping': Colors.purple.shade400,
      'Home': Colors.brown.shade400,
      'Waste': Colors.red.shade400,
      'Digital': Colors.indigo.shade400,
    };

    final categoryIcons = {
      'Travel': Icons.directions_car,
      'Food': Icons.restaurant,
      'Energy': Icons.power,
      'Shopping': Icons.shopping_cart,
      'Home': Icons.home,
      'Waste': Icons.delete,
      'Digital': Icons.play_circle,
    };

    return Column(
      children:
          emissionsByCategory.entries.where((entry) => entry.value > 0).map((
        entry,
      ) {
        final category = entry.key;
        final value = entry.value;
        final percentage =
            totalEmissions > 0 ? (value / totalEmissions * 100) : 0;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: categoryColors[category],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Icon(categoryIcons[category], size: 16),
              const SizedBox(width: 8),
              Text(
                category,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(
                '${value.toStringAsFixed(2)} kg (${percentage.toStringAsFixed(1)}%)',
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.eco,
              size: 48,
              color: theme.colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'No data to display',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first entry to start tracking',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Add Entry',
              onPressed: () {
                Navigator.pushNamed(context, AppConstants.addEntryRoute);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryListItem(EmissionEntry entry, ThemeData theme) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Row(
        children: [
          Text(
            '${entry.totalEmissions.toStringAsFixed(2)} kg CO₂',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              DateFormat('MMM d, yyyy').format(entry.date),
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.secondary,
              ),
            ),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: _buildEntryCategories(entry),
      ),
      leading: _getCategoryAvatar(entry, theme),
      onTap: () {
        Navigator.pushNamed(context, AppConstants.historyRoute);
      },
    );
  }

  // ✅ UPDATED: Entry categories with all 7 categories
  Widget _buildEntryCategories(EmissionEntry entry) {
    final categories = <String>[];

    if (entry.travelType != null) categories.add('Travel');
    if (entry.foodType != null) categories.add('Food');
    if (entry.electricityUsage != null) categories.add('Energy');
    if (entry.shoppingAmount != null) categories.add('Shopping');
    if (entry.homeHeating != null) categories.add('Home');
    if (entry.wasteWeight != null) categories.add('Waste');
    if (entry.streamingHours != null) categories.add('Digital');

    return Text(categories.join(' • '));
  }

  // ✅ UPDATED: Category icons for all 7 categories
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Travel':
        return Icons.directions_car;
      case 'Food':
        return Icons.restaurant;
      case 'Energy':
        return Icons.power;
      case 'Shopping':
        return Icons.shopping_cart;
      case 'Home':
        return Icons.home;
      case 'Waste':
        return Icons.delete;
      case 'Digital':
        return Icons.play_circle;
      default:
        return Icons.eco;
    }
  }

  // ✅ UPDATED: Category avatar for all 7 categories
  Widget _getCategoryAvatar(EmissionEntry entry, ThemeData theme) {
    if (entry.travelType != null) {
      return CircleAvatar(
        backgroundColor: Colors.blue.shade400,
        child: Icon(Icons.directions_car, color: theme.colorScheme.onPrimary),
      );
    } else if (entry.foodType != null) {
      return CircleAvatar(
        backgroundColor: Colors.green.shade400,
        child: Icon(Icons.restaurant, color: theme.colorScheme.onPrimary),
      );
    } else if (entry.electricityUsage != null) {
      return CircleAvatar(
        backgroundColor: Colors.orange.shade400,
        child: Icon(Icons.power, color: theme.colorScheme.onPrimary),
      );
    } else if (entry.shoppingAmount != null) {
      return CircleAvatar(
        backgroundColor: Colors.purple.shade400,
        child: Icon(Icons.shopping_cart, color: theme.colorScheme.onPrimary),
      );
    } else if (entry.homeHeating != null) {
      return CircleAvatar(
        backgroundColor: Colors.brown.shade400,
        child: Icon(Icons.home, color: theme.colorScheme.onPrimary),
      );
    } else if (entry.wasteWeight != null) {
      return CircleAvatar(
        backgroundColor: Colors.red.shade400,
        child: Icon(Icons.delete, color: theme.colorScheme.onPrimary),
      );
    } else if (entry.streamingHours != null) {
      return CircleAvatar(
        backgroundColor: Colors.indigo.shade400,
        child: Icon(Icons.play_circle, color: theme.colorScheme.onPrimary),
      );
    } else {
      return CircleAvatar(
        backgroundColor: theme.colorScheme.secondary,
        child: Icon(Icons.eco, color: theme.colorScheme.onSecondary),
      );
    }
  }
}
