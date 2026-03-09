import 'package:get/get.dart';
import 'pixie_berry_settings_logic.dart';
class PBSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PBSettingsLogic>(() => PBSettingsLogic());
  }
}
