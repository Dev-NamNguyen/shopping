import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/features/home/presentation/view_model/home.viewmodel.dart';

class HomeQuickActionsSection extends StatefulWidget {
  const HomeQuickActionsSection({super.key});

  @override
  State<HomeQuickActionsSection> createState() =>
      _HomeQuickActionsSectionState();
}

class _HomeQuickActionsSectionState extends State<HomeQuickActionsSection> {
  late HomeViewModel _homeViewModel;

  @override
  Widget build(BuildContext context) {
    _homeViewModel = context.watch<HomeViewModel>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _actionItem(
            Icons.sports_tennis,
            "Cửa hàng",
            action: () {
              print("Navigate to Shop");
              _homeViewModel.setCurrentTab(1);
            },
          ),
          _actionItem(Icons.location_on, "Địa điểm"),
          _actionItem(Icons.calendar_month, "Đặt lịch\ntập"),
          _actionItem(Icons.newspaper, "Tin tức &\nSự kiện"),
        ],
      ),
    );
  }

  Widget _actionItem(IconData icon, String title, {Function()? action}) {
    return GestureDetector(
      onTap: action ??
          () {
            // Default action can be defined here
            print("Action for $title");
          },
      child: Builder(
        builder: (context) {
          return Column(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor:
                    context.resources.colors.themeColor.withOpacity(0.9),
                child: Icon(
                  icon,
                  size: 28,
                  color: context.resources.colors.backgroundColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }
}
