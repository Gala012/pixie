import 'package:get/get.dart';
import 'pixie_berry_town_logic.dart';
class PBTownBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PBTownLogic>(() => PBTownLogic());
  }
}
