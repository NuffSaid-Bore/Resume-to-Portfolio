import 'package:flutter/material.dart';
import 'package:SeeView/core/constants.dart';
import 'package:SeeView/screens/admin/dashboard/components/chart.dart';
import 'package:SeeView/screens/admin/dashboard/components/storage_info.dart';

class StorageDetails extends StatelessWidget {  // Fixed typo here
  const StorageDetails({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).canvasColor,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            "Storage Details",
            style: TextStyle(
              fontSize: 20,  // Slightly larger for emphasis
              fontWeight: FontWeight.w600,  // Increased font weight for visibility
            ),
          ),
          SizedBox(height: defaultPadding),
          
          // Chart widget
          Chart(),

          // Space between chart and storage info cards
          SizedBox(height: defaultPadding),

          // Storage Info Cards
          StorageInfoCard(
            svgSrc: "assets/icons/Documents.svg",
            title: "Documents Files",
            amountOfFiles: "1.3GB",
            numOfFiles: 1328,
          ),
          SizedBox(height: defaultPadding),  // Added spacing between cards

          StorageInfoCard(
            svgSrc: "assets/icons/media.svg",
            title: "Media Files",
            amountOfFiles: "15.3GB",
            numOfFiles: 1328,
          ),
          SizedBox(height: defaultPadding),  // Added spacing between cards

          StorageInfoCard(
            svgSrc: "assets/icons/folder.svg",
            title: "Other Files",
            amountOfFiles: "1.3GB",
            numOfFiles: 1328,
          ),
          SizedBox(height: defaultPadding),  // Added spacing between cards

          StorageInfoCard(
            svgSrc: "assets/icons/unknown.svg",
            title: "Unknown",
            amountOfFiles: "1.3GB",
            numOfFiles: 140,
          ),
        ],
      ),
    );
  }
}