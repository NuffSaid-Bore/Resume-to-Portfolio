import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:SeeView/core/constants.dart';
import 'package:SeeView/models/recent_file.dart';
import 'package:data_table_2/data_table_2.dart';

class RecentFiles extends StatelessWidget {
  const RecentFiles({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).canvasColor,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Recent Files",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: defaultPadding),
          // ✅ Wrap in Expanded or Flexible to give DataTable2 proper height
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.5, 
              child: DataTable2(
                columnSpacing: defaultPadding,
                horizontalMargin: 12,
                minWidth: 600, // fixed min width for consistency
                columns: [
                  DataColumn(
                    label: Text(
                      "File Name",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      "Date",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      "Size",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ],
                rows: List.generate(
                  demoRecentFiles.length,
                  (index) => recentFileDataRow(demoRecentFiles[index], context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

DataRow recentFileDataRow(RecentFile fileInfo, BuildContext context) {
  return DataRow(
    cells: [
      DataCell(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              fileInfo.icon!,
              height: 30,
              width: 30,
              fit: BoxFit.contain,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
              child: Text(
                fileInfo.title!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
      DataCell(Text(fileInfo.date ?? "")),
      DataCell(Text(fileInfo.size ?? "")),
    ],
  );
}
