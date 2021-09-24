import 'package:bis/database/repositories/estate_repository.dart';
import 'package:bis/shared/models/estate.dart';

class Cached {
  Cached._();
  static final Cached instance = Cached._();

  static List<Estate> _estates = [];

  static Future<List<Estate>> get estates async {
    if (_estates.isEmpty) {
      _estates = await EstateRepository.instance.all();
    }

    return _estates;
  }
}
