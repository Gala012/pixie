import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/pixie_berry_pixel_canvas.dart';
import '../../main.dart';
import 'pixie_berry_home_logic.dart';
class PBHomeView extends GetView<PBHomeLogic> {
  const PBHomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pbBg,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: Obx(() => CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(child: _buildBanner()),
                      if (controller.isLoading.value)
                        const SliverFillRemaining(
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else
                        SliverPadding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 10.h),
                          sliver: _buildGrid(),
                        ),
                    ],
                  )),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildTopBar() {
    return Container(
      padding: EdgeInsets.only(top: 42.h),
      decoration: BoxDecoration(
        color: pbWhite,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: _buildMainTabs(),
    );
  }
  Widget _buildMainTabs() {
    return SizedBox(
      height: 48.h,
      child: Row(
        children: [
          Expanded(
            child: Obx(() {
              final selectedIndex = controller.selectedMain.value;
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                itemCount: controller.mainTabs.length,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (_, i) {
                  final isActive = selectedIndex == i;
                  return _buildTabItem(
                    label: controller.mainTabs[i],
                    isActive: isActive,
                    onTap: () => controller.onMainTab(i),
                  );
                },
              );
            }),
          ),
          _buildMenuButton(),
        ],
      ),
    );
  }
  Widget _buildTabItem({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: isActive ? pbPrimary.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(20.h),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              style: TextStyle(
                fontSize: isActive ? 15.sp : 14.sp,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? pbPrimary : const Color(0xFF666666),
                letterSpacing: isActive ? 0.3 : 0,
              ),
              child: Text(label),
            ),
            SizedBox(height: 4.h),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              height: 2.5.h,
              width: isActive ? 20.w : 0,
              decoration: BoxDecoration(
                color: pbPrimary,
                borderRadius: BorderRadius.circular(1.5.h),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildMenuButton() {
    return GestureDetector(
      onTap: () {
      },
      child: Container(
        width: 48.w,
        height: 48.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pbWhite,
          border: Border(
            left: BorderSide(
              color: Colors.grey.withOpacity(0.15),
              width: 1,
            ),
          ),
        ),
        child: Icon(
          Icons.filter_list_rounded,
          size: 22.w,
          color: const Color(0xFF666666),
        ),
      ),
    );
  }
  Widget _buildBanner() {
    return Padding(
      padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 0),
      child: GestureDetector(
        onTap: () {
          Get.toNamed('/pixie_berry_town');
        },
        child: Container(
          height: 72.h,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF05E87C), Color(0xFF3EDAA8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14.w),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF05E87C).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(width: 12.w),
              _buildTownIcon(),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pixel Town',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: pbWhite,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Build your pixel world!',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: pbWhite.withOpacity(0.85),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 32.w,
                height: 32.w,
                margin: EdgeInsets.only(right: 12.w),
                decoration: BoxDecoration(
                  color: pbWhite.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: pbWhite,
                  size: 18.w,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildTownIcon() {
    return Container(
      width: 48.w,
      height: 48.w,
      decoration: BoxDecoration(
        color: pbWhite.withOpacity(0.25),
        borderRadius: BorderRadius.circular(12.w),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              Icons.location_city_rounded,
              color: pbWhite,
              size: 28.w,
            ),
          ),
          Positioned(
            top: 6.h,
            right: 6.w,
            child: Container(
              width: 8.w,
              height: 8.w,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD700),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildGrid() {
    final items = controller.displayItems;
    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 60.h),
          child: Center(
            child: Text('No images in this category',
                style: TextStyle(fontSize: 14.sp, color: pbGrey)),
          ),
        ),
      );
    }
    return SliverGrid(
      delegate: SliverChildBuilderDelegate(
        (_, i) => _buildCard(items[i]),
        childCount: items.length,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8.w,
        mainAxisSpacing: 8.h,
        childAspectRatio: 1,
      ),
    );
  }
  Widget _buildCard(ImageItem item) {
    return GestureDetector(
      onTap: () async {
        await Get.toNamed('/pixie_berry_coloring', arguments: {'id': item.id});
        controller.refreshProgress();
      },
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: pbWhite,
          borderRadius: BorderRadius.circular(14.w),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            item.isBlind && item.status != 2
                ? _buildBlindCard()
                : _buildPreviewImage(item.id),
            if (item.status == 1)
              Positioned(bottom: 6, right: 6, child: _buildProgressBadge(item)),
            if (item.status == 2)
              Positioned(top: 6, right: 6, child: _buildCompletedBadge()),
          ],
        ),
      ),
    );
  }
  Widget _buildPreviewImage(String id) {
    final item = controller.displayItems.firstWhereOrNull((e) => e.id == id);
    if (item == null ||
        item.pixelGrid.isEmpty ||
        item.paintedGrid.isEmpty ||
        item.status == 0) {
      return Image.asset(
        'assets/pixie_data/images/$id/preview.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildErrorCard(),
      );
    }
    return PBPixelCanvas(
      pixelGrid: item.pixelGrid,
      paintedGrid: item.paintedGrid,
      defaultColors: item.colors,
      customColors: const {},
      selectedNumber: null,
      isEditMode: false,
      showNumbers: false,
      hintCells: const {},
    );
  }
  Widget _buildBlindCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFEEEEEE),
            const Color(0xFFDDDDDD),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '?',
                  style: TextStyle(
                      fontSize: 56.sp,
                      fontWeight: FontWeight.bold,
                      color: pbPrimary.withOpacity(0.4)),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: pbPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.w),
              ),
              child: Text(
                'Mystery Box',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: pbPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildErrorCard() {
    return Container(
      color: const Color(0xFFF5F5F5),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image_outlined,
                size: 32.w, color: Colors.grey[400]),
            SizedBox(height: 4.h),
            Text('Asset Error',
                style: TextStyle(fontSize: 11.sp, color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }
  Widget _buildProgressBadge(ImageItem item) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: pbPrimary.withOpacity(0.85),
        borderRadius: BorderRadius.circular(8.w),
      ),
      child: Text(
        '${(item.completionRate * 100).toStringAsFixed(0)}%',
        style: TextStyle(
            fontSize: 10.sp, color: pbWhite, fontWeight: FontWeight.bold),
      ),
    );
  }
  Widget _buildCompletedBadge() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration:
          const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle),
      child: Icon(Icons.check_rounded, color: pbWhite, size: 14.w),
    );
  }
}
