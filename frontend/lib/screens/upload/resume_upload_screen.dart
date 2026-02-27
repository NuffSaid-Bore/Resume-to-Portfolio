import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:SeeView/providers/resume_provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ResumeUploadScreen extends ConsumerWidget {
  const ResumeUploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Resume')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            final result = await FilePicker.platform.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pdf'],
            );

            if (result != null) {
              final filePath = result.files.single.path!;
              await ref.read(resumeServiceProvider).uploadResume(filePath);
              
            Fluttertoast.showToast(
            msg: "Resume uploaded Successfully!",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP_RIGHT,
            timeInSecForIosWeb: 5,
            backgroundColor: Colors.green,
            webBgColor: '#56ab2f',
            textColor: Colors.white,
            fontSize: 16.0,
            webShowClose: true
          );
              
            }
          },
          child: const Text('Upload PDF Resume'),
        ),
      ),
    );
  }
}
