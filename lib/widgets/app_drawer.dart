import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import 'profile_avatar.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final user = authProvider.user;
    final theme = Theme.of(context);

    return Drawer(
      child: Column(
        children: [
          // Header
          UserAccountsDrawerHeader(
            accountName: Text(
              user?.displayName ?? 'User',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: Text(
              user?.email ?? '',
              style: const TextStyle(fontSize: 14),
            ),
            currentAccountPicture: ProfileAvatar(
              imageUrl: user?.profileImageUrl,
              radius: 30,
            ),
            decoration: BoxDecoration(color: theme.colorScheme.primary),
          ),

          // Menu items
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(
                context,
                AppConstants.dashboardRoute,
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.add_circle),
            title: const Text('Add Entry'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppConstants.addEntryRoute);
            },
          ),

          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('History'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppConstants.historyRoute);
            },
          ),

          // ✅ NEW: Global Impact Map Button
          ListTile(
            leading: Icon(
              Icons.public,
              color: Colors.green.shade600,
            ),
            title: const Text('Global Impact'),
            subtitle: const Text(
              'See your impact on the world map',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/global-impact');
            },
          ),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppConstants.profileRoute);
            },
          ),

          const Divider(),

          // Theme toggle
          ListTile(
            leading: Icon(
              themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            title: Text(themeProvider.isDarkMode ? 'Light Mode' : 'Dark Mode'),
            onTap: () {
              themeProvider.toggleTheme();
            },
          ),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              Navigator.pop(context);
              await authProvider.signOut();
              Navigator.pushReplacementNamed(context, AppConstants.loginRoute);
            },
          ),

          const Spacer(),

          // App version
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Version ${AppConstants.appVersion}',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
