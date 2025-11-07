import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onboarding_questionnaire/onboarding_app.dart';

void main() {
  runApp(
    const ProviderScope(
      child: OnBoardingApp(), //starting point of the app
    ),
  );
}


