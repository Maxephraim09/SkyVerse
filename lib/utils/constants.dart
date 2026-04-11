class Constants {
  // App info
  static const String appName = 'SkyVerse';
  static const String appVersion = '1.0.0';
  
  // Hymn lists (will be loaded from database)
  static List<dynamic> sssHymns = [];
  static List<dynamic> lwHymns = [];
  
  // Database
  static const String databaseName = 'skyverse.db';
  static const int databaseVersion = 1;
  
  // Hymn books
  static const String sss = 'SSS';
  static const String lw = 'LW';
  
  // Font sizes
  static const double minFontSize = 12;
  static const double maxFontSize = 24;
  static const double defaultFontSize = 16;
  
  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  
  // Shared preferences keys
  static const String prefThemeMode = 'themeMode';
  static const String prefFontSize = 'fontSize';
  static const String prefServiceMode = 'serviceMode';
  static const String prefLastOpened = 'lastOpened';
  static const String prefLastOpenedId = 'lastOpenedId';
  static const String prefLastOpenedBook = 'lastOpenedBook';
  
  // Asset paths
  static const String sssHymnsPath = 'assets/data/sss_hymns.json';
  static const String lwHymnsPath = 'assets/data/lw_hymns.json';
  static const String biblePath = 'assets/data/bible.json';
  
  // URLs
  static const String websiteUrl = 'https://skyverse.com';
  static const String privacyPolicyUrl = 'https://skyverse.com/privacy';
  static const String supportEmail = 'support@skyverse.com';
  
  // Share message
  static const String shareMessage = '''
Check out SkyVerse - A beautiful offline hymn and Bible app!

Features:
• Sacred Songs & Solos (SS&S)
• Litafin Wakoki (LW)
• Complete Bible offline
• Cross-referenced hymns
• Service mode for church use

Download now: [App Store Link]
''';
}