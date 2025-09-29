import 'dart:math';
import 'package:flutter/foundation.dart';

class AvatarService {
  // Generate an avatar URL from a name using DiceBear API
  static String generateAvatarFromName(String name) {
    try {
      // Ensure name is not empty
      if (name.isEmpty) {
        name = 'user${Random().nextInt(1000)}';
      }

      // Sanitize the name for URL and add randomness for uniqueness
      final sanitizedName = Uri.encodeComponent(name.toLowerCase().trim());
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final seed = '$sanitizedName$timestamp';

      // Use DiceBear API with multiple style options
      final styles = ['avataaars', 'big-smile', 'bottts', 'identicon'];
      final selectedStyle = styles[Random().nextInt(styles.length)];
      
      final url = 'https://api.dicebear.com/7.x/$selectedStyle/svg?seed=$seed&backgroundColor=b6e3f4,c0aede,d1d4f9,ffd93d,ffb3ba&size=200';
      
      debugPrint('AvatarService: Generated avatar URL: $url');
      return url;
    } catch (e) {
      debugPrint('Error generating avatar from name: $e');
      return _getDefaultAvatarUrl();
    }
  }

  // Generate a random avatar URL using DiceBear API
  static String generateRandomAvatar() {
    try {
      // Generate a random seed with timestamp for uniqueness
      final random = Random();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final seed = 'avatar${random.nextInt(10000)}$timestamp';

      // Use different styles randomly
      final styles = ['avataaars', 'big-smile', 'bottts', 'identicon'];
      final selectedStyle = styles[random.nextInt(styles.length)];

      final url = 'https://api.dicebear.com/7.x/$selectedStyle/svg?seed=$seed&backgroundColor=b6e3f4,c0aede,d1d4f9,ffd93d,ffb3ba&size=200';
      
      debugPrint('AvatarService: Generated random avatar URL: $url');
      return url;
    } catch (e) {
      debugPrint('Error generating random avatar: $e');
      return _getDefaultAvatarUrl();
    }
  }

  // Get default avatar URL
  static String _getDefaultAvatarUrl() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'https://api.dicebear.com/7.x/avataaars/svg?seed=default$timestamp&backgroundColor=b6e3f4&size=200';
  }
}
