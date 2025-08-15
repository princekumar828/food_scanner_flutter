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
  final String? imagePath;

  const AnalysisState({
    this.isLoading = false,
    this.analysis,
    this.error,
    this.imagePath,
  });

  AnalysisState copyWith({
    bool? isLoading,
    FoodAnalysis? analysis,
    String? error,
    String? imagePath,
  }) {
    return AnalysisState(
      isLoading: isLoading ?? this.isLoading,
      analysis: analysis ?? this.analysis,
      error: error,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

class AnalysisNotifier extends StateNotifier<AnalysisState> {
  final ApiService _apiService;

  AnalysisNotifier(this._apiService) : super(const AnalysisState());

  Future<void> analyzeImage(String imagePath) async {
    state = state.copyWith(isLoading: true, error: null, imagePath: imagePath);

    try {
      // Starting image analysis
      final analysis = await _apiService.analyzeFood(imagePath);
      // Analysis completed successfully
      state = state.copyWith(isLoading: false, analysis: analysis);
    } catch (e) {
      // Analysis failed - log error if needed for debugging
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

  void setPreCalculatedAnalysis(String imagePath, FoodAnalysis analysis) {
    state = state.copyWith(
      isLoading: false,
      error: null,
      imagePath: imagePath,
      analysis: analysis,
    );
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
      // Handle error silently - could log to crash analytics in production
      // Error saving to history
    }
  }

  void clearAnalysis() {
    state = const AnalysisState();
  }
}
