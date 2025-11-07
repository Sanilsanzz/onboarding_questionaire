import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:onboarding_questionnaire/constants/colors/colors.dart';

class HalfHighlight extends StatelessWidget {
  final bool isLeft;
  final double radius;
  const HalfHighlight({required this.isLeft, this.radius = 8, super.key});

  @override
  Widget build(BuildContext context) {
    final br = isLeft
        ? BorderRadius.only(
            topLeft: Radius.circular(radius),
            bottomLeft: Radius.circular(radius),
          )
        : BorderRadius.only(
            topRight: Radius.circular(radius),
            bottomRight: Radius.circular(radius),
          );

    return ClipRRect(
      borderRadius: br,
      child: Stack(
        fit: StackFit.expand,
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
            child: const SizedBox(),
          ),
          // base translucent
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colours.darkGrey.withOpacity(0.35),
                  Colours.darkGrey.withOpacity(0.35),
                ],
              ),
            ),
          ),
          // bright glass highlight
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-5,4),
                radius: 4,
                colors: [
                  Colours.lightGrey.withOpacity(0.85),
                  Colours.darkGrey.withOpacity(0.30),
                  Colours.lightGrey.withOpacity(0.85),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
