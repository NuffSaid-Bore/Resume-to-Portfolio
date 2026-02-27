import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/resume_service.dart';
import '../services/api_client.dart'; // Import where your dioProvider lives

// 1. Pass the dio instance into the service
final resumeServiceProvider = Provider<ResumeService>((ref) {
  final dio = ref.watch(dioProvider);
  return ResumeService(dio);
});

// 2. Family provider remains mostly the same, but use ref.watch for the service
final resumeUploadProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, filePath) async {
      // It's better to watch the service here
      final service = ref.watch(resumeServiceProvider);
      return await service.uploadResume(filePath);
    });
