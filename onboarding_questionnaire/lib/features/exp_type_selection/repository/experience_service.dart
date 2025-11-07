import 'package:dio/dio.dart';
import 'package:onboarding_questionnaire/features/exp_type_selection/models/experience_model.dart';

class ExperienceService {   //service class to fetch experiences from API
  final Dio dio;

  ExperienceService(this.dio);

  Future<List<Experience>> getExperiences() async {
    final Response res = await dio.get(
      '/v1/experiences',
      queryParameters: {'active': true},
    );
    final data = res.data?['data']?['experiences'] as List? ?? [];
    return data.map((e) => Experience.fromJson(Map<String, dynamic>.from(e))).toList();
  }
}