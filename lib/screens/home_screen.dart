import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_drawer.dart';
import 'dashboard_screen.dart';
import 'add_entry_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/today_smart_tip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final PageController _pageController;

  final List<String> _titles = ['Dashboard', 'Add Entry', 'History', 'Profile'];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _changePage(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: GestureDetector(
              onTap: () => _changePage(3),
              child: Hero(
                tag: 'profile_image',
                child: ProfileAvatar(
                  imageUrl: user?.profileImageUrl,
                  radius: 18,
                  backgroundColor: theme.colorScheme.primaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // Dashboard with simple tip
          Column(
            children: [
              TodaysSmartTip(),
              Expanded(child: DashboardScreen()),
            ],
          ),

          _KeepAliveWrapper(child: AddEntryScreen()),
          _KeepAliveWrapper(child: HistoryScreen()),
          _KeepAliveWrapper(child: ProfileScreen()),
        ],
      ),
      bottomNavigationBar: SalomonBottomBar(
        currentIndex: _currentIndex,
        onTap: _changePage,
        items: [
          SalomonBottomBarItem(
            icon: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            selectedColor: theme.colorScheme.primary,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.add_circle),
            title: const Text('Add Entry'),
            selectedColor: theme.colorScheme.secondary,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.history),
            title: const Text('History'),
            selectedColor: theme.colorScheme.tertiary,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.person),
            title: const Text('Profile'),
            selectedColor: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

class _KeepAliveWrapper extends StatefulWidget {
  final Widget child;

  const _KeepAliveWrapper({required this.child});

  @override
  State<_KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<_KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
