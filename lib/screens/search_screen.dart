import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database_helper.dart';
import '../models/hymn_model.dart';
import '../models/bible_verse_model.dart';
<<<<<<< HEAD
import '../providers/settings_provider.dart';
import '../screens/hymn_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;

=======
import '../providers/hymn_provider.dart';
import '../screens/hymn_detail_screen.dart';
import '../widgets/loading_shimmer.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;
  
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();
<<<<<<< HEAD

=======
  
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
  List<Hymn> _hymnResults = [];
  List<BibleVerse> _bibleResults = [];
  bool _isSearching = false;
  String _selectedFilter = 'All'; // All, Hymns, Bible

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _performSearch(widget.initialQuery!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: Colors.grey[300],
            height: 1,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              autofocus: widget.initialQuery == null,
              decoration: InputDecoration(
                hintText: 'Search hymns, Bible verses...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _hymnResults.clear();
                            _bibleResults.clear();
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              onChanged: (value) {
                if (value.length > 2) {
                  _performSearch(value);
                } else {
                  setState(() {
                    _hymnResults.clear();
                    _bibleResults.clear();
                  });
                }
              },
              onSubmitted: _performSearch,
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedFilter == 'All',
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = 'All';
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Hymns'),
                    selected: _selectedFilter == 'Hymns',
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = 'Hymns';
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Bible'),
                    selected: _selectedFilter == 'Bible',
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = 'Bible';
                      });
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Search Results
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _buildResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_hymnResults.isEmpty && _bibleResults.isEmpty) {
      if (_searchController.text.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'Start typing to search',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Search hymns by number, title, or lyrics',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        );
      } else {
        return Center(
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
                'Try different keywords',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hymn Results
        if (_selectedFilter != 'Bible' && _hymnResults.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Hymns (${_hymnResults.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ..._hymnResults.map((hymn) => _buildHymnResultTile(hymn)),
          const SizedBox(height: 16),
        ],

        // Bible Results
        if (_selectedFilter != 'Hymns' && _bibleResults.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Bible (${_bibleResults.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ..._bibleResults.map((verse) => _buildBibleResultTile(verse)),
        ],
      ],
    );
  }

  Widget _buildHymnResultTile(Hymn hymn) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: hymn.hymnBook == 'SSS'
              ? Theme.of(context).primaryColor
              : Colors.green,
          radius: 24,
          child: Text(
            hymn.number.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          hymn.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              hymn.hymnBook == 'SSS'
                  ? 'Sacred Songs & Solos'
                  : 'Litafin Wakoki',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            if (hymn.hymnBook == 'LW' && hymn.titleHausa.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                hymn.titleHausa,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
        trailing: hymn.isFavorite
            ? const Icon(Icons.favorite, color: Colors.red)
            : null,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HymnDetailScreen(hymn: hymn),
            ),
          ).then((_) {
            // Refresh search results when returning
            if (_searchController.text.isNotEmpty) {
              _performSearch(_searchController.text);
            }
          });
        },
      ),
    );
  }

  Widget _buildBibleResultTile(BibleVerse verse) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: Colors.amber[700],
          radius: 24,
          child: Text(
            verse.verse.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        title: Text(
          '${verse.book} ${verse.chapter}:${verse.verse}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          verse.text,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
        trailing: verse.isFavorite
            ? const Icon(Icons.favorite, color: Colors.red)
            : null,
        onTap: () {
          // Navigate to Bible chapter with highlighted verse
          // You can implement this later
        },
      ),
    );
  }

  Future<void> _performSearch(String query) async {
    if (query.length < 3) return;

    setState(() {
      _isSearching = true;
    });

    try {
      final hymnResults = await _dbHelper.searchHymns(query);
<<<<<<< HEAD

      // Get Bible language from settings
      final settings = Provider.of<SettingsProvider>(context, listen: false);
      final bibleLanguage = settings.bibleLanguage;

      final bibleResults =
          await _dbHelper.searchBible(query, language: bibleLanguage);
=======
      final bibleResults = await _dbHelper.searchBible(query);
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076

      setState(() {
        _hymnResults = hymnResults;
        _bibleResults = bibleResults;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
      });
<<<<<<< HEAD

=======
      
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Search error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
<<<<<<< HEAD
}
=======
}
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
