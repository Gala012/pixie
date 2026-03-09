import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pixie_berry/pages/pixie_berry_all/pixie_berry_all_binding.dart';
import 'package:pixie_berry/pages/pixie_berry_all/pixie_berry_all_view.dart';
import 'package:pixie_berry/pages/pixie_berry_coloring/pixie_berry_coloring_sort.dart';
import '../pages/pixie_berry_tab/pixie_berry_tab_binding.dart';
import '../pages/pixie_berry_tab/pixie_berry_tab_view.dart';
import '../pages/pixie_berry_home/pixie_berry_home_binding.dart';
import '../pages/pixie_berry_home/pixie_berry_home_view.dart';
import '../pages/pixie_berry_town/pixie_berry_town_binding.dart';
import '../pages/pixie_berry_town/pixie_berry_town_view.dart';
import '../pages/pixie_berry_works/pixie_berry_works_binding.dart';
import '../pages/pixie_berry_works/pixie_berry_works_view.dart';
import '../pages/pixie_berry_coloring/pixie_berry_coloring_binding.dart';
import '../pages/pixie_berry_coloring/pixie_berry_coloring_view.dart';
import '../pages/pixie_berry_result/pixie_berry_result_binding.dart';
import '../pages/pixie_berry_result/pixie_berry_result_view.dart';
import '../pages/pixie_berry_settings/pixie_berry_settings_binding.dart';
import '../pages/pixie_berry_settings/pixie_berry_settings_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'db_pixie_berry/db_pixie_berry_service.dart';
const Color pbPrimary = Color(0xFFFA5053);
const Color pbBg = Color(0xFFF0F2F8);
const Color pbGreen = Color(0xFF05E87C);
const Color pbMint = Color(0xFF3EDAA8);
const Color pbPink = Color(0xFFFFEDF9);
const Color pbGold = Color(0xFFFFD700);
const Color pbPurple = Color(0xFFC79EFF);
const Color pbWhite = Color(0xFFFFFFFF);
const Color pbGrey = Color(0xFF999999);
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Get.putAsync(() async => DbPixieBerryService());
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          getPages: Berry,
          initialRoute: '/',
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: pbPrimary,
            scaffoldBackgroundColor: pbBg,
            colorScheme: const ColorScheme.light(
              primary: pbPrimary,
              surface: pbWhite,
            ),
            appBarTheme: AppBarTheme(
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              backgroundColor: pbWhite,
              titleTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17.sp,
                color: const Color(0xFF1A1A1A),
              ),
              iconTheme: const IconThemeData(
                size: 22,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ),
        );
      },
    );
  }
}
List<GetPage<dynamic>> Berry = [
  GetPage(
    name: '/',
    page: () => const PixieBerryAllView(),
    binding: PixieBerryAllBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/pixie_berry_tab',
    page: () => const PBTabView(),
    binding: PBTabBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/pixie_berry_home',
    page: () => const PBHomeView(),
    binding: PBHomeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/pixie_berry_town',
    page: () => const PBTownView(),
    binding: PBTownBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/pixie_berry_works',
    page: () => const PBWorksView(),
    binding: PBWorksBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/pixie_berry_coloring_sort',
    page: () => const PixieBerryColoringSort(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/pixie_berry_coloring',
    page: () => const PBColoringView(),
    binding: PBColoringBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/pixie_berry_result',
    page: () => const PBResultView(),
    binding: PBResultBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/pixie_berry_settings',
    page: () => const PBSettingsView(),
    binding: PBSettingsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];