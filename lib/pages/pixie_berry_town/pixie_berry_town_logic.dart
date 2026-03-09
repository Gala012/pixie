import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_pixie_berry/db_pixie_berry_service.dart';

class PBTownLogic extends GetxController {
  final _dbService = Get.find<DbPixieBerryService>();
  final RxList<Building> buildings = <Building>[].obs;
  final RxInt completedBuildings = 0.obs;
  final RxInt totalBuildings = 0.obs;
  final RxDouble progress = 0.0.obs;
  final RxBool isLoading = true.obs;
  final List<Building> _predefinedBuildings = [
    Building(
        id: 1,
        name: 'Bakery',
        imageId: 'simple/flower',
        color: const Color(0xFF05E87C)),
    Building(
        id: 2,
        name: 'Library',
        imageId: 'simple/tree',
        color: const Color(0xFF3EDAA8)),
    Building(
        id: 3,
        name: 'Fountain',
        imageId: 'simple/star',
        color: const Color(0xFF4A90E2)),
    Building(
        id: 4,
        name: 'Park',
        imageId: 'simple/butterfly',
        color: const Color(0xFF8BC34A)),
    Building(
        id: 5,
        name: 'Market',
        imageId: 'simple/heart',
        color: const Color(0xFFFA5053)),
    Building(
        id: 6,
        name: 'School',
        imageId: 'simple/mushroom',
        color: const Color(0xFFFFC107)),
    Building(
        id: 7,
        name: 'Museum',
        imageId: 'simple/diamond',
        color: const Color(0xFFC79EFF)),
    Building(
        id: 8,
        name: 'Cafe',
        imageId: 'food/bubble_tea',
        color: const Color(0xFFFF9800)),
    Building(
        id: 9,
        name: 'Hospital',
        imageId: 'love/heart1',
        color: const Color(0xFFE91E63)),
    Building(
        id: 10,
        name: 'Station',
        imageId: 'animal/cat1',
        color: const Color(0xFF607D8B)),
    Building(
        id: 11,
        name: 'Hotel',
        imageId: 'animal/bunny1',
        color: const Color(0xFF9C27B0)),
    Building(
        id: 12,
        name: 'Theater',
        imageId: 'food/popcorn',
        color: const Color(0xFFFF5722)),
    Building(
        id: 13,
        name: 'Gallery',
        imageId: 'animal/bear',
        color: const Color(0xFF00BCD4)),
    Building(
        id: 14,
        name: 'Gym',
        imageId: 'food/avocado',
        color: const Color(0xFF795548)),
    Building(
        id: 15,
        name: 'Cinema',
        imageId: 'simple/moon',
        color: const Color(0xFF3F51B5)),
    Building(
        id: 16,
        name: 'Zoo',
        imageId: 'animal/elephant1',
        color: const Color(0xFF4CAF50)),
    Building(
        id: 17,
        name: 'Beach',
        imageId: 'animal/narwhal',
        color: const Color(0xFF00ACC1)),
    Building(
        id: 18,
        name: 'Castle',
        imageId: 'christmas/christmas_tree',
        color: const Color(0xFF673AB7)),
    Building(
        id: 19,
        name: 'Temple',
        imageId: 'food/lemon',
        color: const Color(0xFFFF6F00)),
    Building(
        id: 20,
        name: 'Tower',
        imageId: 'simple/smiley',
        color: const Color(0xFF1976D2)),
  ];
  @override
  void onInit() {
    super.onInit();
    loadBuildingsProgress();
  }

  Future<void> loadBuildingsProgress() async {
    try {
      isLoading.value = true;
      final List<Building> loadedBuildings = [];
      int completed = 0;
      for (var building in _predefinedBuildings) {
        final imageId = building.imageId;
        final progress = await _dbService.getColoringProgress(imageId);
        int status = 0;
        double? completionRate;
        if (progress != null) {
          completionRate = progress.completionRate;
          if (progress.isCompleted == 1) {
            status = 2;
            completed++;
          } else if (progress.completionRate > 0) {
            status = 1;
          }
        }
        loadedBuildings.add(Building(
          id: building.id,
          name: building.name,
          imageId: building.imageId,
          color: building.color,
          status: status,
          completionRate: completionRate,
        ));
      }
      buildings.value = loadedBuildings;
      totalBuildings.value = _predefinedBuildings.length;
      completedBuildings.value = completed;
      progress.value = totalBuildings.value > 0
          ? completedBuildings.value / totalBuildings.value
          : 0.0;
    } catch (e) {
      print('Error loading buildings progress: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshProgress() async {
    await loadBuildingsProgress();
  }

  String getBuildingImageId(int buildingId) {
    final building = buildings.firstWhereOrNull((b) => b.id == buildingId);
    return building?.imageId ?? 'simple/flower';
  }
}

class Building {
  final int id;
  final String name;
  final String imageId;
  final Color color;
  final int status;
  final double? completionRate;
  Building({
    required this.id,
    required this.name,
    required this.imageId,
    required this.color,
    this.status = 0,
    this.completionRate,
  });
}
