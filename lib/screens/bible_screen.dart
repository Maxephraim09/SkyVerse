import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bible_provider.dart';
import '../models/bible_verse_model.dart';
import '../providers/settings_provider.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  String _selectedBook = 'Genesis';
  int _selectedChapter = 1;
  List<int> _chapters = [];
  bool _chaptersLoading = true;

  @override
  void initState() {
    super.initState();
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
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
