import 'package:flutter/material.dart';
import '../models/hymn_model.dart';

class HymnListTile extends StatelessWidget {
  final Hymn hymn;
  final VoidCallback onTap;

  const HymnListTile({
    super.key,
    required this.hymn,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              hymn.number.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        title: Text(
          hymn.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: hymn.hymnBook == 'LW' && hymn.titleHausa.isNotEmpty
            ? Text(
                hymn.titleHausa,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              )
            : null,
        trailing: hymn.isFavorite
            ? const Icon(Icons.favorite, color: Colors.red, size: 20)
            : null,
        onTap: onTap,
      ),
    );
  }
}