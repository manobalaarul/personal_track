import 'injector.dart';

class AppInitializer {
  static Future<void> init() async {
    await configureDependencies();
  }
}