import 'package:get/get.dart';

import 'pixie_berry_all_logic.dart';

class PixieBerryAllBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      PixieBerryAllLogic(),
      permanent: true,
    );
  }
}
