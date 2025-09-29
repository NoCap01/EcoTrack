import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/emission_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/profile_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _displayNameController;
  File? _imageFile;
  bool _isUploading = false;
  bool _isCompressing = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _displayNameController = TextEditingController(
      text: authProvider.user?.displayName ?? '',
    );
    _tabController = TabController(length: 2, vsync: this);

    final emissionProvider =
        Provider.of<EmissionProvider>(context, listen: false);
    if (authProvider.user != null) {
      emissionProvider.loadUserEmissions(authProvider.user!.uid);
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<File?> _compressImage(XFile? pickedFile) async {
    if (pickedFile == null) return null;

    try {
      setState(() => _isCompressing = true);
      final file = File(pickedFile.path);
      final fileSize = await file.length();
      final fileSizeInMB = fileSize / (1024 * 1024);

      if (fileSizeInMB <= 1) return file;

      final dir = await path_provider.getTemporaryDirectory();
      final targetPath =
          '${dir.absolute.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: fileSizeInMB > 5 ? 50 : 70,
        minWidth: 800,
        minHeight: 800,
      );

      return compressedFile != null ? File(compressedFile.path) : file;
    } catch (e) {
      debugPrint('Error compressing image: $e');
      return File(pickedFile.path);
    } finally {
      if (mounted) setState(() => _isCompressing = false);
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (pickedFile != null) {
        final compressedFile = await _compressImage(pickedFile);
        if (mounted && compressedFile != null) {
          setState(() => _imageFile = compressedFile);
        }
      }
    } catch (e) {
      if (mounted) _showErrorSnackBar('Error selecting image: $e');
    }
  }

  Future<void> _takePhoto() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (pickedFile != null) {
        final compressedFile = await _compressImage(pickedFile);
        if (mounted && compressedFile != null) {
          setState(() => _imageFile = compressedFile);
        }
      }
    } catch (e) {
      if (mounted) _showErrorSnackBar('Error taking photo: $e');
    }
  }

  Future<void> _generateAvatar() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      setState(() => _isUploading = true);
      final success = await authProvider.generateNewAvatar(
        name: _displayNameController.text.trim(),
      );
      if (success && mounted)
        _showSuccessSnackBar('Avatar generated successfully');
    } catch (e) {
      if (mounted) _showErrorSnackBar('Error generating avatar: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _imageFile = null;
        });
      }
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUploading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUser = authProvider.user;
      if (currentUser == null) throw 'User not found';

      String? newProfileUrl;
      if (_imageFile != null) {
        if (!await _imageFile!.exists())
          throw 'Selected image file no longer exists';
        newProfileUrl =
            await authProvider.uploadProfileImage(currentUser.uid, _imageFile!);
        if (newProfileUrl == null) throw 'Failed to upload profile image';
      }

      final success = await authProvider.updateProfile(
        displayName: _displayNameController.text.trim(),
        profileImageUrl: newProfileUrl,
      );

      if (!mounted) return;
      if (!success) throw 'Failed to update profile';

      setState(() {
        _imageFile = null;
        if (newProfileUrl != null) authProvider.refreshUser();
      });

      _showSuccessSnackBar('Profile updated successfully');
    } catch (e) {
      if (mounted) _showErrorSnackBar('Error updating profile: $e');
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(message), backgroundColor: AppConstants.errorColor),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(message), backgroundColor: AppConstants.successColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        body: Center(
          child: Text(
            'User not found',
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.colorScheme.onSurface),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Stack(
        children: [
          NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              _buildSliverAppBar(user, theme),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildProfileTab(user, theme),
                _buildStatisticsTab(theme),
              ],
            ),
          ),
          if (_isCompressing || _isUploading) _buildLoadingOverlay(theme),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(dynamic user, ThemeData theme) {
    return SliverAppBar(
      expandedHeight: 340,
      floating: false,
      pinned: true,
      backgroundColor: theme.colorScheme.primary,
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primary,
                theme.colorScheme.primary.withOpacity(0.9),
                theme.colorScheme.secondary.withOpacity(0.7),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Decorative background elements
              Positioned(
                top: -80,
                right: -80,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
              Positioned(
                top: 60,
                right: 30,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: 20,
                left: -30,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.06),
                  ),
                ),
              ),
              // Main content
              Positioned(
                bottom: 70,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    // Profile Avatar with modern design
                    Hero(
                      tag: 'profile_avatar_header',
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Colors.white,
                              Colors.white.withOpacity(0.9),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: _imageFile != null
                              ? CircleAvatar(
                                  radius: 50,
                                  backgroundImage: FileImage(_imageFile!),
                                  backgroundColor: Colors.grey[100],
                                )
                              : Consumer<AuthProvider>(
                                  builder: (context, authProvider, _) =>
                                      ProfileAvatar(
                                    imageUrl:
                                        authProvider.user?.profileImageUrl,
                                    radius: 50,
                                    backgroundColor: Colors.grey[100],
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // User Info with modern styling
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        children: [
                          Text(
                            user.displayName ?? 'User',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                              letterSpacing: 0.5,
                              shadows: [
                                Shadow(
                                  color: Colors.black26,
                                  offset: Offset(0, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.email_outlined,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    user.email ?? '',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(25)),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              tabs: const [
                Tab(
                  height: 60,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_outline_rounded, size: 20),
                      SizedBox(height: 4),
                      Text('PROFILE'),
                    ],
                  ),
                ),
                Tab(
                  height: 60,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.analytics_outlined, size: 20),
                      SizedBox(height: 4),
                      Text('STATISTICS'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileTab(dynamic user, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildProfileImageSection(user, theme),
            const SizedBox(height: 24),
            _buildAccountInfoCard(user, theme),
            const SizedBox(height: 16),
            _buildSettingsCard(theme),
            const SizedBox(height: 24),
            _buildActionButtons(theme),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImageSection(dynamic user, ThemeData theme) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withOpacity(0.08),
              theme.colorScheme.secondary.withOpacity(0.04),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: theme.colorScheme.primary.withOpacity(0.15),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: AppConstants.getPrimaryGradient(context),
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withOpacity(0.25),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.surface,
                      border: Border.all(
                        color: theme.colorScheme.surface,
                        width: 3,
                      ),
                    ),
                    child: Hero(
                      tag: 'profile_image_main',
                      child: _imageFile != null
                          ? CircleAvatar(
                              radius: 55,
                              backgroundImage: FileImage(_imageFile!),
                              backgroundColor: Colors.grey[100],
                            )
                          : Consumer<AuthProvider>(
                              builder: (context, authProvider, _) =>
                                  ProfileAvatar(
                                imageUrl: authProvider.user?.profileImageUrl,
                                radius: 55,
                                backgroundColor: Colors.grey[100],
                              ),
                            ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: _buildImagePickerButton(theme),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Profile Picture',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap the camera icon to update your photo',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePickerButton(ThemeData theme) {
    return PopupMenuButton(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      icon: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppConstants.getPrimaryGradient(context),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          border: Border.all(color: theme.colorScheme.surface, width: 3),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child:
            const Icon(Icons.camera_alt_rounded, size: 18, color: Colors.white),
      ),
      itemBuilder: (context) => [
        _buildPopupMenuItem('gallery', 'Choose from Gallery',
            Icons.photo_library_rounded, theme),
        _buildPopupMenuItem(
            'camera', 'Take Photo', Icons.camera_alt_rounded, theme),
        _buildPopupMenuItem(
            'generate', 'Generate Avatar', Icons.auto_awesome_rounded, theme),
      ],
      onSelected: (value) {
        switch (value) {
          case 'gallery':
            _pickImage();
            break;
          case 'camera':
            _takePhoto();
            break;
          case 'generate':
            _generateAvatar();
            break;
        }
      },
    );
  }

  PopupMenuItem _buildPopupMenuItem(
      String value, String text, IconData icon, ThemeData theme) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: theme.colorScheme.onSurface),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountInfoCard(dynamic user, ThemeData theme) {
    return Container(
      decoration: AppConstants.getCardDecoration(context),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
              'Account Information', Icons.account_circle_rounded, theme),
          const SizedBox(height: 20),
          _buildInfoField(context, 'Email', user.email, Icons.email_rounded,
              isEditable: false),
          const SizedBox(height: 16),
          _buildInfoField(
            context,
            'Display Name',
            null,
            Icons.person_rounded,
            isEditable: true,
            controller: _displayNameController,
            validator: Validators.validateName,
          ),
          if (user.createdAt != null) ...[
            const SizedBox(height: 16),
            _buildInfoField(
              context,
              'Member Since',
              DateFormat('MMMM d, yyyy').format(user.createdAt),
              Icons.calendar_today_rounded,
              isEditable: false,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingsCard(ThemeData theme) {
    return Container(
      decoration: AppConstants.getCardDecoration(context),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('Settings', Icons.settings_rounded, theme),
          const SizedBox(height: 20),
          _buildSettingsTile(
            context,
            'Dark Mode',
            'Toggle between light and dark theme',
            Icons.dark_mode_rounded,
            trailing: Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) => Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) => themeProvider.toggleTheme(),
                activeColor: theme.colorScheme.primary,
              ),
            ),
          ),
          _buildDivider(theme),
          _buildSettingsTile(
            context,
            'Avatar',
            'Generate a new avatar based on your name',
            Icons.auto_awesome_rounded,
            onTap: _generateAvatar,
          ),
          _buildDivider(theme),
          _buildSettingsTile(
            context,
            'Notifications',
            'Manage your notification preferences',
            Icons.notifications_rounded,
            onTap: () => Navigator.pushNamed(context, '/notification-settings'),
          ),
          _buildDivider(theme),
          _buildSettingsTile(
            context,
            'Privacy',
            'Manage your privacy settings',
            Icons.privacy_tip_rounded,
            onTap: () => Navigator.pushNamed(context, '/privacy-settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader(String title, IconData icon, ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: theme.colorScheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Divider(color: theme.dividerColor),
    );
  }

  Widget _buildActionButtons(ThemeData theme) {
    final authProvider = Provider.of<AuthProvider>(context);
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            text: 'Update Profile',
            onPressed: _updateProfile,
            isLoading: _isUploading || authProvider.loading,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            text: 'Logout',
            onPressed: () async {
              await authProvider.signOut();
              if (mounted) {
                Navigator.pushReplacementNamed(
                    context, AppConstants.loginRoute);
              }
            },
            type: ButtonType.outline,
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticsTab(ThemeData theme) {
    return Consumer<EmissionProvider>(
      builder: (context, emissionProvider, _) {
        if (emissionProvider.loading) return _buildLoadingState(theme);
        if (emissionProvider.entries.isEmpty) return _buildEmptyState(theme);
        return _buildStatisticsContent(emissionProvider, theme);
      },
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading statistics...',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.bar_chart_rounded,
                  size: 64, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 24),
            Text(
              'No data available',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add emission entries to see your statistics',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Add Entry',
              onPressed: () =>
                  Navigator.pushNamed(context, AppConstants.addEntryRoute),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsContent(
      EmissionProvider emissionProvider, ThemeData theme) {
    final entries = emissionProvider.entries;
    final monthlyEmissions = _calculateMonthlyEmissions(entries);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSummaryCard(emissionProvider, theme),
          const SizedBox(height: 16),
          _buildMonthlyTrendCard(monthlyEmissions, theme),
          const SizedBox(height: 16),
          _buildCategoryBreakdownCard(emissionProvider, theme),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(EmissionProvider emissionProvider, ThemeData theme) {
    final entries = emissionProvider.entries;
    return Container(
      decoration: AppConstants.getCardDecoration(context),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('Emissions Summary', Icons.analytics_rounded, theme),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatCard(
                'Total',
                '${emissionProvider.totalEmissions.toStringAsFixed(1)} kg',
                Icons.co2_rounded,
                theme,
              ),
              const SizedBox(width: 8),
              _buildStatCard(
                'Entries',
                entries.length.toString(),
                Icons.list_alt_rounded,
                theme,
              ),
              const SizedBox(width: 8),
              _buildStatCard(
                'Average',
                '${(emissionProvider.totalEmissions / (entries.isNotEmpty ? entries.length : 1)).toStringAsFixed(1)} kg',
                Icons.bar_chart_rounded,
                theme,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, ThemeData theme) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: AppConstants.getPrimaryGradient(context),
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, size: 24, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyTrendCard(
      Map<String, double> monthlyEmissions, ThemeData theme) {
    return Container(
      decoration: AppConstants.getCardDecoration(context),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('Monthly Trend', Icons.trending_up_rounded, theme),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: _buildMonthlyChart(monthlyEmissions, theme),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdownCard(
      EmissionProvider emissionProvider, ThemeData theme) {
    return Container(
      decoration: AppConstants.getCardDecoration(context),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
              'Category Breakdown', Icons.pie_chart_rounded, theme),
          const SizedBox(height: 20),
          _buildCategoryBreakdown(
              emissionProvider.getEmissionsByCategory(), theme),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay(ThemeData theme) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          color: Colors.black.withOpacity(0.3),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary),
                    strokeWidth: 3,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isCompressing
                        ? 'Compressing image...'
                        : 'Updating profile...',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurface),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper methods
  Widget _buildInfoField(
    BuildContext context,
    String label,
    String? value,
    IconData icon, {
    bool isEditable = false,
    TextEditingController? controller,
    String? Function(String?)? validator,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        isEditable
            ? CustomTextField(
                controller: controller!,
                hint: 'Enter $label',
                prefixIcon: Icon(icon),
                validator: validator,
                label: label,
              )
            : Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: theme.colorScheme.outline.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        value ?? '',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
      ],
    );
  }

  Widget _buildSettingsTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon, {
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: theme.colorScheme.primary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
          ],
        ),
      ),
    );
  }

  Map<String, double> _calculateMonthlyEmissions(List<dynamic> entries) {
    final Map<String, double> monthlyData = {};
    final now = DateTime.now();

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final monthKey = DateFormat('MMM').format(month);
      monthlyData[monthKey] = 0.0;
    }

    for (final entry in entries) {
      final entryDate = entry.date;
      if (entryDate.isAfter(DateTime(now.year, now.month - 6, now.day))) {
        final monthKey = DateFormat('MMM').format(entryDate);
        if (monthlyData.containsKey(monthKey)) {
          monthlyData[monthKey] =
              (monthlyData[monthKey] ?? 0.0) + entry.totalEmissions;
        }
      }
    }

    return monthlyData;
  }

  Widget _buildMonthlyChart(Map<String, double> monthlyData, ThemeData theme) {
    if (monthlyData.isEmpty) {
      return Center(
        child: Text(
          'No data available',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      );
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: monthlyData.values.isEmpty
            ? 10
            : (monthlyData.values.reduce((a, b) => a > b ? a : b) * 1.2),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: theme.colorScheme.surface,
            tooltipBorder: BorderSide(color: theme.colorScheme.outline),
            tooltipRoundedRadius: 8,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toStringAsFixed(1)} kg',
                TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < monthlyData.keys.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      monthlyData.keys.elementAt(index),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 32,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                );
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        backgroundColor: Colors.transparent,
        barGroups: monthlyData.entries.map((entry) {
          final index = monthlyData.keys.toList().indexOf(entry.key);
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: entry.value,
                color: theme.colorScheme.primary,
                width: 16,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategoryBreakdown(
      Map<String, double> categoryData, ThemeData theme) {
    if (categoryData.isEmpty) {
      return Center(
        child: Text(
          'No category data available',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      );
    }

    return Column(
      children: categoryData.entries.map((entry) {
        final percentage =
            (entry.value / categoryData.values.reduce((a, b) => a + b)) * 100;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.key,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${entry.value.toStringAsFixed(1)} kg (${percentage.toStringAsFixed(1)}%)',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
