import 'package:path_provider/path_provider.dart' as pp;

class PlatformPathProvider {
  static Future<String> getApplicationDocumentsDirectory() async {
    final dir = await pp.getApplicationDocumentsDirectory();
    return dir.path;
  }
}