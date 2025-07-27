import 'package:flutter/material.dart';
import '../models/food_analysis.dart';
import '../utils/constants.dart';

class FoodCard extends StatelessWidget {
  final DetectedFood food;

  const FoodCard({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Food name and confidence
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        food.category,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getConfidenceColor(
                      food.confidence,
                    ).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getConfidenceColor(food.confidence),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${(food.confidence * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getConfidenceColor(food.confidence),
                    ),
                  ),
                ),
              ],
            ),

            if (food.description != null) ...[
              const SizedBox(height: 12),
              Text(
                food.description!,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
            ],

            // Nutrition information
            if (food.nutrition != null) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),

              const Text(
                'Nutrition Information',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildNutritionItem(
                      'Calories',
                      '${food.nutrition!.calories.toInt()}',
                      'kcal',
                      Icons.local_fire_department,
                      Colors.orange,
                    ),
                  ),
                  Expanded(
                    child: _buildNutritionItem(
                      'Protein',
                      '${food.nutrition!.protein.toStringAsFixed(1)}',
                      'g',
                      Icons.fitness_center,
                      Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: _buildNutritionItem(
                      'Carbs',
                      '${food.nutrition!.carbs.toStringAsFixed(1)}',
                      'g',
                      Icons.grain,
                      Colors.amber,
                    ),
                  ),
                  Expanded(
                    child: _buildNutritionItem(
                      'Fat',
                      '${food.nutrition!.fat.toStringAsFixed(1)}',
                      'g',
                      Icons.opacity,
                      Colors.blue,
                    ),
                  ),
                ],
              ),

              if (food.nutrition!.servingSize.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.straighten, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Text(
                        'Serving Size: ${food.nutrition!.servingSize}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionItem(
    String label,
    String value,
    String unit,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$value$unit',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) {
      return Colors.green;
    } else if (confidence >= 0.6) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }
}
