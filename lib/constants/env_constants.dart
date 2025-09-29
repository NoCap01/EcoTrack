import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConstants {
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  // Validate required environment variables
  static bool validateEnv() {
    final requiredVars = ['GEMINI_API_KEY'];
    final missingVars =
        requiredVars.where((v) => dotenv.env[v]?.isEmpty ?? true);

    if (missingVars.isNotEmpty) {
      print(
          'Missing required environment variables: ${missingVars.join(', ')}');
      return false;
    }

    return true;
  }
}
