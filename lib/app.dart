import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/settings_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/hymn_provider.dart';
<<<<<<< HEAD
import 'providers/bible_provider.dart';
=======
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
import 'screens/home_screen.dart';
import 'screens/bible_screen.dart';
import 'screens/search_screen.dart';
import 'screens/more_screen.dart';
import 'screens/hymn_detail_screen.dart';
import 'screens/favorites_screen.dart';
import 'utils/theme.dart';
import 'utils/constants.dart';
import 'models/hymn_model.dart';

class SkyVerseApp extends StatelessWidget {
  const SkyVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => HymnProvider()),
<<<<<<< HEAD
        ChangeNotifierProvider(
          create: (context) => BibleProvider(
            Provider.of<SettingsProvider>(context, listen: false),
          ),
        ),
=======
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: Constants.appName,
            debugShowCheckedModeBanner: false,
            themeMode: settings.themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            initialRoute: '/',
            routes: {
              '/': (context) => const MainScreen(),
              '/favorites': (context) => const FavoritesScreen(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/hymn-detail') {
                // Properly cast the arguments
                final args = settings.arguments;
                if (args is Hymn) {
                  return MaterialPageRoute(
                    builder: (context) {
                      return HymnDetailScreen(hymn: args);
                    },
                  );
                }
              }
              return null;
            },
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
<<<<<<< HEAD

=======
  
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = const [
      HomeScreen(),
      BibleScreen(),
      SearchScreen(),
      MoreScreen(),
    ];
<<<<<<< HEAD

=======
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    // Initialize providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  Future<void> _initializeData() async {
    // Load hymns
    final hymnProvider = Provider.of<HymnProvider>(context, listen: false);
    await hymnProvider.loadHymns();
<<<<<<< HEAD

    // Load favorites
    final favoritesProvider =
        Provider.of<FavoritesProvider>(context, listen: false);
    await favoritesProvider.loadFavorites();

=======
    
    // Load favorites
    final favoritesProvider = Provider.of<FavoritesProvider>(context, listen: false);
    await favoritesProvider.loadFavorites();
    
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    // Check for last opened hymn
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (settings.lastOpenedHymnId != 0) {
      _showContinueDialog(settings);
    }
  }

  void _showContinueDialog(SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Welcome Back!'),
<<<<<<< HEAD
          content: Text('Continue reading "${settings.lastOpenedHymn}"?'),
=======
          content: Text(
            'Continue reading "${settings.lastOpenedHymn}"?'
          ),
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                // Load and navigate to last opened hymn
<<<<<<< HEAD
                final hymnProvider =
                    Provider.of<HymnProvider>(context, listen: false);
                await hymnProvider.loadHymnById(settings.lastOpenedHymnId);

=======
                final hymnProvider = Provider.of<HymnProvider>(context, listen: false);
                await hymnProvider.loadHymnById(settings.lastOpenedHymnId);
                
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
                if (hymnProvider.currentHymn != null && mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HymnDetailScreen(
                        hymn: hymnProvider.currentHymn!,
                      ),
                    ),
                  );
                }
              },
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.music_note),
            label: 'Hymns',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book),
            label: 'Bible',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz),
            label: 'More',
          ),
        ],
      ),
    );
  }
<<<<<<< HEAD
}
=======
}
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
