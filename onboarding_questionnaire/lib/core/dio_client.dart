import 'package:dio/dio.dart';
import 'package:onboarding_questionnaire/constants/constants/constants.dart';

class DioClient {           //dio client for managing network requests 
  DioClient._();
  static final DioClient instance = DioClient._();

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: Constants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );
}