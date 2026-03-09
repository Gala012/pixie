import 'package:get/get.dart';
import 'pixie_berry_home_logic.dart';
class PBHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PBHomeLogic>(() => PBHomeLogic());
  }
}
