import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
<<<<<<< HEAD
import '../providers/bible_provider.dart';
import '../models/bible_verse_model.dart';
=======
import '../database/database_helper.dart';
import '../models/bible_verse_model.dart';
import '../widgets/verse_display.dart';
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
import '../providers/settings_provider.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
<<<<<<< HEAD
  String _selectedBook = 'Genesis';
  int _selectedChapter = 1;
  List<int> _chapters = [];
  bool _chaptersLoading = true;
=======
  final DatabaseHelper _dbHelper = DatabaseHelper();
  String _selectedBook = 'Genesis';
  int _selectedChapter = 1;
  int _maxChapters = 50;
  List<BibleVerse> _verses = [];
  bool _isLoading = false;

  final List<String> _books = [
    'Genesis', 'Exodus', 'Leviticus', 'Numbers', 'Deuteronomy',
    'Joshua', 'Judges', 'Ruth', '1 Samuel', '2 Samuel',
    '1 Kings', '2 Kings', '1 Chronicles', '2 Chronicles', 'Ezra',
    'Nehemiah', 'Esther', 'Job', 'Psalms', 'Proverbs',
    'Ecclesiastes', 'Song of Solomon', 'Isaiah', 'Jeremiah', 'Lamentations',
    'Ezekiel', 'Daniel', 'Hosea', 'Joel', 'Amos',
    'Obadiah', 'Jonah', 'Micah', 'Nahum', 'Habakkuk',
    'Zephaniah', 'Haggai', 'Zechariah', 'Malachi',
    'Matthew', 'Mark', 'Luke', 'John', 'Acts',
    'Romans', '1 Corinthians', '2 Corinthians', 'Galatians',
    'Ephesians', 'Philippians', 'Colossians', '1 Thessalonians',
    '2 Thessalonians', '1 Timothy', '2 Timothy', 'Titus',
    'Philemon', 'Hebrews', 'James', '1 Peter', '2 Peter',
    '1 John', '2 John', '3 John', 'Jude', 'Revelation'
  ];

  final Map<String, int> _chapterCounts = {
    'Genesis': 50, 'Exodus': 40, 'Leviticus': 27, 'Numbers': 36,
    'Deuteronomy': 34, 'Joshua': 24, 'Judges': 21, 'Ruth': 4,
    '1 Samuel': 31, '2 Samuel': 24, '1 Kings': 22, '2 Kings': 25,
    '1 Chronicles': 29, '2 Chronicles': 36, 'Ezra': 10, 'Nehemiah': 13,
    'Esther': 10, 'Job': 42, 'Psalms': 150, 'Proverbs': 31,
    'Ecclesiastes': 12, 'Song of Solomon': 8, 'Isaiah': 66, 'Jeremiah': 52,
    'Lamentations': 5, 'Ezekiel': 48, 'Daniel': 12, 'Hosea': 14,
    'Joel': 3, 'Amos': 9, 'Obadiah': 1, 'Jonah': 4,
    'Micah': 7, 'Nahum': 3, 'Habakkuk': 3, 'Zephaniah': 3,
    'Haggai': 2, 'Zechariah': 14, 'Malachi': 4,
    'Matthew': 28, 'Mark': 16, 'Luke': 24, 'John': 21,
    'Acts': 28, 'Romans': 16, '1 Corinthians': 16, '2 Corinthians': 13,
    'Galatians': 6, 'Ephesians': 6, 'Philippians': 4, 'Colossians': 4,
    '1 Thessalonians': 5, '2 Thessalonians': 3, '1 Timothy': 6, '2 Timothy': 4,
    'Titus': 3, 'Philemon': 1, 'Hebrews': 13, 'James': 5,
    '1 Peter': 5, '2 Peter': 3, '1 John': 5, '2 John': 1,
    '3 John': 1, 'Jude': 1, 'Revelation': 22
  };
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076

  @override
  void initState() {
    super.initState();
<<<<<<< HEAD
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final provider = Provider.of<BibleProvider>(context, listen: false);

    // Load initial verses
    await provider.loadVerses(_selectedBook, _selectedChapter);

    // Load chapters for the selected book
    await _updateChapters();
  }

  Future<void> _updateChapters() async {
    final provider = Provider.of<BibleProvider>(context, listen: false);
    final chapters = await provider.getChaptersForBook(_selectedBook);

    if (!mounted) return;

    setState(() {
      _chapters = chapters;
      _chaptersLoading = false;
      // Reset chapter to 1 if it doesn't exist in new book
      if (!_chapters.contains(_selectedChapter)) {
        _selectedChapter = _chapters.isNotEmpty ? _chapters.first : 1;
      }
    });
  }

  void _onBookChanged(String? newBook) async {
    if (newBook != null && newBook != _selectedBook) {
      setState(() {
        _selectedBook = newBook;
        _selectedChapter = 1;
        _chaptersLoading = true;
      });

      await _updateChapters();
      if (!mounted) return;

      final provider = Provider.of<BibleProvider>(context, listen: false);
      await provider.loadVerses(_selectedBook, _selectedChapter);
    }
  }

  void _onChapterChanged(int? newChapter) async {
    if (newChapter != null && newChapter != _selectedChapter) {
      setState(() {
        _selectedChapter = newChapter;
      });

      final provider = Provider.of<BibleProvider>(context, listen: false);
      await provider.loadVerses(_selectedBook, _selectedChapter);
=======
    _loadVerses();
  }

  Future<void> _loadVerses() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final verses = await _dbHelper.getBibleVerses(
        _selectedBook,
        _selectedChapter,
      );
      setState(() {
        _verses = verses;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading verses: $e')),
      );
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
<<<<<<< HEAD
        title: Text(
          '${BibleProvider.bookDisplayNames[_selectedBook] ?? _selectedBook} ${_selectedChapter}',
        ),
        elevation: 0,
      ),
      body: Consumer<BibleProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // Book and Chapter Selector
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey.withOpacity(0.1),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('English'),
                            selected: settings.bibleLanguage == 'english',
                            onSelected: (selected) {
                              if (selected) {
                                settings.setBibleLanguage('english');
                                provider.loadVerses(
                                    _selectedBook, _selectedChapter);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Hausa'),
                            selected: settings.bibleLanguage == 'hausa',
                            onSelected: (selected) {
                              if (selected) {
                                settings.setBibleLanguage('hausa');
                                provider.loadVerses(
                                    _selectedBook, _selectedChapter);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Book selector
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: _selectedBook,
                      decoration: InputDecoration(
                        labelText: 'Select Book of the Bible',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      items: BibleProvider.nabreBooks.map((book) {
                        final displayName =
                            BibleProvider.bookDisplayNames[book] ?? book;
                        return DropdownMenuItem(
                          value: book,
                          child: Text(displayName),
                        );
                      }).toList(),
                      onChanged: _onBookChanged,
                    ),

                    // Chapter selector
                    if (_chaptersLoading)
                      const SizedBox(
                        height: 48,
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else if (_chapters.isNotEmpty)
                      DropdownButtonFormField<int>(
                        isExpanded: true,
                        value: _selectedChapter,
                        decoration: InputDecoration(
                          labelText:
                              'Select Chapter (${_chapters.length} chapters)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                        ),
                        items: _chapters.map((chapter) {
                          return DropdownMenuItem(
                            value: chapter,
                            child: Text('Chapter $chapter'),
                          );
                        }).toList(),
                        onChanged: _onChapterChanged,
                      ),
                  ],
                ),
              ),

              // Verses Display
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : provider.currentVerses.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('No verses found for this chapter'),
                                if (settings.bibleLanguage == 'hausa') ...[
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Hausa Bible is not yet available. Showing English fallback when possible.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            itemCount: provider.currentVerses.length,
                            itemBuilder: (context, index) {
                              final verse = provider.currentVerses[index];
                              return _buildVerseCard(
                                verse,
                                settings.fontSizeOffset,
                                provider,
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildVerseCard(
    BibleVerse verse,
    double fontSizeOffset,
    BibleProvider provider,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Verse reference header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${BibleProvider.bookDisplayNames[verse.book] ?? verse.book} ${verse.chapter}:${verse.verse}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Text('Copy'),
                      onTap: () {
                        // TODO: Implement copy functionality
                      },
                    ),
                    PopupMenuItem(
                      child: const Text('Share'),
                      onTap: () {
                        // TODO: Implement share functionality
                      },
                    ),
                    PopupMenuItem(
                      child: const Text('Favorite'),
                      onTap: () async {
                        await provider.toggleFavorite(verse.id);
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Verse text
            Text(
              verse.text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 16 + fontSizeOffset,
                    height: 1.6,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
=======
        title: const Text('Bible'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {
              // Navigate to bookmarks
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Book and Chapter Selector
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedBook,
                    decoration: InputDecoration(
                      labelText: 'Select Book',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: _books.map((book) {
                      return DropdownMenuItem(
                        value: book,
                        child: Text(book),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedBook = value;
                          _maxChapters = _chapterCounts[value] ?? 50;
                          _selectedChapter = 1;
                        });
                        _loadVerses();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedChapter,
                    decoration: InputDecoration(
                      labelText: 'Chapter',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: List.generate(_maxChapters, (index) {
                      return DropdownMenuItem(
                        value: index + 1,
                        child: Text('Chapter ${index + 1}'),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedChapter = value;
                        });
                        _loadVerses();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          // Verses Display
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _verses.isEmpty
                    ? const Center(
                        child: Text('No verses found'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _verses.length,
                        itemBuilder: (context, index) {
                          final verse = _verses[index];
                          return VerseDisplay(
                            verse: verse,
                            fontSize: 16 + settings.fontSizeOffset,
                            onTap: () {
                              _showVerseOptions(verse);
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _showVerseOptions(BibleVerse verse) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('Copy Verse'),
                onTap: () {
                  // Copy to clipboard
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Share Verse'),
                onTap: () {
                  // Share verse
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.bookmark_border),
                title: const Text('Bookmark'),
                onTap: () {
                  // Add to bookmarks
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
