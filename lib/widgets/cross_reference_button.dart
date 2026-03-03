import 'package:flutter/material.dart';

class CrossReferenceButton extends StatelessWidget {
  final String hymnBook;
  final int hymnNumber;
  final VoidCallback onTap;

  const CrossReferenceButton({
    super.key,
    required this.hymnBook,
    required this.hymnNumber,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue),
      ),
      child: ListTile(
        leading: const Icon(
          Icons.swap_horiz,
          color: Colors.blue,
        ),
        title: Text(
          'Also found in: ${hymnBook == 'SSS' ? 'Sacred Songs & Solos' : 'Litafin Wakoki'} $hymnNumber',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: const Text('Tap to switch'),
        trailing: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          child: Text(
            hymnBook == 'SSS' ? 'Open SS&S' : 'Open LW',
          ),
        ),
      ),
    );
  }
}