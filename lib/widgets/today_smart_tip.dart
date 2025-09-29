import 'dart:async';
import 'package:flutter/material.dart';

class TodaysSmartTip extends StatefulWidget {
  const TodaysSmartTip({Key? key}) : super(key: key);

  @override
  State<TodaysSmartTip> createState() => _TodaysSmartTipState();
}

class _TodaysSmartTipState extends State<TodaysSmartTip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  int _currentIndex = 0;
  Timer? _timer;

  final List<String> _tips = [
    '🚴‍♂️ Bike for short trips - saves 1.5kg CO₂ daily',
    '💡 Switch to LED bulbs - 80% less energy use',
    '🥗 Try plant-based meals - reduce emissions by 50%',
    '🚌 Use public transport - 75% less CO₂ than driving',
    '🔌 Unplug devices when not in use - saves 10% energy',
    '♻️ Recycle plastic bottles - prevent 0.3kg CO₂ each',
    '🌡️ Lower thermostat by 1°C - saves 8% energy',
    '🚰 Take 5-minute showers - save water & energy',
    '🌱 Support local farmers - reduce transport emissions',
    '📱 Use digital receipts - save paper & trees',
    '🏠 Air-dry clothes instead of using dryer',
    '🚗 Combine errands in one trip - save fuel',
    '💧 Fix water leaks immediately - save resources',
    '🌿 Plant a tree this weekend - absorb 22kg CO₂/year',
    '📦 Choose products with less packaging',
    '☕ Use a reusable coffee cup - save 500 cups/year',
    '🍃 Walk or bike to nearby places instead of driving',
    '🔋 Use rechargeable batteries - last 500x longer',
    '🌞 Open blinds for natural light during day',
    '🚲 Maintain your bike - lasts longer, rides better',
    '🥤 Use a reusable water bottle daily',
    '📚 Borrow books instead of buying new ones',
    '🧺 Use cold water for washing clothes when possible',
    '🍅 Grow herbs on your windowsill - fresh & local',
    '📺 Turn off TV when not watching - saves standby power',
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.forward();

    // Start continuous cycling every 3 seconds
    _timer = Timer.periodic(Duration(seconds: 3), (timer) {
      _nextTip();
    });
  }

  void _nextTip() {
    _controller.reverse().then((_) {
      setState(() {
        _currentIndex = (_currentIndex + 1) % _tips.length;
      });
      _controller.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65,
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.shade50,
            Colors.green.shade100,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade100.withOpacity(0.5),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Animated icon
          AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: 0.8 + (_fadeAnimation.value * 0.2),
                child: Icon(
                  Icons.tips_and_updates,
                  color: Colors.green.shade700,
                  size: 28,
                ),
              );
            },
          ),

          SizedBox(width: 12),

          // Animated tip text
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                _tips[_currentIndex],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade800,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          // Running indicator dots
          SizedBox(width: 8),
          _buildRunningIndicator(),
        ],
      ),
    );
  }

  Widget _buildRunningIndicator() {
    return Row(
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            double opacity = (((_controller.value * 3) + index) % 3) / 3;
            return Container(
              width: 4,
              height: 4,
              margin: EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green.shade400.withOpacity(opacity),
              ),
            );
          },
        );
      }),
    );
  }
}
