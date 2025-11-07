import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ExperienceCard extends StatelessWidget { //a customizable card widget for experience types
  final String title;
  final String iconType;
  final Color backgroundColor;
  final bool isSelected;
  final String imageUrl;
  final VoidCallback onTap;
  final double rotationDeg;

  const ExperienceCard({
    super.key,
    required this.title,
    required this.iconType,
    required this.backgroundColor,
    this.isSelected = false,
    this.imageUrl = '',
    required this.onTap,
    this.rotationDeg = 0,
  });

  @override
  Widget build(BuildContext context) {
    // Use gray color for unselected cards, original color for selected 
    final displayColor = isSelected 
        ? backgroundColor 
        : const Color(0xFF333333); 

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 96,
          height: 96,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: imageUrl.isEmpty ? displayColor : null,
          ),
          child: Transform.rotate(
            angle: rotationDeg * math.pi / 180, 
              alignment: Alignment.center,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Background image
                  if (imageUrl.isNotEmpty)
                    ColorFiltered(
                      colorFilter: ColorFilter.matrix(
                        isSelected
                            ? [
                                // No filter for selected (full color)
                                1, 0, 0, 0, 0,
                                0, 1, 0, 0, 0,
                                0, 0, 1, 0, 0,
                                0, 0, 0, 1, 0,
                              ]
                            : [
                                // Grayscale filter for unselected
                                0.2126, 0.7152, 0.0722, 0, 0,
                                0.2126, 0.7152, 0.0722, 0, 0,
                                0.2126, 0.7152, 0.0722, 0, 0,
                                0, 0, 0, 1, 0,
                              ],
                      ),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => Container(
                          color: displayColor,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: displayColor,
                          child: const Icon(
                            Icons.error_outline,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(color: displayColor),
                  
                  
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

