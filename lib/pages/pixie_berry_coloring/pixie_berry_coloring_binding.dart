import 'package:get/get.dart';
import 'pixie_berry_coloring_logic.dart';
class PBColoringBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PBColoringLogic>(() => PBColoringLogic());
  }
}
