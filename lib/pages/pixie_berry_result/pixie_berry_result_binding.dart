import 'package:get/get.dart';
import 'pixie_berry_result_logic.dart';
class PBResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PBResultLogic>(() => PBResultLogic());
  }
}
