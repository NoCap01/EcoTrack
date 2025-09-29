import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/emission_entry.dart';
import '../constants/env_constants.dart';

class EmissionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _emissionsCollection =>
      _firestore.collection('entries');

  // Build query with pagination support
  Query<Map<String, dynamic>> getUserEmissionsQuery(
    String userId, {
    String timeFilter = 'all',
    int limit = 10,
    DocumentSnapshot? startAfterDocument,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection('entries')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true);

    // Apply time filter
    if (timeFilter != 'all') {
      final now = DateTime.now();
      DateTime filterDate;

      switch (timeFilter) {
        case 'week':
          filterDate = now.subtract(const Duration(days: 7));
          break;
        case 'month':
          filterDate = DateTime(now.year, now.month - 1, now.day);
          break;
        case 'year':
          filterDate = DateTime(now.year - 1, now.month, now.day);
          break;
        default:
          filterDate = DateTime(1970); // Beginning of time
      }

      query = query.where('date',
          isGreaterThanOrEqualTo: Timestamp.fromDate(filterDate));
    }

    // Apply pagination
    if (startAfterDocument != null) {
      query = query.startAfterDocument(startAfterDocument);
    }

    return query.limit(limit);
  }

  // Add a new emission entry to Firestore
  Future<DocumentReference> addEmissionEntry(EmissionEntry entry) async {
    try {
      return await _emissionsCollection.add(entry.toMap());
    } catch (e) {
      debugPrint('Error adding emission entry: $e');
      rethrow;
    }
  }

  // Update an emission entry in Firestore
  Future<void> updateEmissionEntry(EmissionEntry entry) async {
    try {
      await _emissionsCollection.doc(entry.id).update(entry.toMap());
    } catch (e) {
      debugPrint('Error updating emission entry: $e');
      rethrow;
    }
  }

  // Delete an emission entry from Firestore
  Future<void> deleteEmissionEntry(String entryId) async {
    try {
      await _emissionsCollection.doc(entryId).delete();
    } catch (e) {
      debugPrint('Error deleting emission entry: $e');
      rethrow;
    }
  }

  // Generate eco-friendly tips using Gemini AI based on user's emission data
  Future<String> generateEcoTips(List<EmissionEntry> entries) async {
    try {
      final apiKey = EnvConstants.geminiApiKey;
      if (apiKey.isEmpty) {
        throw Exception('Gemini API key not configured');
      }

      // Initialize Google Generative AI with API key
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);

      // Create a summary of the user's emission data
      final categorySummary = _createEmissionSummary(entries);

      // Create the prompt for Gemini
      final prompt = """
Based on the following carbon emission data, provide 3-5 personalized eco-friendly tips to help reduce the carbon footprint:

$categorySummary

Focus on practical, actionable advice that addresses the user's highest emission categories.
Keep each tip concise (1-2 sentences) and specific to the data provided.
""";
      final content = Content.text(prompt);
      final response = await model.generateContent([content]);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception('Failed to generate eco tips: Empty response');
      }

      return responseText;
    } catch (e) {
      debugPrint('Error generating eco tips: $e');
      throw Exception('Failed to generate eco tips: $e');
    }
  }

  // Helper method to create a summary of emissions by category
  String _createEmissionSummary(List<EmissionEntry> entries) {
    // Calculate total emissions by category
    final Map<EmissionCategory, double> categoryTotals = {
      EmissionCategory.travel: 0.0,
      EmissionCategory.food: 0.0,
      EmissionCategory.electricity: 0.0,
      EmissionCategory.shopping: 0.0,
    };

    // Count entries by category
    final Map<EmissionCategory, int> categoryCounts = {
      EmissionCategory.travel: 0,
      EmissionCategory.food: 0,
      EmissionCategory.electricity: 0,
      EmissionCategory.shopping: 0,
    };

    // Process entries
    for (final entry in entries) {
      categoryTotals[entry.category] =
          (categoryTotals[entry.category] ?? 0) + entry.totalEmissions;
      categoryCounts[entry.category] =
          (categoryCounts[entry.category] ?? 0) + 1;
    }

    // Create summary text
    final StringBuffer summary = StringBuffer();
    summary.writeln('Emission Summary:');

    categoryTotals.forEach((category, total) {
      if (categoryCounts[category]! > 0) {
        summary.writeln(
          '- ${category.toString().split('.').last}: ${total.toStringAsFixed(2)} kg CO2 (${categoryCounts[category]} entries)',
        );
      }
    });

    return summary.toString();
  }
}
