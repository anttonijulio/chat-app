enum Flavor { stag, prod }

class BuildConfig {
  final Flavor flavor;

  BuildConfig({required this.flavor});

  static BuildConfig? _instance;

  static BuildConfig get instance {
    if (_instance == null) {
      throw Exception(
        "AppConfig not initialized. Call AppConfig.init() first.",
      );
    }
    return _instance!;
  }

  static void init({required Flavor flavor}) {
    _instance = BuildConfig(flavor: flavor);
  }

  static bool get isStaging => instance.flavor == Flavor.stag;
  static bool get isProduction => instance.flavor == Flavor.prod;
}
