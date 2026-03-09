import 'package:get/get.dart';
import 'pixie_berry_works_logic.dart';
class PBWorksBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PBWorksLogic>(() => PBWorksLogic());
  }
}
