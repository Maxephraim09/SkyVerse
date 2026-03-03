import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/hymn_list_tile.dart';
import '../providers/hymn_provider.dart';
import '../providers/settings_provider.dart';
import '../models/hymn_model.dart';
import 'search_screen.dart';
import '../widgets/loading_shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<Hymn> _searchResults = [];
  bool _isSearching = false;
  bool _isInitialized = false;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Add listener to tab changes to clear search when switching tabs
    _tabController.addListener(_handleTabChange);
    
    // Load hymns if not already loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  Future<void> _initializeData() async {
    if (_isInitialized) return;
    
    final hymnProvider = Provider.of<HymnProvider>(context, listen: false);
    if (hymnProvider.sssHymns.isEmpty && hymnProvider.lwHymns.isEmpty) {
      await hymnProvider.loadHymns();
    }
    
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  void _handleTabChange() {
    // Clear search results when switching tabs
    if (_isSearching) {
      setState(() {
        _searchResults.clear();
        _isSearching = false;
        _searchController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SkyVerse'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),
          Consumer<SettingsProvider>(
            builder: (context, settings, child) {
              return IconButton(
                icon: Icon(
                  settings.themeMode == ThemeMode.dark
                      ? Icons.light_mode
                      : Icons.dark_mode,
                ),
                onPressed: settings.toggleTheme,
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Sacred Songs & Solos'),
            Tab(text: 'Litafin Wakoki'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: 'Search by number, title or lyrics...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchResults.clear();
                            _isSearching = false;
                          });
                          _searchFocusNode.requestFocus();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) {
                if (value.length > 2) {
                  _performLocalSearch(value);
                } else {
                  setState(() {
                    _searchResults.clear();
                    _isSearching = false;
                  });
                }
              },
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SearchScreen(initialQuery: value),
                    ),
                  );
                }
              },
            ),
          ),
          
          // Content area
          Expanded(
            child: _isSearching
                ? _buildSearchResults()
                : _buildTabContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    if (!_isInitialized) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildHymnList('SSS'),
        _buildHymnList('LW'),
      ],
    );
  }

  Widget _buildHymnList(String hymnBook) {
    return Consumer<HymnProvider>(
      builder: (context, hymnProvider, child) {
        final hymns = hymnBook == 'SSS' 
            ? hymnProvider.sssHymns 
            : hymnProvider.lwHymns;
        
        if (hymnProvider.isLoading && hymns.isEmpty) {
          return const HymnListShimmer();
        }
        
        if (hymns.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.music_note,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No hymns found in ${hymnBook == 'SSS' ? 'SS&S' : 'LW'}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    hymnProvider.loadHymns();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        
        return RefreshIndicator(
          onRefresh: () => hymnProvider.loadHymns(),
          color: Theme.of(context).primaryColor,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: hymns.length,
            itemBuilder: (context, index) {
              final hymn = hymns[index];
              return HymnListTile(
                hymn: hymn,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/hymn-detail',
                    arguments: hymn,
                  ).then((_) {
                    // Refresh favorite status when returning
                    if (mounted) {
                      setState(() {});
                    }
                  });
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSearchResults() {
    return Consumer<HymnProvider>(
      builder: (context, hymnProvider, child) {
        if (_searchResults.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No results found for "${_searchController.text}"',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try searching with different keywords',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                        _searchResults.clear();
                        _isSearching = false;
                      });
                      _searchFocusNode.requestFocus();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Clear Search'),
                  ),
                ],
              ),
            ),
          );
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              color: Colors.grey[100],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Found ${_searchResults.length} result${_searchResults.length > 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                        _searchResults.clear();
                        _isSearching = false;
                      });
                    },
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final hymn = _searchResults[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/hymn-detail',
                          arguments: hymn,
                        ).then((_) {
                          // Refresh when returning
                          if (mounted && _searchController.text.isNotEmpty) {
                            _performLocalSearch(_searchController.text);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            // Number indicator
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: hymn.hymnBook == 'SSS'
                                    ? Theme.of(context).primaryColor
                                    : Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  hymn.number.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            
                            // Content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hymn.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: hymn.hymnBook == 'SSS'
                                              ? Theme.of(context).primaryColor.withOpacity(0.1)
                                              : Colors.green.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          hymn.hymnBook == 'SSS'
                                              ? 'SS&S'
                                              : 'LW',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: hymn.hymnBook == 'SSS'
                                                ? Theme.of(context).primaryColor
                                                : Colors.green,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      if (hymn.hymnBook == 'LW' && hymn.titleHausa.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            hymn.titleHausa,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                              fontStyle: FontStyle.italic,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            
                            // Favorite indicator
                            if (hymn.isFavorite)
                              const Icon(
                                Icons.favorite,
                                color: Colors.red,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _performLocalSearch(String query) {
    final hymnProvider = Provider.of<HymnProvider>(context, listen: false);
    
    // Search in current tab first
    final currentBook = _tabController.index == 0 ? 'SSS' : 'LW';
    List<Hymn> results = hymnProvider.searchHymns(query, hymnBook: currentBook);
    
    // If no results, search in the other book
    if (results.isEmpty) {
      results = hymnProvider.searchHymns(
        query, 
        hymnBook: currentBook == 'SSS' ? 'LW' : 'SSS'
      );
    }
    
    // If still no results, search in both books
    if (results.isEmpty) {
      results = hymnProvider.searchHymns(query);
    }
    
    setState(() {
      _searchResults = results;
      _isSearching = true;
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }
}