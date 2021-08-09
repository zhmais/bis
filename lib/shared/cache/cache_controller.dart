import 'package:bis/apis/app/app_api.dart';

class CacheController {
  Future<void> updateCache() async {}

  Future<void> _updateStates() async {
    final api = AppApi();
    final states = await api.getStates();
    // TODO: save to database
  }

  Future<void> _updateCities(List<dynamic> states) async {
    final api = AppApi();
    states.forEach((element) async {
      final cities = await api.getCities(element);
      // TODO: save to database
    });
  }

  Future<void> _updateGroups() async {
    final api = AppApi();
    final groups = api.getGroups();
    // TODO: save to database
  }

  Future<void> _updateRegions() async {
    final api = AppApi();
    final regions = api.getRegions();
    // TODO: save to database
  }
}
