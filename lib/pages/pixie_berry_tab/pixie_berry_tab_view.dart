import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import '../pixie_berry_home/pixie_berry_home_view.dart';
import '../pixie_berry_works/pixie_berry_works_view.dart';
import '../pixie_berry_settings/pixie_berry_settings_view.dart';
import 'pixie_berry_tab_logic.dart';
class PBTabView extends GetView<PBTabLogic> {
  const PBTabView({super.key});
  static const _tabs = [
    _TabItem(
        icon: Icons.home_rounded,
        outIcon: Icons.home_outlined,
        label: 'Home',
        hasDot: false),
    _TabItem(
        icon: Icons.photo_library_rounded,
        outIcon: Icons.photo_library_outlined,
        label: 'Works',
        hasDot: false),
    _TabItem(
        icon: Icons.settings_rounded,
        outIcon: Icons.settings_outlined,
        label: 'Settings',
        hasDot: false),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pbBg,
      body: Obx(
        () => IndexedStack(
          index: controller.currentIndex.value,
          children: const [
            PBHomeView(),
            PBWorksView(),
            PBSettingsView(),
          ],
        ),
      ),
      bottomNavigationBar: Obx(() => _buildBottomNav()),
    );
  }
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: pbWhite,
        border:
            Border(top: BorderSide(color: Colors.grey.shade200, width: 0.5)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 70.h,
          child: Row(
            children:
                List.generate(_tabs.length, (i) => _buildItem(_tabs[i], i)),
          ),
        ),
      ),
    );
  }
  Widget _buildItem(_TabItem tab, int index) {
    final isActive = controller.currentIndex.value == index;
    final color = isActive ? pbPrimary : pbGrey;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.onTabChange(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(isActive ? tab.icon : tab.outIcon,
                    size: 24.w, color: color),
                if (tab.hasDot)
                  Positioned(
                    top: -2,
                    right: -3,
                    child: Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: const BoxDecoration(
                          color: pbPrimary, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 3.h),
            Text(
              tab.label,
              style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: color),
            ),
          ],
        ),
      ),
    );
  }
}
class _TabItem {
  final IconData icon;
  final IconData outIcon;
  final String label;
  final bool hasDot;
  const _TabItem(
      {required this.icon,
      required this.outIcon,
      required this.label,
      required this.hasDot});
}
