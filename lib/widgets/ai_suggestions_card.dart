import 'package:flutter/material.dart';

class AISuggestionsCard extends StatelessWidget {
  final List<String> suggestions;

  const AISuggestionsCard({super.key, required this.suggestions});

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.05),
              Theme.of(context).primaryColor.withOpacity(0.02),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.lightbulb_outline,
                      color: Theme.of(context).primaryColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'AI Recommendations',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'AI',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Suggestions List
              ...suggestions.asMap().entries.map((entry) {
                final index = entry.key;
                final suggestion = entry.value;

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < suggestions.length - 1 ? 12 : 0,
                  ),
                  child: _buildSuggestionItem(suggestion, index),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionItem(String suggestion, int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Number indicator
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _getSuggestionColor(index).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _getSuggestionColor(index), width: 1.5),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _getSuggestionColor(index),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Suggestion text
          Expanded(
            child: Text(
              suggestion,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: Colors.black87,
              ),
            ),
          ),

          // Icon
          Icon(
            _getSuggestionIcon(suggestion),
            size: 16,
            color: _getSuggestionColor(index),
          ),
        ],
      ),
    );
  }

  Color _getSuggestionColor(int index) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.indigo,
    ];
    return colors[index % colors.length];
  }

  IconData _getSuggestionIcon(String suggestion) {
    final lowerSuggestion = suggestion.toLowerCase();

    if (lowerSuggestion.contains('water') ||
        lowerSuggestion.contains('drink')) {
      return Icons.water_drop;
    } else if (lowerSuggestion.contains('exercise') ||
        lowerSuggestion.contains('activity')) {
      return Icons.fitness_center;
    } else if (lowerSuggestion.contains('vitamin') ||
        lowerSuggestion.contains('supplement')) {
      return Icons.medication;
    } else if (lowerSuggestion.contains('balance') ||
        lowerSuggestion.contains('portion')) {
      return Icons.balance;
    } else if (lowerSuggestion.contains('fruit') ||
        lowerSuggestion.contains('vegetable')) {
      return Icons.eco;
    } else if (lowerSuggestion.contains('protein')) {
      return Icons.fitness_center;
    } else if (lowerSuggestion.contains('fiber')) {
      return Icons.grass;
    } else if (lowerSuggestion.contains('healthy') ||
        lowerSuggestion.contains('health')) {
      return Icons.favorite;
    } else {
      return Icons.tips_and_updates;
    }
  }
}
