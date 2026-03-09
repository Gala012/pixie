import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/pixie_berry_pixel_canvas.dart';
import '../../main.dart';
import 'pixie_berry_works_logic.dart';
class PBWorksView extends GetView<PBWorksLogic> {
  const PBWorksView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pbBg,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 10.h),
                  _buildStatsCards(),
                  SizedBox(height: 10.h),
                  _buildWorksSection(),
                ],
              ),
            ),
            Obx(() {
              if (!controller.showDialog.value) return const SizedBox.shrink();
              return _buildEditDialog();
            }),
          ],
        ),
      ),
    );
  }
  Widget _buildStatsCards() {
    return Obx(() => Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Row(
            children: [
              Expanded(
                  child: _buildStatCard(
                color: const Color(0xFFF0EAFF),
                icon: Icons.hexagon_rounded,
                iconColor: pbPurple,
                title:
                    '${controller.unlockedCount.value}/${controller.totalCount.value}',
                subtitle: 'Unlocked',
              )),
              SizedBox(width: 8.w),
              Expanded(
                  child: _buildStatCard(
                color: const Color(0xFFFFEEEE),
                icon: Icons.palette_rounded,
                iconColor: pbPrimary,
                title: '${controller.completionRate.value.toStringAsFixed(1)}%',
                subtitle: 'Completion',
              )),
              SizedBox(width: 8.w),
              SizedBox(
                width: 60.w,
                child: _buildLeaderboardCard(),
              ),
            ],
          ),
        ));
  }
  Widget _buildStatCard({
    required Color color,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14.w),
      ),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
                color: iconColor.withOpacity(0.15), shape: BoxShape.circle),
            child: Icon(icon, size: 20.w, color: iconColor),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A1A1A))),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 10.sp, color: const Color(0xFF888888))),
              SizedBox(height: 4.h),
              Container(
                width: 50.w,
                height: 3.h,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildLeaderboardCard() {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E0),
        borderRadius: BorderRadius.circular(14.w),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.emoji_events_rounded, size: 28.w, color: pbGold),
          SizedBox(height: 4.h),
          Text('Top',
              style:
                  TextStyle(fontSize: 10.sp, color: const Color(0xFF888888))),
        ],
      ),
    );
  }
  Widget _buildWorksSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: pbWhite,
        borderRadius: BorderRadius.circular(16.w),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Obx(() => _buildTabRow()),
          Obx(() => _buildWorkGrid()),
        ],
      ),
    );
  }
  Widget _buildTabRow() {
    final tabs = [
      'In Progress(${controller.inProgressWorks.length})',
      'Completed',
      'Favorites'
    ];
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isActive = controller.selectedTab.value == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.onTabChange(i),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: Column(
                  children: [
                    Text(
                      tabs[i],
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight:
                            isActive ? FontWeight.bold : FontWeight.w400,
                        color: isActive ? pbPrimary : const Color(0xFF888888),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    if (isActive)
                      Container(
                        height: 2.h,
                        width: 28.w,
                        decoration: BoxDecoration(
                            color: pbPrimary,
                            borderRadius: BorderRadius.circular(2)),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
  Widget _buildWorkGrid() {
    final items = controller.currentList;
    if (items.isEmpty) {
      return Container(
        height: 200.h,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 48.w, color: Colors.grey[300]),
            SizedBox(height: 12.h),
            Text('No works yet',
                style: TextStyle(fontSize: 14.sp, color: Colors.grey[400])),
            SizedBox(height: 6.h),
            Text('Go to Home to start coloring!',
                style: TextStyle(fontSize: 12.sp, color: Colors.grey[400])),
          ],
        ),
      );
    }
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.all(12.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        childAspectRatio: 1,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _buildWorkCard(items[i]),
    );
  }
  Widget _buildWorkCard(WorkItem item) {
    return GestureDetector(
      onTap: () => Get.toNamed('/pixie_berry_coloring', arguments: {'id': item.id}),
      onLongPress: () => controller.onLongPressWork(item),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(12.w),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: PBPixelCanvas(
                pixelGrid: item.pixelGrid,
                paintedGrid: item.paintedGrid,
                defaultColors: item.colors,
                customColors: item.customColors,
                isEditMode: false,
                showNumbers: false,
              ),
            ),
            if (item.progress < 1.0 && item.progress > 0)
              Positioned(
                bottom: 6.h,
                right: 6.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8.w),
                  ),
                  child: Text(
                    '${(item.progress * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                        fontSize: 10.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            if (item.progress == 1.0)
              Positioned(
                top: 6.h,
                right: 6.w,
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: const BoxDecoration(
                      color: pbGreen, shape: BoxShape.circle),
                  child: Icon(Icons.check_rounded, color: pbWhite, size: 10.w),
                ),
              ),
          ],
        ),
      ),
    );
  }
  Widget _buildEditDialog() {
    final work = controller.selectedWork;
    if (work == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: controller.onCloseDialog,
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 24.w),
              decoration: BoxDecoration(
                color: pbWhite,
                borderRadius: BorderRadius.circular(20.w),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16.w),
                        child: RepaintBoundary(
                          key: controller.artworkKey,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14.w),
                            child: SizedBox(
                              height: 200.h,
                              width: double.infinity,
                              child: PBPixelCanvas(
                                pixelGrid: work.pixelGrid,
                                paintedGrid: work.paintedGrid,
                                defaultColors: work.colors,
                                customColors: work.customColors,
                                isEditMode: false,
                                showNumbers: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8.h,
                        right: 8.w,
                        child: GestureDetector(
                          onTap: controller.onCloseDialog,
                          child: Container(
                            width: 30.w,
                            height: 30.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEEEEE),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.close_rounded,
                                size: 16.w, color: const Color(0xFF666666)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        GestureDetector(
                          onTap: controller.onColorTap,
                          child: _buildDialogAction(
                              Icons.color_lens_outlined, 'Color'),
                        ),
                        GestureDetector(
                          onTap: controller.onShareTap,
                          child: _buildDialogAction(
                              Icons.save_alt_rounded, 'Save'),
                        ),
                        GestureDetector(
                          onTap: controller.onResetTap,
                          child: _buildDialogAction(
                              Icons.refresh_rounded, 'Reset'),
                        ),
                        GestureDetector(
                          onTap: controller.onDeleteTap,
                          child: _buildDialogAction(
                              Icons.delete_outline_rounded, 'Delete',
                              isDestructive: true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildDialogAction(IconData icon, String label,
      {bool isDestructive = false}) {
    final color = isDestructive ? pbPrimary : const Color(0xFF555555);
    return Column(
      children: [
        Container(
          width: 50.w,
          height: 50.w,
          decoration: BoxDecoration(
            color: isDestructive
                ? pbPrimary.withOpacity(0.1)
                : const Color(0xFFF5F5F5),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 22.w, color: color),
        ),
        SizedBox(height: 6.h),
        Text(label,
            style: TextStyle(
                fontSize: 12.sp, color: color, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
