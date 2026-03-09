import 'package:get/get.dart';
import 'pixie_berry_tab_logic.dart';
import '../pixie_berry_home/pixie_berry_home_logic.dart';
import '../pixie_berry_works/pixie_berry_works_logic.dart';
import '../pixie_berry_settings/pixie_berry_settings_logic.dart';
class PBTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PBTabLogic>(() => PBTabLogic());
    Get.lazyPut<PBHomeLogic>(() => PBHomeLogic());
    Get.lazyPut<PBWorksLogic>(() => PBWorksLogic());
    Get.lazyPut<PBSettingsLogic>(() => PBSettingsLogic());
  }
}
