import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../models/plant_disease_response.dart';

/// Main home screen for plant disease detection
/// Single page application with camera integration and API upload
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // API service instance
  final ApiService _apiService = ApiService();

  // Image picker instance for camera integration
  final ImagePicker _imagePicker = ImagePicker();

  // State variables
  bool _isLoading = false;
  PlantDiseaseResponse? _response;
  String? _errorMessage;

  /// Handle image capture and upload flow
  Future<void> _uploadImage() async {
    try {
      // Reset previous state
      setState(() {
        _errorMessage = null;
        _response = null;
      });

      // Open camera to capture image
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85, // Compress image to reduce size
      );

      // If user cancels, do nothing
      if (image == null) {
        return;
      }

      // Show loading state
      setState(() {
        _isLoading = true;
      });

      // Convert XFile to File
      final File imageFile = File(image.path);

      // Upload image to API and get response
      final response = await _apiService.analyzePlantDisease(
        imageFile: imageFile,
      );

      // Update UI with response
      setState(() {
        _response = response;
        _isLoading = false;
      });
    } catch (e) {
      // Handle errors and display user-friendly messages
      setState(() {
        _isLoading = false;
        _errorMessage = _getErrorMessage(e);
      });
    }
  }

  /// Extract user-friendly error message from exception
  String _getErrorMessage(dynamic error) {
    if (error.toString().contains('timeout')) {
      return 'Request timeout. Please check your internet connection and try again.';
    } else if (error.toString().contains('Network error')) {
      return 'Network error. Please check your internet connection.';
    } else if (error.toString().contains('Invalid image')) {
      return 'Invalid image. Please try again with a different image.';
    } else if (error.toString().contains('Server error')) {
      return 'Server error. Please try again later.';
    } else {
      return 'An error occurred. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Disease Detection'),
        centerTitle: true,
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Upload Image Button
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _uploadImage,
                  icon: const Icon(Icons.camera_alt, size: 28),
                  label: const Text(
                    'Upload Image',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    disabledBackgroundColor: Colors.grey[400],
                  ),
                ),

                const SizedBox(height: 24),

                // Loading Indicator
                if (_isLoading)
                  const Column(
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Analyzing image...',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),

                // Error Message Display
                if (_errorMessage != null && !_isLoading)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red[300]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red[700]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: Colors.red[900],
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Response Display
                if (_response != null && !_isLoading)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green[700],
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Analysis Result',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),

                        // Disease Class
                        _buildResultRow(
                          'Disease',
                          _response!.diseaseClass,
                          Icons.local_florist,
                        ),
                        const SizedBox(height: 12),

                        // Confidence Score
                        _buildResultRow(
                          'Confidence',
                          _response!.confidencePercentage,
                          Icons.analytics,
                        ),
                        const SizedBox(height: 12),

                        // Healthy Status
                        _buildResultRow(
                          'Healthy',
                          _response!.healthyStatus,
                          Icons.health_and_safety,
                        ),
                        const SizedBox(height: 16),

                        // Advice Section
                        const Text(
                          'Advice:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _response!.advice,
                            style: const TextStyle(fontSize: 14, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Helper widget to build result rows
  Widget _buildResultRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.green[700]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
      ],
    );
  }
}
