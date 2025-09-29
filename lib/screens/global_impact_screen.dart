import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:eco_track_new/models/emission_entry.dart';
import 'package:eco_track_new/providers/emission_provider.dart';

class GlobalImpactScreen extends StatefulWidget {
  const GlobalImpactScreen({super.key});

  @override
  State<GlobalImpactScreen> createState() => _GlobalImpactScreenState();
}

class _GlobalImpactScreenState extends State<GlobalImpactScreen>
    with SingleTickerProviderStateMixin {
  late MapController _mapController;
  LatLng _userLocation = const LatLng(28.6139, 77.2090); // Default Delhi
  List<EmissionMarker> _emissionMarkers = [];
  String _selectedLayer = 'personal'; // personal, community, global
  bool _isLoadingLocation = true;
  late TabController _layerTabController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _layerTabController = TabController(length: 3, vsync: this);
    _getCurrentLocation();
    _loadEmissionData();
  }

  @override
  void dispose() {
    _layerTabController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        setState(() {
          _userLocation = LatLng(position.latitude, position.longitude);
          _isLoadingLocation = false;
        });
        _mapController.move(_userLocation, 10.0);
      }
    } catch (e) {
      setState(() => _isLoadingLocation = false);
      debugPrint('Error getting location: $e');
    }
  }

  Future<void> _loadEmissionData() async {
    final emissionProvider =
        Provider.of<EmissionProvider>(context, listen: false);
    final entries = emissionProvider.entries;

    setState(() {
      _emissionMarkers = entries.map((entry) {
        return EmissionMarker(
          id: entry.id,
          position: LatLng(
            // ✅ FIXED: Generate random locations around user for demo
            _userLocation.latitude + (Random().nextDouble() - 0.5) * 0.1,
            _userLocation.longitude + (Random().nextDouble() - 0.5) * 0.1,
          ),
          emission: entry,
          intensity: _calculateIntensity(entry.totalEmissions),
        );
      }).toList();
    });
  }

  double _calculateIntensity(double emissions) {
    // Normalize emission value to 0.3-1.0 for visual representation
    return (emissions / 50.0).clamp(0.3, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Global Impact'),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        bottom: TabBar(
          controller: _layerTabController,
          onTap: (index) {
            setState(() {
              _selectedLayer = ['personal', 'community', 'global'][index];
            });
          },
          tabs: const [
            Tab(text: 'Personal', icon: Icon(Icons.person)),
            Tab(text: 'Community', icon: Icon(Icons.group)),
            Tab(text: 'Global', icon: Icon(Icons.public)),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Main Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _userLocation, // ✅ FIXED: Use initialCenter
              initialZoom: 10.0, // ✅ FIXED: Use initialZoom
              maxZoom: 18.0,
              minZoom: 2.0,
              onTap: (tapPosition, point) => _handleMapTap(point),
            ),
            children: [
              // Base Map Layer
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.ecotrack',
              ),

              // Emission Heatmap Layer
              if (_selectedLayer == 'personal') _buildPersonalLayer(),
              if (_selectedLayer == 'community') _buildCommunityLayer(),
              if (_selectedLayer == 'global') _buildGlobalLayer(),

              // User Location Marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: _userLocation,
                    width: 60,
                    height: 60,
                    child: Container(
                      // ✅ FIXED: Use child instead of builder
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Map Controls
          Positioned(
            top: 16,
            right: 16,
            child: Column(
              children: [
                _buildMapControl(
                  Icons.my_location,
                  'My Location',
                  () => _mapController.move(_userLocation, 12.0),
                ),
                const SizedBox(height: 8),
                _buildMapControl(
                  Icons.zoom_in,
                  'Zoom In',
                  () => _mapController.move(
                    _mapController.camera.center,
                    _mapController.camera.zoom + 1,
                  ),
                ),
                const SizedBox(height: 8),
                _buildMapControl(
                  Icons.zoom_out,
                  'Zoom Out',
                  () => _mapController.move(
                    _mapController.camera.center,
                    _mapController.camera.zoom - 1,
                  ),
                ),
              ],
            ),
          ),

          // Loading Indicator
          if (_isLoadingLocation)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPersonalLayer() {
    return MarkerLayer(
      markers: _emissionMarkers.map((marker) {
        return Marker(
          point: marker.position,
          width: 40 + (marker.intensity * 20),
          height: 40 + (marker.intensity * 20),
          child: GestureDetector(
            // ✅ FIXED: Use child instead of builder
            onTap: () => _showEmissionDetails(marker.emission),
            child: Container(
              decoration: BoxDecoration(
                color: _getEmissionColor(marker.emission.totalEmissions)
                    .withOpacity(marker.intensity),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: Text(
                  '${marker.emission.totalEmissions.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCommunityLayer() {
    // Simulate community data - in real app, fetch from server
    return MarkerLayer(
      markers: List.generate(20, (index) {
        final lat =
            _userLocation.latitude + (Random().nextDouble() - 0.5) * 0.2;
        final lng =
            _userLocation.longitude + (Random().nextDouble() - 0.5) * 0.2;
        final emissions = Random().nextDouble() * 100 + 10;

        return Marker(
          point: LatLng(lat, lng),
          width: 30,
          height: 30,
          child: GestureDetector(
            // ✅ FIXED: Use child instead of builder
            onTap: () => _showCommunityInfo(emissions),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.7),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.group,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildGlobalLayer() {
    // Global emission hotspots (simulated data)
    final globalHotspots = [
      {
        'name': 'Delhi, India',
        'lat': 28.6139,
        'lng': 77.2090,
        'emissions': 250
      },
      {
        'name': 'Beijing, China',
        'lat': 39.9042,
        'lng': 116.4074,
        'emissions': 300
      },
      {
        'name': 'Los Angeles, USA',
        'lat': 34.0522,
        'lng': -118.2437,
        'emissions': 200
      },
      {'name': 'London, UK', 'lat': 51.5074, 'lng': -0.1278, 'emissions': 150},
    ];

    return MarkerLayer(
      markers: globalHotspots.map((hotspot) {
        return Marker(
          point: LatLng(hotspot['lat'] as double, hotspot['lng'] as double),
          width: 60,
          height: 60,
          child: GestureDetector(
            // ✅ FIXED: Use child instead of builder
            onTap: () => _showGlobalHotspotInfo(hotspot),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.8),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.3),
                    blurRadius: 15,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.public, color: Colors.white, size: 20),
                  Text(
                    '${hotspot['emissions']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMapControl(IconData icon, String tooltip, VoidCallback onTap) {
    return Material(
      borderRadius: BorderRadius.circular(8),
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.grey[700]),
        ),
      ),
    );
  }

  Color _getEmissionColor(double emissions) {
    if (emissions < 20) return Colors.green;
    if (emissions < 50) return Colors.yellow;
    if (emissions < 100) return Colors.orange;
    return Colors.red;
  }

  void _handleMapTap(LatLng point) {
    // Handle general map taps - maybe show area info
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Tapped at: ${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showEmissionDetails(EmissionEntry emission) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.4,
        maxChildSize: 0.8,
        minChildSize: 0.3,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Emission details
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getEmissionColor(emission.totalEmissions)
                          .withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.co2,
                      color: _getEmissionColor(emission.totalEmissions),
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personal Emission',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '${emission.totalEmissions.toStringAsFixed(2)} kg CO₂',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color:
                                    _getEmissionColor(emission.totalEmissions),
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Category breakdown
              Text(
                'Category Breakdown',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),

              // ✅ FIXED: Use proper enum properties
              if (emission.travelDistance != null)
                _buildCategoryTile('Travel', '${emission.travelDistance} km',
                    Icons.directions_car),
              if (emission.foodType != null)
                _buildCategoryTile(
                    'Food',
                    emission.foodType.toString().split('.').last,
                    Icons.restaurant),
              if (emission.electricityUsage != null)
                _buildCategoryTile(
                    'Energy', '${emission.electricityUsage} kWh', Icons.power),

              const SizedBox(height: 24),

              // Action suggestions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.green.shade600),
                        const SizedBox(width: 8),
                        Text(
                          'Reduction Tips',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Try biking or public transport for short trips\n'
                      '• Use energy-efficient appliances\n'
                      '• Consider plant-based meals 2-3 times a week',
                      style: TextStyle(color: Colors.green.shade700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTile(String category, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(child: Text(category)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showCommunityInfo(double emissions) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Community Impact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Average Community Emission: ${emissions.toStringAsFixed(1)} kg CO₂'),
            const SizedBox(height: 8),
            Text('Users in this area: ${Random().nextInt(50) + 10}'),
            const SizedBox(height: 8),
            Text(
                'Collective reduction this month: ${Random().nextInt(500) + 100} kg CO₂'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showGlobalHotspotInfo(Map<String, dynamic> hotspot) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Global Hotspot: ${hotspot['name']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Average Emissions: ${hotspot['emissions']} kg CO₂ per person'),
            const SizedBox(height: 8),
            const Text('This is a high-emission area. Consider:'),
            const SizedBox(height: 4),
            const Text('• Supporting renewable energy initiatives'),
            const Text('• Choosing sustainable transport options'),
            const Text('• Advocating for cleaner air policies'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// Supporting data models
class EmissionMarker {
  final String id;
  final LatLng position;
  final EmissionEntry emission;
  final double intensity;

  EmissionMarker({
    required this.id,
    required this.position,
    required this.emission,
    required this.intensity,
  });
}
