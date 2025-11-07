import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:onboarding_questionnaire/constants/colors/colors.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/view/screens/experience_type_screen.dart';

class OnBoardingApp extends StatelessWidget {
  const OnBoardingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(                  //MsterialApp is the root widget of the application
      title: 'OnBoarding Application',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        colorScheme: const ColorScheme.dark(
          primary: Colours.secondaryAccent,
          surface: Colours.base1,
        ),
      ),
      home: const ExperienceTypeScreen(),
    );
  }
}
