import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/food_analysis.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

// Analysis state provider
final analysisProvider = StateNotifierProvider<AnalysisNotifier, AnalysisState>(
  (ref) {
    return AnalysisNotifier(ref.watch(apiServiceProvider));
  },
);

// API Service provider
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

class AnalysisState {
  final bool isLoading;
  final FoodAnalysis? analysis;
  final String? error;

  const AnalysisState({this.isLoading = false, this.analysis, this.error});

  AnalysisState copyWith({
    bool? isLoading,
    FoodAnalysis? analysis,
    String? error,
  }) {
    return AnalysisState(
      isLoading: isLoading ?? this.isLoading,
      analysis: analysis ?? this.analysis,
      error: error,
    );
  }
}

class AnalysisNotifier extends StateNotifier<AnalysisState> {
  final ApiService _apiService;

  AnalysisNotifier(this._apiService) : super(const AnalysisState());

  Future<void> analyzeImage(String imagePath) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      print('Starting image analysis for: $imagePath');
      final analysis = await _apiService.analyzeFood(imagePath);
      print('Analysis completed successfully');
      state = state.copyWith(isLoading: false, analysis: analysis);
    } catch (e) {
      print('Analysis failed with error: $e');
      String errorMessage = e.toString();

      // Clean up error messages for better user experience
      if (errorMessage.contains('Network error:')) {
        errorMessage = errorMessage.replaceFirst('Network error: ', '');
      }
      if (errorMessage.contains('Exception:')) {
        errorMessage = errorMessage.replaceFirst('Exception: ', '');
      }

      state = state.copyWith(isLoading: false, error: errorMessage);
    }
  }

  Future<void> saveToHistory(String imagePath, FoodAnalysis analysis) async {
    try {
      final box = Hive.box(AppConstants.scanHistoryBox);
      final historyItem = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'imagePath': imagePath,
        'analysis': analysis.toJson(),
        'timestamp': DateTime.now().toIso8601String(),
      };

      await box.add(historyItem);
    } catch (e) {
      // Handle error silently or show notification
      print('Error saving to history: $e');
    }
  }

  void clearAnalysis() {
    state = const AnalysisState();
  }
}
