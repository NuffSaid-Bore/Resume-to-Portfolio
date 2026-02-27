import 'package:dio/dio.dart';

class ResumeService {
  final Dio _dio;

  // Inject Dio through the constructor
  ResumeService(this._dio);

  Future<Map<String, dynamic>> uploadResume(String filePath) async {
    final formData = FormData.fromMap({
      'resume': await MultipartFile.fromFile(filePath),
    });

    final response = await _dio.post('/resume/upload', data: formData);

    return response.data;
  }
}
