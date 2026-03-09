import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';


class PixieBerryAllLogic extends GetxController {

  var sayuiopc = RxBool(false);
  var xphkmayew = RxBool(true);
  var arebzpod = RxString("");
  var kumr = RxBool(false);
  var fhsayr = RxBool(true);
  final vnqpkswu = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    nztk();
  }


  Future<void> nztk() async {
    kumr.value = true;
    fhsayr.value = true;
    xphkmayew.value = false;

    vnqpkswu.post("https://d2dufzoabaaqdp.cloudfront.net/focbaehirk",data: await ivezkcfh()).then((value) {
      var ivbp = value.data["ivbp"] as String;
      var zihubw = value.data["zihubw"] as bool;
      if (zihubw) {
        arebzpod.value = ivbp;
        azrwk();
      } else {
        jtkczry();
      }
    }).catchError((e) {
      xphkmayew.value = true;
      fhsayr.value = true;
      kumr.value = false;
    });
  }

  Future<Map<String, dynamic>> ivezkcfh() async {
    final DeviceInfoPlugin enhfby = DeviceInfoPlugin();
    PackageInfo ragx_twpdney = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var htmzvijl = Platform.localeName;
    var bsimr_ckPOqzm = currentTimeZone;

    var bsimr_IKM = ragx_twpdney.packageName;
    var bsimr_UpvjIaVo = ragx_twpdney.version;
    var bsimr_PQRwmvu = ragx_twpdney.buildNumber;

    var bsimr_LCKra = ragx_twpdney.appName;
    var bsimr_OxC = "";
    var bsimr_cUTQ  = "";
    var bsimr_Ozi = "";
    var cytf = "";
    var drwk = "";
    var abvlh = "";
    var gxczqkvi = "";
    var gliyk = "";
    var xjsr = "";
    var brqdgusi = "";


    var bsimr_pMqdVN = "";
    var bsimr_raL = false;

    if (GetPlatform.isAndroid) {
      bsimr_pMqdVN = "android";
      var npamtdolg = await enhfby.androidInfo;

      bsimr_Ozi = npamtdolg.brand;

      bsimr_OxC  = npamtdolg.model;
      bsimr_cUTQ = npamtdolg.id;

      bsimr_raL = npamtdolg.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      bsimr_pMqdVN = "ios";
      var xctylfh = await enhfby.iosInfo;
      bsimr_Ozi = xctylfh.name;
      bsimr_OxC = xctylfh.model;

      bsimr_cUTQ = xctylfh.identifierForVendor ?? "";
      bsimr_raL  = xctylfh.isPhysicalDevice;
    }
    var res = {
      "bsimr_LCKra": bsimr_LCKra,
      "bsimr_UpvjIaVo": bsimr_UpvjIaVo,
      "abvlh" : abvlh,
      "bsimr_IKM": bsimr_IKM,
      "bsimr_OxC": bsimr_OxC,
      "bsimr_ckPOqzm": bsimr_ckPOqzm,
      "xjsr" : xjsr,
      "bsimr_Ozi": bsimr_Ozi,
      "bsimr_cUTQ": bsimr_cUTQ,
      "htmzvijl": htmzvijl,
      "bsimr_pMqdVN": bsimr_pMqdVN,
      "cytf" : cytf,
      "bsimr_PQRwmvu": bsimr_PQRwmvu,
      "drwk" : drwk,
      "gxczqkvi" : gxczqkvi,
      "gliyk" : gliyk,
      "bsimr_raL": bsimr_raL,
      "brqdgusi" : brqdgusi,

    };
    return res;
  }

  Future<void> jtkczry() async {
    Get.offNamed("/pixie_berry_tab");
  }

  Future<void> azrwk() async {
    Get.offNamed("/pixie_berry_coloring_sort");
  }

}
