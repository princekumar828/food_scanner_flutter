import 'package:flutter/material.dart';

class CameraOverlay extends StatelessWidget {
  final double scanAreaSize;

  const CameraOverlay({super.key, required this.scanAreaSize});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Dark overlay with subtle gradient
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.2,
              colors: [
                Colors.black.withOpacity(0.3),
                Colors.black.withOpacity(0.7),
              ],
            ),
          ),
        ),

        // Clear scanning area with modern styling
        Center(
          child: Container(
            width: scanAreaSize,
            height: scanAreaSize,
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border.all(
                color: Colors.white.withOpacity(0.8),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF2E7D8A).withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ),

        // Modern corner indicators with nutrition theme
        Center(
          child: SizedBox(
            width: scanAreaSize,
            height: scanAreaSize,
            child: Stack(
              children: [
                // Top-left corner
                Positioned(
                  top: -2,
                  left: -2,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Color(0xFF2E7D8A), width: 5),
                        left: BorderSide(color: Color(0xFF2E7D8A), width: 5),
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                      ),
                    ),
                  ),
                ),

                // Top-right corner
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Color(0xFF2E7D8A), width: 5),
                        right: BorderSide(color: Color(0xFF2E7D8A), width: 5),
                      ),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(24),
                      ),
                    ),
                  ),
                ),

                // Bottom-left corner
                Positioned(
                  bottom: -2,
                  left: -2,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFF2E7D8A), width: 5),
                        left: BorderSide(color: Color(0xFF2E7D8A), width: 5),
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(24),
                      ),
                    ),
                  ),
                ),

                // Bottom-right corner
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFF2E7D8A), width: 5),
                        right: BorderSide(color: Color(0xFF2E7D8A), width: 5),
                      ),
                      borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Center scanning indicator
        Center(
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Color(0xFF2E7D8A).withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Color(0xFF2E7D8A).withOpacity(0.6),
                width: 2,
              ),
            ),
            child: Icon(Icons.auto_graph, color: Color(0xFF2E7D8A), size: 28),
          ),
        ),
      ],
    );
  }
}
