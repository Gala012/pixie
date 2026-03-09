import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../db_pixie_berry/db_pixie_berry_service.dart';
import '../../utils/index.dart';
class PBSettingsLogic extends GetxController {
  final _db = Get.find<DbPixieBerryService>();
  final appVersion = '1.0.0'.obs;
  final isClearing = false.obs;
  @override
  void onInit() {
    super.onInit();
    _loadAppVersion();
  }
  Future<void> _loadAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion.value = packageInfo.version;
    } catch (e) {
      print('Error loading app version: $e');
      appVersion.value = '1.0.0';
    }
  }
  Future<void> onClearAllData() async {
    if (isClearing.value) return;
    isClearing.value = true;
    try {
      await _db.clearAllData();
      successToast('Data cleared');
      await Future.delayed(const Duration(milliseconds: 500));
      Get.offAllNamed('/pixie_berry_tab');
    } catch (e) {
      print('Error clearing data: $e');
      errorToast('Failed to clear data');
    } finally {
      isClearing.value = false;
    }
  }
}
