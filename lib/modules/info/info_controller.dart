import 'package:package_info/package_info.dart';

class InfoController {
  String? appName;
  String? packageName;
  String? version;
  String? buildNumber;

  Future<bool> loadInfo() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();

    appName = packageInfo.appName;
    packageName = packageInfo.packageName;
    version = packageInfo.version;
    buildNumber = packageInfo.buildNumber;
    return true;
  }
}
