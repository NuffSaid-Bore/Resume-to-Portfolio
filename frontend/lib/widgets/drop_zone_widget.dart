import 'package:SeeView/controller/auth_controller.dart';
import 'package:SeeView/providers/upload_provider.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:SeeView/core/constants.dart';
import 'package:SeeView/models/dropped_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';

class DropZoneWidget extends ConsumerStatefulWidget {
  const DropZoneWidget({super.key, required this.onDroppedFile});

  final ValueChanged<DroppedFile> onDroppedFile;

  @override
  ConsumerState<DropZoneWidget> createState() => _DropZoneWidgetState();
}

class _DropZoneWidgetState extends ConsumerState<DropZoneWidget> {
  late DropzoneViewController controller;
  bool isHighlighted = false;

  @override
  Widget build(BuildContext context) {
    return buildDecoration(
      child: Stack(
        children: [
          DropzoneView(
            onHover: () => setState(() => isHighlighted = true),
            onLeave: () => setState(() => isHighlighted = false),
            onDropFile: acceptedFile,
            onCreated: (controller) => this.controller = controller,
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_upload,
                  size: 100,
                  color: AppConstants.secondaryColor,
                ),
                const SizedBox(height: 10),
                Text(
                  'Drag and Drop your file here',
                  style: TextStyle(
                    color: AppConstants.secondaryColor,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: pickFile,
                  child: const Text('Browse Files'),
                ),
                const SizedBox(height: 30),
                Text(
                  'Supported formats: PDF, DOCX',
                  style: TextStyle(
                    color: AppConstants.secondaryColor,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Max file size: 5MB',
                  style: TextStyle(
                    color: AppConstants.secondaryColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Called on file drag or drop
  Future<void> acceptedFile(dynamic event) async {
    final loggedIn = ref.read(authControllerProvider).value ?? false;
    final file = await _buildDroppedFile(event);

    if (!loggedIn) {
      // Save to pending upload for resume after login
      ref.read(pendingUploadProvider.notifier).state = file;
      if (mounted) context.go('/app/auth/login');
      return;
    }

    widget.onDroppedFile(file);
  }

  /// Called when browse button is tapped
  Future<void> pickFile() async {
    final events = await controller.pickFiles();
    if (events.isEmpty) return;

    final event = events.first;
    await acceptedFile(event);
  }

  Future<DroppedFile> _buildDroppedFile(dynamic event) async {
    final name = event.name;
    final bytes = (await controller.getFileData(event)).toList();
    final mime = await controller.getFileMIME(event);
    final url = await controller.createFileUrl(event);

    if (!(mime == 'application/pdf' ||
        mime ==
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document')) {
      Fluttertoast.showToast(
        msg: 'Unsupported file type. Please upload a PDF or DOCX file.',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP_RIGHT,
        timeInSecForIosWeb: 5,
        backgroundColor: Colors.red,
        webBgColor: '#cb2d3e',
        textColor: Colors.white,
        fontSize: 16.0,
        webShowClose: true,
      );
      throw Exception('Unsupported file type');
    }
    if (bytes.length > 5 * 1024 * 1024) {
      Fluttertoast.showToast(
        msg: 'File too large (max 5MB)',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP_RIGHT,
        timeInSecForIosWeb: 5,
        backgroundColor: Colors.red,
        webBgColor: '#cb2d3e',
        textColor: Colors.white,
        fontSize: 16.0,
        webShowClose: true,
      );
      throw Exception('File too large');
    }

    return DroppedFile(name: name, bytes: bytes, mime: mime, url: url);
  }

  Widget buildDecoration({required Widget child}) {
    final backgroundColor = isHighlighted
        ? AppConstants.backgroundColor
        : AppConstants.primaryColor;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        color: backgroundColor,
        padding: const EdgeInsets.all(8.0),
        child: DottedBorder(
          options: RoundedRectDottedBorderOptions(
            padding: EdgeInsets.zero,
            strokeWidth: 3,
            dashPattern: [8, 4],
            radius: const Radius.circular(10),
            color: AppConstants.secondaryColor,
          ),
          child: child,
        ),
      ),
    );
  }
}
