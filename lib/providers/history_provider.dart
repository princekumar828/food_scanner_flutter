import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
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
  HistoryNotifier() : super(const HistoryState());

  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final box = Hive.box(AppConstants.scanHistoryBox);
      final items = <ScanHistoryItem>[];

      for (int i = 0; i < box.length; i++) {
        final item = box.getAt(i);
        if (item != null && item is Map) {
          try {
            final historyItem = ScanHistoryItem.fromMap(
              Map<String, dynamic>.from(item),
            );
            items.add(historyItem);
          } catch (e) {
            print('Error parsing history item at index $i: $e');
          }
        }
      }

      // Sort by timestamp (newest first)
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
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
