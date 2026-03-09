import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/pixie_berry_pixel_canvas.dart';
import '../../main.dart';
import 'pixie_berry_coloring_logic.dart';
class PBColoringView extends GetView<PBColoringLogic> {
  const PBColoringView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pbWhite,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              _buildTopBar(),
              Expanded(child: _buildCanvasArea()),
              Obx(() => controller.isEditMode.value
                  ? _buildToolBar()
                  : const SizedBox.shrink()),
              _buildColorSelector(),
              Obx(() => controller.showColorPicker.value
                  ? _buildColorPickerPanel()
                  : const SizedBox.shrink()),
              SizedBox(height: 10.h),
            ],
          );
        }),
      ),
    );
  }
  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          _buildBackButton(),
          const Spacer(),
          _buildProgressPill(),
          const Spacer(),
          _buildFavoriteButton(),
        ],
      ),
    );
  }
  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () => Get.back(),
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6)
          ],
        ),
        child: Icon(Icons.chevron_left_rounded,
            size: 24.w, color: const Color(0xFF333333)),
      ),
    );
  }
  Widget _buildProgressPill() {
    return Obx(() => Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: const Color(0xFFEDE8FF),
            borderRadius: BorderRadius.circular(20.w),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 20.w,
                height: 20.w,
                child: CustomPaint(
                  painter: _PieChartPainter(
                      progress: controller.progress.value / 100),
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                '${controller.progress.value.toStringAsFixed(1)}%',
                style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF7B5FD4)),
              ),
            ],
          ),
        ));
  }
  Widget _buildFavoriteButton() {
    return GestureDetector(
      onTap: controller.onFavoriteTap,
      child: Obx(() => Container(
            width: 40.w,
            height: 40.w,
            decoration: const BoxDecoration(
                color: Color(0xFFF0F0F0), shape: BoxShape.circle),
            child: Icon(
              controller.isFavorite.value
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              size: 20.w,
              color: controller.isFavorite.value
                  ? pbPrimary
                  : const Color(0xFF333333),
            ),
          )),
    );
  }
  Widget _buildCanvasArea() {
    return LayoutBuilder(builder: (context, constraints) {
      controller.viewportWidth = constraints.maxWidth;
      controller.viewportHeight = constraints.maxHeight;
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildInteractiveCanvas(),
          Obx(() => controller.showGestureGuide.value
              ? _buildGestureGuide()
              : const SizedBox.shrink()),
        ],
      );
    });
  }
  Widget _buildInteractiveCanvas() {
    return Obx(() {
      final panEnabled = controller.panEnabled.value;
      final minScale = controller.minScale.value;
      final maxScale = controller.maxScale.value;
      return Listener(
        onPointerDown: (e) => controller.handlePointerDown(e.localPosition),
        onPointerMove: (e) => controller.handlePointerMove(e.localPosition),
        onPointerUp: (_) => controller.handlePointerUp(),
        onPointerCancel: (_) => controller.handlePointerUp(),
        behavior: HitTestBehavior.translucent,
        child: InteractiveViewer(
          transformationController: controller.transformController,
          minScale: minScale,
          maxScale: maxScale,
          panEnabled: panEnabled,
          constrained: true,
          boundaryMargin: EdgeInsets.all(80.w),
          child: Obx(() {
            controller.repaintToken.value;
            return PBPixelCanvas(
              pixelGrid: controller.pixelGrid,
              paintedGrid: controller.paintedGrid,
              defaultColors: controller.defaultColors,
              customColors: Map.from(controller.customColors),
              selectedNumber: controller.selectedNumber.value,
              isEditMode: controller.isEditMode.value,
              showNumbers: controller.showNumbers.value,
              hintCells: const {},
            );
          }),
        ),
      );
    });
  }
  Widget _buildGestureGuide() {
    return Positioned.fill(
      child: Listener(
        onPointerDown: (_) => controller.onDismissGuide(),
        behavior: HitTestBehavior.translucent,
        child: Container(
          color: Colors.black.withOpacity(0.45),
          child: IgnorePointer(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_back_rounded,
                          color: Colors.white, size: 36.w),
                      SizedBox(width: 4.w),
                      Icon(Icons.back_hand_outlined,
                          color: Colors.white70, size: 44.w),
                      SizedBox(width: 28.w),
                      Icon(Icons.back_hand_outlined,
                          color: Colors.white70, size: 44.w),
                      SizedBox(width: 4.w),
                      Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 36.w),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'Pinch to zoom in and start coloring!',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Tap to dismiss',
                    style: TextStyle(color: Colors.white60, fontSize: 13.sp),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildToolBar() {
    return Obx(() => Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28.w),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: pbPrimary.withOpacity(0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildToolButton(
                emoji: '🖌️',
                label: 'Brush',
                isActive: controller.activeTool.value == 'brush' &&
                    !controller.isEraserMode.value,
                onTap: controller.onBrushTap,
              ),
              _buildToolDivider(),
              _buildToolButton(
                emoji: '💣',
                label: 'Bomb',
                isActive: controller.activeTool.value == 'bomb',
                onTap: controller.onBombTap,
              ),
              _buildToolDivider(),
              _buildToolButton(
                emoji: '✨',
                label: 'Magic',
                isActive: controller.activeTool.value == 'magic',
                onTap: controller.onMagicTap,
              ),
              _buildToolDivider(),
              _buildEraserButton(),
            ],
          ),
        ));
  }
  Widget _buildToolDivider() {
    return Container(
      width: 1.w,
      height: 32.h,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.08),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
  Widget _buildToolButton({
    required String emoji,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: isActive ? 56.w : 52.w,
            height: isActive ? 56.w : 52.w,
            decoration: BoxDecoration(
              gradient: isActive
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        pbPrimary.withOpacity(0.15),
                        pbPrimary.withOpacity(0.08),
                      ],
                    )
                  : null,
              color: isActive ? null : const Color(0xFFF8F8F8),
              shape: BoxShape.circle,
              border: isActive
                  ? Border.all(color: pbPrimary, width: 2)
                  : Border.all(color: Colors.black.withOpacity(0.05), width: 1),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: pbPrimary.withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            alignment: Alignment.center,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 200),
              scale: isActive ? 1.1 : 1.0,
              child: Text(emoji, style: TextStyle(fontSize: 24.sp)),
            ),
          ),
          SizedBox(height: 4.h),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: isActive ? 11.sp : 10.sp,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive ? pbPrimary : const Color(0xFF999999),
            ),
            child: Text(label),
          ),
        ],
      ),
    );
  }
  Widget _buildEraserButton() {
    return Obx(() => _buildToolButton(
          emoji: '🧹',
          label: 'Eraser',
          isActive: controller.isEraserMode.value,
          onTap: controller.onToggleEraser,
        ));
  }
  Widget _buildColorSelector() {
    return SizedBox(
      height: 64.h,
      child: Obx(() => ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: controller.paletteSorted.length + 1,
            itemBuilder: (_, i) {
              if (i == 0) return _buildRainbowCircle();
              return _buildColorCircle(controller.paletteSorted[i - 1]);
            },
          )),
    );
  }
  Widget _buildRainbowCircle() {
    return GestureDetector(
      onTap: () => controller.showColorPicker.toggle(),
      child: Container(
        width: 48.w,
        height: 48.w,
        margin: EdgeInsets.only(right: 10.w, top: 8.h, bottom: 8.h),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const SweepGradient(
            colors: [
              Colors.red,
              Colors.orange,
              Colors.yellow,
              Colors.green,
              Colors.blue,
              Colors.purple,
              Colors.red,
            ],
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 6)
          ],
        ),
      ),
    );
  }
  Widget _buildColorCircle(PaletteEntry entry) {
    final isSelected = controller.selectedNumber.value == entry.number;
    return GestureDetector(
      onTap: () => controller.onSelectColor(entry.number),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: isSelected ? 56.w : 48.w,
        height: isSelected ? 56.w : 48.w,
        margin: EdgeInsets.only(
            right: 10.w,
            top: isSelected ? 4.h : 8.h,
            bottom: isSelected ? 4.h : 8.h),
        decoration: BoxDecoration(
          color: entry.color,
          shape: BoxShape.circle,
          border: isSelected ? Border.all(color: pbWhite, width: 3) : null,
          boxShadow: [
            if (isSelected)
              BoxShadow(
                  color: entry.color.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 2),
            BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          entry.number.toString(),
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.bold,
            color: _contrastColor(entry.color),
          ),
        ),
      ),
    );
  }
  Widget _buildColorPickerPanel() {
    return Container(
      height: 88.h,
      color: const Color(0xFFF8F8F8),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select hue for color ${controller.selectedNumber.value ?? '-'}',
                  style: TextStyle(
                      fontSize: 11.sp, color: const Color(0xFF666666)),
                ),
                SizedBox(height: 6.h),
                Expanded(child: _buildHueSlider()),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: () {
              final selected = controller.selectedNumber.value;
              if (selected != null) controller.resetCustomColor(selected);
            },
            child: Container(
              margin: EdgeInsets.only(top: 16.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(8.w),
              ),
              child: Text('Reset',
                  style: TextStyle(
                      fontSize: 12.sp, color: const Color(0xFF333333))),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildHueSlider() {
    return LayoutBuilder(builder: (context, constraints) {
      return GestureDetector(
        onTapDown: (d) => _applyHue(d.localPosition.dx, constraints.maxWidth),
        onHorizontalDragUpdate: (d) =>
            _applyHue(d.localPosition.dx, constraints.maxWidth),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.w),
            gradient: const LinearGradient(colors: [
              Color(0xFFFF0000),
              Color(0xFFFFFF00),
              Color(0xFF00FF00),
              Color(0xFF00FFFF),
              Color(0xFF0000FF),
              Color(0xFFFF00FF),
              Color(0xFFFF0000),
            ]),
          ),
        ),
      );
    });
  }
  void _applyHue(double dx, double width) {
    final selected = controller.selectedNumber.value;
    if (selected == null) return;
    final hue = (dx / width * 360).clamp(0.0, 360.0);
    final color = HSVColor.fromAHSV(1.0, hue, 0.85, 0.9).toColor();
    controller.updateCustomColor(selected, color);
  }
  Color _contrastColor(Color bg) {
    return bg.computeLuminance() > 0.4 ? Colors.black87 : Colors.white;
  }
}
class _PieChartPainter extends CustomPainter {
  final double progress;
  const _PieChartPainter({required this.progress});
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1;
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFCCBBFF));
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -1.5708,
        6.2832 * progress,
        true,
        Paint()..color = const Color(0xFF7B5FD4),
      );
    }
  }
  @override
  bool shouldRepaint(covariant _PieChartPainter old) =>
      old.progress != progress;
}
