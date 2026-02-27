import 'package:SeeView/controller/auth_controller.dart';
import 'package:SeeView/core/constants.dart';
import 'package:SeeView/providers/upload_provider.dart';
import 'package:SeeView/screens/admin/dashboard/components/header.dart';
import 'package:SeeView/services/api_client.dart';
import 'package:flutter/material.dart';
import 'package:SeeView/models/dropped_file.dart';
import 'package:SeeView/widgets/drop_zone_widget.dart';
import 'package:SeeView/widgets/dropped_file_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';

class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen> {
  DroppedFile? value;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pending = ref.read(pendingUploadProvider);
      if (pending != null) {
        setState(() => value = pending);
        ref.read(pendingUploadProvider.notifier).state = null;

        uploadFile(pending);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    final authState = ref.watch(authControllerProvider);
    final isLoggedIn = authState.value ?? false;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoggedIn)
               Padding(
                padding: EdgeInsets.only(
                  left: defaultPadding,
                  right: defaultPadding,
                  bottom: 0,
                  top: 0,
                ),
                child: Header(title: Image.asset("assets/images/logo.png")),
              ),
            SizedBox(height: screenHeight * 0.05),
            SizedBox(
              height: screenHeight * 0.70,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 100),
                child: DropZoneWidget(
                  onDroppedFile: (file) {
                    final loggedIn =
                        ref.read(authControllerProvider).value ?? false;
                    if (!loggedIn) {
                      ref.read(pendingUploadProvider.notifier).state = file;
                      context.go('/app/auth/login');
                      return;
                    }

                    setState(() => value = file);
                  },
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.05),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 100),
                child: DroppedFileWidget(value: value),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> uploadFile(DroppedFile file) async {
    try {
      // 1. Access the Dio instance via Riverpod
      final dio = ref.read(dioProvider);

      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(file.bytes, filename: file.name),
      });

      // 2. Use the local dio instance
      final response = await dio.post('/upload', data: formData);

      debugPrint('File uploaded successfully: ${response.data}');
    } catch (e) {
      debugPrint('Upload failed: $e');
      // Optionally save back to pendingUploadProvider
      ref.read(pendingUploadProvider.notifier).state = file;
    }
  }
}
