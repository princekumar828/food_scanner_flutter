import 'package:flutter_riverpod/flutter_riverpod.dart';

// Camera state provider
final cameraStateProvider =
    StateNotifierProvider<CameraStateNotifier, CameraState>((ref) {
      return CameraStateNotifier();
    });

class CameraState {
  final bool isInitialized;
  final bool isCapturing;
  final String? error;

  const CameraState({
    this.isInitialized = false,
    this.isCapturing = false,
    this.error,
  });

  CameraState copyWith({
    bool? isInitialized,
    bool? isCapturing,
    String? error,
  }) {
    return CameraState(
      isInitialized: isInitialized ?? this.isInitialized,
      isCapturing: isCapturing ?? this.isCapturing,
      error: error ?? this.error,
    );
  }
}

class CameraStateNotifier extends StateNotifier<CameraState> {
  CameraStateNotifier() : super(const CameraState());

  void setInitialized(bool initialized) {
    state = state.copyWith(isInitialized: initialized);
  }

  void setCapturing(bool capturing) {
    state = state.copyWith(isCapturing: capturing);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  void reset() {
    state = const CameraState();
  }
}
