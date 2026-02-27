import 'package:flutter/material.dart';
import 'package:SeeView/core/constants.dart';
import 'package:fl_chart/fl_chart.dart';

class Chart extends StatelessWidget {
  const Chart({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Get the size of the screen for responsive design
    final Size size = MediaQuery.of(context).size;

    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          // PieChart
          PieChart(
            PieChartData(
              sectionsSpace: 0,
              centerSpaceRadius: size.width < 600 ? 50 : 70, // Adjust center space based on screen size
              startDegreeOffset: -90,
              sections: paiChartSelectionDatas,
            ),
          ),
          // Centered Text with dynamic size
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: defaultPadding),
                Text(
                  "29.1",
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: size.width < 600 ? 24 : 30, // Dynamically adjust font size based on screen width
                  ),
                ),
                Text(
                  "of 128GB",
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w400,
                    fontSize: size.width < 600 ? 14 : 16, // Smaller font for mobile screens
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Pie chart section data
List<PieChartSectionData> paiChartSelectionDatas = [
  PieChartSectionData(
    color: primaryColor,
    value: 25,
    showTitle: false,
    radius: 25,
  ),
  PieChartSectionData(
    color: Color(0xFF26E5FF),
    value: 20,
    showTitle: false,
    radius: 22,
  ),
  PieChartSectionData(
    color: Color(0xFFFFCF26),
    value: 10,
    showTitle: false,
    radius: 19,
  ),
  PieChartSectionData(
    color: Color(0xFFEE2727),
    value: 15,
    showTitle: false,
    radius: 16,
  ),
  PieChartSectionData(
    color: primaryColor.withValues(alpha: 0.1),
    value: 25,
    showTitle: false,
    radius: 13,
  ),
];