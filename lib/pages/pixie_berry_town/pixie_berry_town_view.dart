import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'pixie_berry_town_logic.dart';
class PBTownView extends GetView<PBTownLogic> {
  const PBTownView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pbBg,
      appBar: AppBar(
        backgroundColor: pbWhite,
        elevation: 0,
        title: Text('Pixel Town',
            style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1A1A1A))),
      ),
      body: SafeArea(
        bottom: false,
        child: Obx(() => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(child: _buildMap()),
                  _buildProgressBar(),
                ],
              )),
      ),
    );
  }
  Widget _buildMap() {
    return Obx(() => SingleChildScrollView(
          padding: EdgeInsets.all(12.w),
          child: Column(
            children: [
              _buildSkyBanner(),
              SizedBox(height: 10.h),
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8.w,
                  mainAxisSpacing: 8.h,
                  childAspectRatio: 0.85,
                ),
                itemCount: controller.buildings.length,
                itemBuilder: (_, i) =>
                    _buildBuildingCard(controller.buildings[i]),
              ),
            ],
          ),
        ));
  }
  Widget _buildSkyBanner() {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB3DAFF), Color(0xFFE0F0FF)],
        ),
        borderRadius: BorderRadius.circular(16.w),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wb_sunny_rounded, color: pbGold, size: 32.w),
          SizedBox(width: 10.w),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pixel Town',
                  style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A4E8A))),
              Text('Build your pixel world!',
                  style: TextStyle(
                      fontSize: 12.sp, color: const Color(0xFF4A7EB5))),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildBuildingCard(Building building) {
    final isCompleted = building.status == 2;
    final isInProgress = building.status == 1;
    final isNone = building.status == 0;
    return GestureDetector(
      onTap: () async {
        await Get.toNamed('/pixie_berry_coloring',
            arguments: {'id': building.imageId, 'isTown': true});
        controller.refreshProgress();
      },
      child: Container(
        decoration: BoxDecoration(
          color: pbWhite,
          borderRadius: BorderRadius.circular(12.w),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12.w),
                  topRight: Radius.circular(12.w),
                ),
                child: _buildBuildingImage(
                    building, isCompleted, isInProgress, isNone),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      building.name,
                      style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF333333)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isCompleted)
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                      decoration: BoxDecoration(
                          color: pbGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4.w)),
                      child: Text('Done',
                          style: TextStyle(
                              fontSize: 9.sp,
                              color: pbGreen,
                              fontWeight: FontWeight.bold)),
                    ),
                  if (isInProgress)
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                      decoration: BoxDecoration(
                          color: pbPrimary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4.w)),
                      child: Text(
                        '${(building.completionRate! * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                            fontSize: 9.sp,
                            color: pbPrimary,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildBuildingImage(
      Building building, bool isCompleted, bool isInProgress, bool isNone) {
    if (isNone) {
      return Container(
        color: const Color(0xFFEEEEEE),
        child: Center(
          child: CustomPaint(
            size: const Size(double.infinity, double.infinity),
            painter: _BuildingPainter(color: Colors.grey[400]!),
          ),
        ),
      );
    }
    return Container(
      color: isCompleted
          ? building.color.withOpacity(0.15)
          : const Color(0xFFEEEEEE),
      child: Stack(
        children: [
          Center(
            child: CustomPaint(
              size: const Size(double.infinity, double.infinity),
              painter: _BuildingPainter(
                color: isCompleted
                    ? building.color
                    : (isInProgress
                        ? building.color.withOpacity(0.5)
                        : Colors.grey[400]!),
              ),
            ),
          ),
          if (isInProgress)
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.3),
              ),
            ),
        ],
      ),
    );
  }
  Widget _buildProgressBar() {
    return Obx(() => Container(
          padding: EdgeInsets.all(16.w),
          color: pbWhite,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Town Progress',
                      style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A1A1A))),
                  Text(
                    '${controller.completedBuildings.value}/${controller.totalBuildings.value}',
                    style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: pbMint),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(4.h),
                child: LinearProgressIndicator(
                  value: controller.progress.value,
                  minHeight: 8.h,
                  backgroundColor: const Color(0xFFEEEEEE),
                  valueColor: const AlwaysStoppedAnimation<Color>(pbMint),
                ),
              ),
            ],
          ),
        ));
  }
}
class _BuildingPainter extends CustomPainter {
  final Color color;
  const _BuildingPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Rect.fromLTWH(w * 0.2, h * 0.35, w * 0.6, h * 0.55), paint);
    final roofPath = Path()
      ..moveTo(w * 0.1, h * 0.35)
      ..lineTo(w * 0.5, h * 0.1)
      ..lineTo(w * 0.9, h * 0.35)
      ..close();
    canvas.drawPath(roofPath, paint);
    final doorPaint = Paint()..color = Colors.white.withOpacity(0.5);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.4, h * 0.65, w * 0.2, h * 0.25), doorPaint);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.25, h * 0.45, w * 0.15, h * 0.12), doorPaint);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.6, h * 0.45, w * 0.15, h * 0.12), doorPaint);
  }
  @override
  bool shouldRepaint(covariant _BuildingPainter old) => old.color != color;
}
