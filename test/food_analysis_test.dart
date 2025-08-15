import 'package:flutter_test/flutter_test.dart';
import 'package:food_scanner_flutter_app/models/food_analysis.dart';

void main() {
  group('FoodAnalysis JSON Parsing Tests', () {
    test('should parse valid API response correctly', () {
      // This mimics the actual API response structure from your FastAPI backend
      final jsonResponse = {
        "success": true,
        "file_id": "test-123",
        "detected_foods": ["apple", "banana"],
        "bounding_boxes": [
          {
            "label": "apple",
            "class_id": 0,
            "cx": 100.0,
            "cy": 150.0,
            "w": 50.0,
            "h": 60.0,
            "color": [255, 0, 0],
            "confidence": 0.95,
          },
        ],
        "nutrition_data": [
          {
            "food_item": "apple",
            "calories": 52.0,
            "proteins": 0.3,
            "fat": 0.2,
            "carbs": 14.0,
            "serving_size": "1 medium apple",
          },
        ],
        "total_nutrition": {
          "calories": 52.0,
          "proteins": 0.3,
          "fat": 0.2,
          "carbs": 14.0,
        },
        "suggestions": ["Great choice! Apples are rich in fiber."],
        "color_map": {"apple": "#FF0000"},
        "processing_time_ms": 1500,
        "timestamp": "2025-07-27T17:15:13.642Z",
      };

      // Test that it parses without throwing an exception
      expect(() => FoodAnalysis.fromJson(jsonResponse), returnsNormally);

      final analysis = FoodAnalysis.fromJson(jsonResponse);

      // Verify the parsed data
      expect(analysis.success, true);
      expect(analysis.fileId, "test-123");
      expect(analysis.detectedFoods, ["apple", "banana"]);
      expect(analysis.boundingBoxes.length, 1);
      expect(analysis.boundingBoxes[0].label, "apple");
      expect(analysis.boundingBoxes[0].confidence, 0.95);
      expect(analysis.nutritionData.length, 1);
      expect(analysis.nutritionData[0].foodItem, "apple");
      expect(analysis.nutritionData[0].calories, 52.0);
      expect(analysis.totalNutrition.calories, 52.0);
      expect(analysis.suggestions, ["Great choice! Apples are rich in fiber."]);
      expect(analysis.colorMap["apple"], "#FF0000");
      expect(analysis.processingTimeMs, 1500);
    });

    test('should handle empty response gracefully', () {
      final emptyResponse = {
        "success": true,
        "file_id": "",
        "detected_foods": [],
        "bounding_boxes": [],
        "nutrition_data": [],
        "total_nutrition": {
          "calories": 0.0,
          "proteins": 0.0,
          "fat": 0.0,
          "carbs": 0.0,
        },
        "suggestions": [],
        "color_map": {},
        "processing_time_ms": 0,
        "timestamp": "2025-07-27T17:15:13.642Z",
      };

      expect(() => FoodAnalysis.fromJson(emptyResponse), returnsNormally);

      final analysis = FoodAnalysis.fromJson(emptyResponse);
      expect(analysis.detectedFoods.isEmpty, true);
      expect(analysis.boundingBoxes.isEmpty, true);
      expect(analysis.nutritionData.isEmpty, true);
    });

    test('should handle partial response with missing fields', () {
      final partialResponse = {
        "success": true,
        "file_id": "partial-test",
        "detected_foods": ["orange"],
        // Missing optional fields should use defaults
      };

      expect(() => FoodAnalysis.fromJson(partialResponse), returnsNormally);

      final analysis = FoodAnalysis.fromJson(partialResponse);
      expect(analysis.success, true);
      expect(analysis.fileId, "partial-test");
      expect(analysis.detectedFoods, ["orange"]);
      expect(analysis.boundingBoxes.isEmpty, true);
      expect(analysis.nutritionData.isEmpty, true);
      expect(analysis.suggestions.isEmpty, true);
      expect(analysis.colorMap.isEmpty, true);
      expect(analysis.processingTimeMs, 0);
    });
  });
}
