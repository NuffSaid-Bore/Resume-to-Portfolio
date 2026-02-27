import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:SeeView/core/constants.dart';

class StorageInfoCard extends StatelessWidget {
  const StorageInfoCard({
    super.key,
    required this.title,
    required this.svgSrc,
    required this.amountOfFiles,
    required this.numOfFiles,
  });

  final String title, svgSrc, amountOfFiles;
  final int numOfFiles;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: defaultPadding),
      padding: EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        border: Border.all(width: 2, color: primaryColor.withValues(alpha: 0.15)),
        borderRadius: const BorderRadius.all(Radius.circular(defaultPadding)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // Adjusts the row to take only the necessary horizontal space
        crossAxisAlignment: CrossAxisAlignment.center, // Ensuring the content aligns vertically
        children: [
          // Icon with flexible size
          SizedBox(
            height: 24, // Adjusted height for better alignment
            width: 24, // Adjusted width for better alignment
            child: SvgPicture.asset(svgSrc),
          ),
          SizedBox(width: defaultPadding), // Space between the icon and text
          
          Flexible(
            fit: FlexFit.loose, // Allows the column to take available space without overflowing
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium, // Adjusted to bodyMedium for better visibility
                ),
                SizedBox(height: 4), // Added space between the title and "numOfFiles"
                Text(
                  "$numOfFiles Files",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          
          // Amount of files on the right
          Text(
            amountOfFiles,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600), // Emphasize the number
          ),
        ],
      ),
    );
  }
}