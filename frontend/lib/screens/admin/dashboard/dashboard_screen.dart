import 'package:SeeView/screens/admin/dashboard/components/my_files.dart';
import 'package:SeeView/screens/admin/dashboard/components/recent_files.dart';
import 'package:SeeView/screens/admin/dashboard/components/storage_details.dart';
import 'package:flutter/material.dart';
import 'package:SeeView/core/constants.dart';
import 'package:SeeView/screens/admin/dashboard/components/header.dart';
import 'package:SeeView/utils/responsive.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(defaultPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Header(title: Text(
              "Dashboard",
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),),
              SizedBox(height: defaultPadding),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MyFiles(),
                        SizedBox(height: defaultPadding),
                        RecentFiles(),
                        if (Responsive.isMobile(context)) ...[
                          SizedBox(height: defaultPadding),
                          StorageDetails(),
                        ],
                      ],
                    ),
                  ),
                  // Right Column on Desktop Only
                  if (!Responsive.isMobile(context))
                    SizedBox(width: defaultPadding),
                  if (!Responsive.isMobile(context))
                    Expanded(
                      flex: 2,
                      child:
                          StorageDetails(), // Placeholder for right column content
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
