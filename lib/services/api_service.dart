import 'dart:io';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../models/plant_disease_response.dart';

/// Service class to handle plant disease detection API requests
class ApiService {
  late final Dio _dio;

  // API endpoint URL
  static const String _baseUrl =
      'https://zandra-outermost-beadily.ngrok-free.dev';
  static const String _analyzeEndpoint = '/analyze';

  ApiService() {
    // Initialize Dio with configuration
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
        headers: {'Accept': 'application/json'},
      ),
    );

    // Add logging interceptor for debugging
    _dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90,
      ),
    );
  }

  /// Upload an image file to the plant disease detection API
  ///
  /// [imageFile] - The image file captured from camera
  /// [confidenceThreshold] - Optional confidence threshold (default: 0.7)
  ///
  /// Returns [PlantDiseaseResponse] on success
  /// Throws [DioException] on network or API errors
  Future<PlantDiseaseResponse> analyzePlantDisease({
    required File imageFile,
    double confidenceThreshold = 0.7,
  }) async {
    try {
      // Create multipart form data for file upload
      final formData = FormData.fromMap({
        // Add the image file with field name 'file'
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
        // Add optional confidence threshold
        'confidence_threshold': confidenceThreshold,
      });

      // Make POST request to analyze endpoint
      final response = await _dio.post(
        _analyzeEndpoint,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      // Check if response is successful
      if (response.statusCode == 200) {
        // Parse response data into PlantDiseaseResponse model
        return PlantDiseaseResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
      } else {
        // Handle non-200 status codes
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Server returned status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      // Log the error details
      print('❌ DioException occurred:');
      print('   Type: ${e.type}');
      print('   Message: ${e.message}');
      print('   URL: ${e.requestOptions.uri}');
      if (e.response != null) {
        print('   Status Code: ${e.response?.statusCode}');
        print('   Response Data: ${e.response?.data}');
      }

      // Handle Dio-specific errors
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        print('⏱️  Timeout error detected');
        throw DioException(
          requestOptions: e.requestOptions,
          error: 'Request timeout. Please check your internet connection.',
          type: e.type,
        );
      } else if (e.type == DioExceptionType.connectionError) {
        print('🌐 Connection error detected');
        throw DioException(
          requestOptions: e.requestOptions,
          error: 'Network error. Please check your internet connection.',
          type: e.type,
        );
      } else if (e.response?.statusCode == 400) {
        print('⚠️  Bad request (400) detected');
        throw DioException(
          requestOptions: e.requestOptions,
          error:
              'Invalid image or request. Please try again with a different image.',
          type: e.type,
        );
      } else if (e.response?.statusCode == 500) {
        print('🔥 Server error (500) detected');
        throw DioException(
          requestOptions: e.requestOptions,
          error: 'Server error. Please try again later.',
          type: e.type,
        );
      }
      // Re-throw the exception for other cases
      print('🔄 Re-throwing unhandled DioException');
      rethrow;
    } catch (e, stackTrace) {
      // Handle any other unexpected errors
      print('💥 Unexpected error occurred:');
      print('   Error: $e');
      print('   StackTrace: $stackTrace');
      throw Exception('Unexpected error occurred: $e');
    }
  }
}
