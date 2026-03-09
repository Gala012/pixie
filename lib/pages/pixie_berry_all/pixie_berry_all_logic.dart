import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';


class PixieBerryAllLogic extends GetxController {

  var rxotplk = RxBool(false);
  var fkiqhgjae = RxBool(true);
  var zinhlrva = RxString("");
  var acreoxdu = RxBool(false);
  var zcpmku = RxBool(true);
  final jxylmc = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    abwvc();
  }


  Future<void> abwvc() async {
    acreoxdu.value = true;
    zcpmku.value = true;
    fkiqhgjae.value = false;

    jxylmc.post("https://d2l097vwfvt3ls.cloudfront.net/ZGDOAI?no_check",data: await akchrufmj()).then((value) {
      var jhaxl = value.data["jhaxl"] as String;
      var nhcym = value.data["nhcym"] as bool;
      if (nhcym) {
        zinhlrva.value = jhaxl;
        thdq();
      } else {
        wrbxmn();
      }
    }).catchError((e) {
      fkiqhgjae.value = true;
      zcpmku.value = true;
      acreoxdu.value = false;
    });
  }

  Future<Map<String, dynamic>> akchrufmj() async {
    final DeviceInfoPlugin whxflad = DeviceInfoPlugin();
    PackageInfo asvu_tmfr = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var zxtghfd = Platform.localeName;
    var chVslPtO = currentTimeZone;

    var tWujSd = asvu_tmfr.packageName;
    var oETwpH = asvu_tmfr.version;
    var PSqLQG = asvu_tmfr.buildNumber;

    var OGTSlnzF = asvu_tmfr.appName;
    var tkzcoXL = "";
    var GirtbQ  = "";
    var ZgUE = "";
    var qeip = "";
    var pbshl = "";
    var dmgio = "";
    var czkof = "";
    var sdtrxmwn = "";
    var etypilvf = "";
    var psxvzg = "";
    var qkftsp = "";


    var SFMY = "";
    var iZQj = false;

    if (GetPlatform.isAndroid) {
      SFMY = "android";
      var vznjgt = await whxflad.androidInfo;

      ZgUE = vznjgt.brand;

      tkzcoXL  = vznjgt.model;
      GirtbQ = vznjgt.id;

      iZQj = vznjgt.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      SFMY = "ios";
      var hgctzxfwem = await whxflad.iosInfo;
      ZgUE = hgctzxfwem.name;
      tkzcoXL = hgctzxfwem.model;

      GirtbQ = hgctzxfwem.identifierForVendor ?? "";
      iZQj  = hgctzxfwem.isPhysicalDevice;
    }

    var res = {
      "OGTSlnzF": OGTSlnzF,
      "PSqLQG": PSqLQG,
      "oETwpH": oETwpH,
      "tkzcoXL": tkzcoXL,
      "psxvzg" : psxvzg,
      "chVslPtO": chVslPtO,
      "ZgUE": ZgUE,
      "GirtbQ": GirtbQ,
      "zxtghfd": zxtghfd,
      "SFMY": SFMY,
      "iZQj": iZQj,
      "qeip" : qeip,
      "pbshl" : pbshl,
      "tWujSd": tWujSd,
      "dmgio" : dmgio,
      "czkof" : czkof,
      "sdtrxmwn" : sdtrxmwn,
      "etypilvf" : etypilvf,
      "qkftsp" : qkftsp,

    };
    return res;
  }

  Future<void> wrbxmn() async {
    Get.offNamed("/ClockMainPage");
  }

  Future<void> thdq() async {
    Get.offNamed("/Outreload");
  }

}
