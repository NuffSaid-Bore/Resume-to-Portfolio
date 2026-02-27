import 'package:SeeView/controller/auth_controller.dart';
import 'package:SeeView/providers/menu_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:SeeView/core/constants.dart';
import 'package:SeeView/utils/responsive.dart';

class Header extends ConsumerWidget {
  final Widget title;
  const Header({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuController = ref.watch(menuAppControllerProvider);
    final authState = ref.watch(authControllerProvider);
    // 1. Get the current user role to decide if menu is allowed
    final userRole = ref.watch(userRoleProvider);
    final isLoading = authState.isLoading;
    final bool isAdmin = userRole == 'ADMIN';

    return Container(
      // 2. Set the background color for the entire header
      padding: const EdgeInsets.all(defaultPadding / 2),
      decoration: BoxDecoration(
        color: Theme.of(context).canvasColor,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Row(
        children: [
          // 3. Dynamic Menu Icon: Show only if user is ADMIN and NOT on Desktop
          if (isAdmin && !Responsive.isDesktop(context))
            IconButton(
              icon: Icon(
                menuController.isDrawerOpen ? Icons.menu_open : Icons.menu,
                color: AppConstants.primaryColor,
              ),
              onPressed: () =>
                  ref.read(menuAppControllerProvider).controlMenu(),
            ),

          // Add a bit of spacing if there's no menu icon but we are on mobile
          if (!isAdmin && Responsive.isMobile(context))
            const SizedBox(width: defaultPadding),

          if (!Responsive.isMobile(context))
            title,
            if (!Responsive.isMobile(context))
              Spacer(flex: Responsive.isDesktop(context) ? 2 : 1),

          const Flexible(fit: FlexFit.loose, child: SearchField()),
          const ProfileCard(),

          const SizedBox(width: defaultPadding),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.withOpacity(0.1),
              foregroundColor: Colors.redAccent,
              elevation: 0,
              side: const BorderSide(color: Colors.redAccent),
              padding: EdgeInsets.symmetric(
                horizontal: defaultPadding,
                vertical:
                    defaultPadding / (Responsive.isMobile(context) ? 2 : 1),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: isLoading
                ? null
                : () => ref.read(authControllerProvider.notifier).logout(),
            icon: isLoading
                ? SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppConstants.primaryColor,
                    ),
                  )
                : const Icon(Icons.logout, size: 18),
            label: Responsive.isMobile(context)
                ? const Text("")
                : Text(isLoading ? "Logging Out..." : "Logout"),
          ),
        ],
      ),
    );
  }
}

class ProfileCard extends ConsumerWidget {
  const ProfileCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    return Container(
      margin: EdgeInsets.only(left: defaultPadding),
      padding: EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: defaultPadding / 2,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Replace Image.asset with this after the usermodel has been update to include avatarUrl
          // ClipRRect(
          //   borderRadius: BorderRadius.circular(20),
          //   child: user?.avatarUrl != null
          //       ? Image.network(user!.avatarUrl!, height: 38)
          //       : Image.asset("assets/images/profile_pic.png", height: 38),
          // ),
          // Adjusted profile picture size for better responsiveness
          Image.asset(
            "assets/images/profile_pic.png",
            height: Responsive.isMobile(context) ? 32 : 38, // Adjusted size
          ),
          if (!Responsive.isMobile(context))
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: defaultPadding / 2,
              ),
              child: Text(
                user?.username ?? "John Doe",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500, // Slightly lighter font
                ),
              ),
            ),
          Icon(Icons.keyboard_arrow_down),
        ],
      ),
    );
  }
}

class SearchField extends StatelessWidget {
  const SearchField({super.key});

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: "Search",
        fillColor: Theme.of(context).primaryColor.withOpacity(0.1),
        filled: true,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
        suffixIcon: InkWell(
          onTap: () {},
          child: Container(
            padding: EdgeInsets.all(defaultPadding * 0.75),
            margin: EdgeInsets.symmetric(horizontal: defaultPadding / 2),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            child: SvgPicture.asset("assets/icons/Search.svg"),
          ),
        ),
      ),
    );
  }
}
