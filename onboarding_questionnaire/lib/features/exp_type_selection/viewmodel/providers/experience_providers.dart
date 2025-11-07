import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onboarding_questionnaire/core/dio_client.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/models/experience_model.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/repository/experience_service.dart';
import 'package:dio/dio.dart';

/// Provider for Dio client
final dioClientProvider = Provider<Dio>((ref) {
  return DioClient.instance.dio;
});

/// Provider for ExperienceService
final experienceServiceProvider = Provider<ExperienceService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return ExperienceService(dio);
});

/// Provider for fetching experiences from API
final experiencesProvider = FutureProvider<List<Experience>>((ref) async {
  final service = ref.watch(experienceServiceProvider);
  return service.getExperiences();
});

