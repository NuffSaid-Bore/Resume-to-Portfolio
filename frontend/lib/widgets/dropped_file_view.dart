import 'package:flutter/material.dart';
import 'package:SeeView/core/constants.dart';

class DroppedFileWidget extends StatelessWidget {
  final dynamic value;

  const DroppedFileWidget({super.key, required this.value});

  @override
  Widget build(BuildContext context) => buildView();

  String normalizeFileName(String name) {
    if (name.toLowerCase().endsWith('.pdf.pdf')) {
      return name.substring(0, name.length - 4);
    }
    if (name.toLowerCase().endsWith('.docx.docx')) {
      return name.substring(0, name.length - 5);
    }
    return name;
  }

  Widget buildView() {
    if (value == null) return buldEmptyView('No File');

    final fileName = normalizeFileName(value!.name);
    if (fileName.toLowerCase().endsWith('.pdf')) {
      return _buildFileInfo(fileName);
    } else if (fileName.toLowerCase().endsWith('.docx')) {
      return _buildFileInfo(fileName);
    } else {
      return _buildFileInfo(fileName);
    }
  }

  Widget buldEmptyView(String s) => SizedBox(
    width: double.infinity,
    height: 50,
    child: Center(
      child: Text(
        s,
        style: TextStyle(
          color: AppConstants.primaryColor,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
  );

  Widget _buildFileInfo(String name) {
    final lower = name.toLowerCase();
    Widget logo;

    if (lower.endsWith('.pdf')) {
      logo = Image.asset('assets/logos/pdf.png', width: 30, height: 30);
    } else if (lower.endsWith('.docx')) {
      logo = Image.asset('assets/logos/doc.png', width: 30, height: 30);
    } else {
      logo = const Icon(Icons.insert_drive_file, size: 30, color: Colors.grey);
    }

    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          logo,
          const SizedBox(width: 8),
          Text(
            name,
            style: const TextStyle(
              fontSize: 16,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
