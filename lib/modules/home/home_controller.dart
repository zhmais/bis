import 'package:bis/database/db_provider.dart';

class HomeController {
  Future<void> menuItemSelected(String item) async {
    switch (item) {
      case 'Limpar Banco de Dados':
        await wipeDatabase();
        break;
    }
  }

  Future<void> wipeDatabase() async => await DBProvider.instance.wipeDatabase();
}
