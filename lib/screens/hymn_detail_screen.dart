import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/hymn_model.dart';
import '../providers/favorites_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/cross_reference_button.dart';
import '../widgets/font_size_controls.dart';
import '../database/database_helper.dart';

class HymnDetailScreen extends StatefulWidget {
  final Hymn hymn;
  
  const HymnDetailScreen({super.key, required this.hymn});

  @override
  State<HymnDetailScreen> createState() => _HymnDetailScreenState();
}

class _HymnDetailScreenState extends State<HymnDetailScreen> {
  bool _isFavorite = false;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.hymn.isFavorite;
    
    // Enable wakelock for service mode
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = Provider.of<SettingsProvider>(context, listen: false);
      if (settings.serviceMode) {
        WakelockPlus.enable();
      }
    });
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final favorites = Provider.of<FavoritesProvider>(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('${widget.hymn.hymnBook} ${widget.hymn.number}'),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
            onPressed: () async {
              await _dbHelper.toggleFavorite('hymn', widget.hymn.id);
              setState(() {
                _isFavorite = !_isFavorite;
              });
              favorites.refreshFavorites();
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              Share.share(
                '${widget.hymn.title}\n\n${widget.hymn.content}\n\n'
                'Shared from SkyVerse App',
              );
            },
          ),
        ],
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity! > 0) {
            // Swipe right - previous hymn
            _navigateToAdjacentHymn(-1);
          } else if (details.primaryVelocity! < 0) {
            // Swipe left - next hymn
            _navigateToAdjacentHymn(1);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                widget.hymn.title,
                style: TextStyle(
                  fontSize: 24 + settings.fontSizeOffset,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Playfair',
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Composer/Meter if available
              if (widget.hymn.composer != null || widget.hymn.meter != null)
                Text(
                  '${widget.hymn.composer ?? ''} ${widget.hymn.meter ?? ''}'.trim(),
                  style: TextStyle(
                    fontSize: 14 + settings.fontSizeOffset * 0.5,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              
              const SizedBox(height: 24),
              
              // Lyrics
              Text(
                widget.hymn.content,
                style: TextStyle(
                  fontSize: 16 + settings.fontSizeOffset,
                  height: 1.6,
                  fontFamily: 'OpenSans',
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Cross reference
              if (widget.hymn.crossReferenceId != null)
                CrossReferenceButton(
                  hymnBook: widget.hymn.crossReferenceBook!,
                  hymnNumber: widget.hymn.crossReferenceNumber!,
                  onTap: () {
                    // Navigate to cross-referenced hymn
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HymnDetailScreen(
                          hymn: Hymn(
                            id: widget.hymn.crossReferenceId!,
                            number: widget.hymn.crossReferenceNumber!,
                            title: widget.hymn.crossReferenceBook == 'SSS'
                                ? 'What a Friend We Have in Jesus'
                                : 'Yesu Abokinmu na Kusa',
                            titleHausa: '',
                            content: '',
                            contentHausa: '',
                            hymnBook: widget.hymn.crossReferenceBook!,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              
              const SizedBox(height: 24),
              
              // Font size controls
              const FontSizeControls(),
              
              const SizedBox(height: 16),
              
              // Offline indicator
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.offline_bolt, color: Colors.green, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Offline Mode Enabled',
                      style: TextStyle(color: Colors.green),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToAdjacentHymn(int direction) {
    // Implement navigation to next/previous hymn
    // This would require accessing the hymn list from provider
  }
}