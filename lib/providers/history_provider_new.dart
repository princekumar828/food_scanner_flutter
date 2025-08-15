import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/food_analysis.dart';
import '../utils/constants.dart';

// History state provider
final historyProvider = StateNotifierProvider<HistoryNotifier, HistoryState>((
  ref,
) {
  return HistoryNotifier();
});

class HistoryState {
  final List<ScanHistoryItem> items;
  final bool isLoading;
  final String? error;

  const HistoryState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  HistoryState copyWith({
    List<ScanHistoryItem>? items,
    bool? isLoading,
    String? error,
  }) {
    return HistoryState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class HistoryNotifier extends StateNotifier<HistoryState> {
  HistoryNotifier() : super(const HistoryState()) {
    // Load history immediately when provider is created
    loadHistory();
  }

  Future<String?> _copyImageToPermanentStorage(
    String temporaryPath,
    String analysisId,
  ) async {
    try {
      final file = File(temporaryPath);
      if (!await file.exists()) {
        debugPrint(
          'HistoryProvider: Source image file does not exist: $temporaryPath',
        );
        return null;
      }

      // Get the app documents directory for permanent storage
      final appDir = await getApplicationDocumentsDirectory();
      final historyImagesDir = Directory('${appDir.path}/history_images');

      // Create directory if it doesn't exist
      if (!await historyImagesDir.exists()) {
        await historyImagesDir.create(recursive: true);
      }

      // Create a unique filename using the analysis ID
      final extension = temporaryPath.split('.').last;
      final permanentPath = '${historyImagesDir.path}/$analysisId.$extension';

      // Copy the file to permanent storage
      await file.copy(permanentPath);

      debugPrint(
        'HistoryProvider: Image copied to permanent storage: $permanentPath',
      );
      return permanentPath;
    } catch (e) {
      debugPrint(
        'HistoryProvider: Error copying image to permanent storage: $e',
      );
      return null;
    }
  }

  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final box = Hive.box(AppConstants.scanHistoryBox);
      final items = <ScanHistoryItem>[];

      debugPrint('Loading history from Hive box. Total items: ${box.length}');
      debugPrint('Box keys: ${box.keys.toList()}');

      // Iterate through all stored values (using keys)
      for (final key in box.keys) {
        final item = box.get(key);
        debugPrint('Loading item with key "$key": ${item?.runtimeType}');

        if (item != null) {
          try {
            Map<String, dynamic> itemMap;

            // Handle different data types that might be stored
            if (item is Map<String, dynamic>) {
              itemMap = item;
            } else if (item is Map) {
              itemMap = Map<String, dynamic>.from(item);
            } else {
              debugPrint(
                'Unexpected item type for key "$key": ${item.runtimeType}',
              );
              continue;
            }

            // The stored data is FoodAnalysis JSON, need to create ScanHistoryItem
            final analysis = FoodAnalysis.fromJson(itemMap);

            // Try to get the permanent image path
            String? permanentImagePath;
            final extension = analysis.fileId.contains('.')
                ? analysis.fileId.split('.').last
                : 'jpg';
            try {
              final appDir = await getApplicationDocumentsDirectory();
              final potentialPath =
                  '${appDir.path}/history_images/$key.$extension';
              final file = File(potentialPath);
              if (await file.exists()) {
                permanentImagePath = potentialPath;
                debugPrint(
                  'HistoryProvider: Found permanent image: $permanentImagePath',
                );
              }
            } catch (e) {
              debugPrint(
                'HistoryProvider: Error checking for permanent image: $e',
              );
            }

            final historyItem = ScanHistoryItem(
              id: key.toString(),
              imagePath: permanentImagePath ?? analysis.fileId,
              analysis: analysis,
              timestamp: analysis.timestamp,
            );

            items.add(historyItem);
            debugPrint('Successfully loaded item: ${historyItem.id}');
          } catch (e, stackTrace) {
            debugPrint('Error parsing history item with key "$key": $e');
            debugPrint('Stack trace: $stackTrace');
            debugPrint('Item data: $item');
          }
        }
      }

      // Sort by timestamp (newest first)
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      debugPrint('Successfully loaded ${items.length} history items');
      state = state.copyWith(items: items, isLoading: false);
    } catch (e, stackTrace) {
      debugPrint('Error loading history: $e');
      debugPrint('Stack trace: $stackTrace');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      final box = Hive.box(AppConstants.scanHistoryBox);

      // Find the item by id and delete it
      for (int i = 0; i < box.length; i++) {
        final item = box.getAt(i);
        if (item != null && item is Map && item['id'] == id) {
          await box.deleteAt(i);
          break;
        }
      }

      // Reload history
      await loadHistory();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> clearAllHistory() async {
    try {
      final box = Hive.box(AppConstants.scanHistoryBox);
      await box.clear();
      state = state.copyWith(items: []);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> saveAnalysis(FoodAnalysis analysis, {String? imagePath}) async {
    try {
      debugPrint('HistoryProvider: Starting to save analysis...');

      final box = Hive.box(AppConstants.scanHistoryBox);
      debugPrint('HistoryProvider: Got box, current length: ${box.length}');
      debugPrint('HistoryProvider: Box keys: ${box.keys.toList()}');

      final key = analysis.timestamp.millisecondsSinceEpoch.toString();
      final jsonData = analysis.toJson();

      debugPrint('HistoryProvider: Saving with key: $key');
      debugPrint('HistoryProvider: JSON data keys: ${jsonData.keys.toList()}');

      await box.put(key, jsonData);

      debugPrint('HistoryProvider: Data saved to Hive');
      debugPrint('HistoryProvider: Box length after save: ${box.length}');
      debugPrint('HistoryProvider: Box keys after save: ${box.keys.toList()}');

      // Verify the data was actually saved
      final savedData = box.get(key);
      debugPrint(
        'HistoryProvider: Verification - retrieved data: ${savedData != null ? 'Found' : 'NOT FOUND'}',
      );

      // Force Hive to flush to disk
      await box.flush();
      debugPrint('HistoryProvider: Flushed box to disk');

      // Copy image to permanent storage if provided
      String? permanentImagePath;
      if (imagePath != null) {
        permanentImagePath = await _copyImageToPermanentStorage(imagePath, key);
      }

      // Create a new history item and add to state
      final historyItem = ScanHistoryItem(
        id: key,
        imagePath:
            permanentImagePath ??
            analysis.fileId, // Use permanent path or fallback to fileId
        analysis: analysis,
        timestamp: analysis.timestamp,
      );

      final updatedItems = [...state.items, historyItem];
      state = state.copyWith(items: updatedItems);

      debugPrint(
        'HistoryProvider: Updated state with ${updatedItems.length} items',
      );
    } catch (e, stackTrace) {
      debugPrint('HistoryProvider: Error saving analysis: $e');
      debugPrint('HistoryProvider: Stack trace: $stackTrace');
      state = state.copyWith(error: 'Failed to save analysis: $e');
    }
  }
}

class ScanHistoryItem {
  final String id;
  final String imagePath;
  final FoodAnalysis analysis;
  final DateTime timestamp;

  ScanHistoryItem({
    required this.id,
    required this.imagePath,
    required this.analysis,
    required this.timestamp,
  });

  factory ScanHistoryItem.fromMap(Map<String, dynamic> map) {
    return ScanHistoryItem(
      id: map['id'] ?? '',
      imagePath: map['imagePath'] ?? '',
      analysis: FoodAnalysis.fromJson(
        Map<String, dynamic>.from(map['analysis'] ?? {}),
      ),
      timestamp: DateTime.parse(
        map['timestamp'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imagePath': imagePath,
      'analysis': analysis.toJson(),
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
