import 'package:get/get.dart';
import '../pixie_berry_home/pixie_berry_home_logic.dart';
import '../pixie_berry_works/pixie_berry_works_logic.dart';
class PBTabLogic extends GetxController {
  final currentIndex = 0.obs;
  void onTabChange(int index) {
    currentIndex.value = index;
    if (index == 0) {
      try {
        final homeLogic = Get.find<PBHomeLogic>();
        homeLogic.refreshProgress();
      } catch (e) {
      }
    } else if (index == 1) {
      try {
        final worksLogic = Get.find<PBWorksLogic>();
        worksLogic.refreshData();
      } catch (e) {
      }
    }
  }
}
