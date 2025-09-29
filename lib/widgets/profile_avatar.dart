import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final VoidCallback? onTap;
  final bool showEditIcon;
  final Color? backgroundColor;

  const ProfileAvatar({
    super.key,
    this.imageUrl,
    this.radius = 40,
    this.onTap,
    this.showEditIcon = false,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor:
                backgroundColor ?? theme.colorScheme.primary.withOpacity(0.2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? _buildAvatarImage(theme)
                  : _buildPlaceholder(theme),
            ),
          ),
          if (showEditIcon && onTap != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.surface,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.edit,
                  size: radius * 0.4,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvatarImage(ThemeData theme) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildPlaceholder(theme);
    }

    // Check if the URL is an SVG image (DiceBear avatars)
    if (imageUrl!.toLowerCase().contains('.svg') ||
        imageUrl!.contains('dicebear')) {
      return SvgPicture.network(
        imageUrl!,
        fit: BoxFit.cover,
        width: radius * 2,
        height: radius * 2,
        placeholderBuilder: (context) => _buildLoadingIndicator(theme),
        headers: const {
          'User-Agent': 'Mozilla/5.0 (compatible; Flutter app)',
        },
      );
    }

    // Regular image with caching
    return CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: BoxFit.cover,
      width: radius * 2,
      height: radius * 2,
      fadeInDuration: const Duration(milliseconds: 300),
      fadeOutDuration: const Duration(milliseconds: 300),
      placeholder: (context, url) => _buildLoadingIndicator(theme),
      errorWidget: (context, url, error) {
        debugPrint('Avatar image error: $error');
        return _buildPlaceholder(theme);
      },
      imageBuilder: (context, imageProvider) => Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
          ),
        ),
      ),
      httpHeaders: const {
        'User-Agent': 'Mozilla/5.0 (compatible; Flutter app)',
      },
    );
  }

  Widget _buildLoadingIndicator(ThemeData theme) {
    return Center(
      child: SizedBox(
        width: radius,
        height: radius,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildPlaceholder(ThemeData theme) {
    return Icon(
      Icons.person,
      size: radius * 1.5,
      color: theme.colorScheme.primary,
    );
  }
}
