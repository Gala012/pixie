import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/pixie_berry_pixel_canvas.dart';
import '../../main.dart';
import 'pixie_berry_result_logic.dart';
class PBResultView extends GetView<PBResultLogic> {
  const PBResultView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pbWhite,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildArtwork()),
            _buildActions(),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: Column(
        children: [
          Text(
            '🎉',
            style: TextStyle(fontSize: 56.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            'Congratulations!',
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF333333),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'You\'ve completed "${controller.imageName}"',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              color: pbGrey,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildArtwork() {
    if (controller.pixelGrid.isEmpty || controller.paintedGrid.isEmpty) {
      return Center(
        child: Text(
          'No artwork data',
          style: TextStyle(fontSize: 16.sp, color: pbGrey),
        ),
      );
    }
    final gridHeight = controller.pixelGrid.length;
    final gridWidth =
        controller.pixelGrid.isNotEmpty ? controller.pixelGrid[0].length : 1;
    final aspectRatio = gridWidth / gridHeight;
    return Center(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: RepaintBoundary(
          key: controller.artworkKey,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 20.w),
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    pbPrimary.withOpacity(0.15),
                    pbPrimary.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(20.w),
                boxShadow: [
                  BoxShadow(
                    color: pbPrimary.withOpacity(0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.w),
                  border: Border.all(
                    color: pbPrimary.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.w),
                  child: PBPixelCanvas(
                    pixelGrid: controller.pixelGrid,
                    paintedGrid: controller.paintedGrid,
                    defaultColors: controller.colors,
                    customColors: const {},
                    selectedNumber: null,
                    isEditMode: false,
                    showNumbers: false,
                    hintCells: const {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildActions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: Icons.share_rounded,
              label: 'Share',
              onTap: controller.onShareTap,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildActionButton(
              icon: Icons.download_rounded,
              label: 'Save',
              onTap: controller.onSaveTap,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildActionButton(
              icon: Icons.home_rounded,
              label: 'Home',
              onTap: controller.onBackHome,
              isPrimary: true,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56.h,
        decoration: BoxDecoration(
          color: isPrimary ? pbPrimary : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12.w),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: pbPrimary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24.w,
              color: isPrimary ? pbWhite : const Color(0xFF333333),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isPrimary ? pbWhite : const Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
