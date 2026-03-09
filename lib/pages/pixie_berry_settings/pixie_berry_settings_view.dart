import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'pixie_berry_settings_logic.dart';
class PBSettingsView extends GetView<PBSettingsLogic> {
  const PBSettingsView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pbBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
              child: Text(
                'Settings',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    SizedBox(height: 8.h),
                    _buildSection(
                      title: 'Data',
                      children: [_buildClearDataItem()],
                    ),
                    SizedBox(height: 16.h),
                    _buildSection(
                      title: 'About',
                      children: [_buildVersionItem()],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildSection(
      {required String title, required List<Widget> children}) {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
            child: Text(
              title,
              style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF999999)),
            ),
          ),
          Divider(height: 1, color: const Color(0xFFE0E0E0)),
          ...children,
        ],
      ),
    );
  }
  Widget _buildClearDataItem() {
    return GestureDetector(
      onTap: () => _showClearConfirm(),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        color: Colors.transparent,
        child: Row(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: pbPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: Icon(Icons.delete_sweep_outlined,
                  color: pbPrimary, size: 20.w),
            ),
            SizedBox(width: 12.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Clear All Data',
                    style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: pbPrimary)),
                SizedBox(height: 2.h),
                Text('Remove all progress, tools & settings',
                    style: TextStyle(
                        fontSize: 12.sp, color: const Color(0xFF999999))),
              ],
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded,
                size: 20.w, color: const Color(0xFFCCCCCC)),
          ],
        ),
      ),
    );
  }
  Widget _buildVersionItem() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: pbMint.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10.w),
            ),
            child: Icon(Icons.info_outline_rounded, color: pbMint, size: 20.w),
          ),
          SizedBox(width: 12.w),
          Text('Version',
              style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF333333))),
          const Spacer(),
          Obx(() => Text(
                controller.appVersion.value,
                style:
                    TextStyle(fontSize: 14.sp, color: const Color(0xFF999999)),
              )),
        ],
      ),
    );
  }
  void _showClearConfirm() {
    Get.dialog(
      Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.w)),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: pbPrimary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child:
                    Icon(Icons.warning_rounded, color: pbPrimary, size: 28.w),
              ),
              SizedBox(height: 16.h),
              Text('Clear All Data?',
                  style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A1A1A))),
              SizedBox(height: 10.h),
              Text(
                'This will erase all coloring progress, tools, and settings. This action cannot be undone.',
                style: TextStyle(
                    fontSize: 13.sp,
                    color: const Color(0xFF888888),
                    height: 1.5),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12.w),
                        ),
                        alignment: Alignment.center,
                        child: Text('Cancel',
                            style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF555555))),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        controller.onClearAllData();
                      },
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: pbPrimary,
                          borderRadius: BorderRadius.circular(12.w),
                          boxShadow: [
                            BoxShadow(
                                color: pbPrimary.withOpacity(0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3))
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text('Confirm',
                            style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                                color: pbWhite)),
                      ),
                    ),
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
