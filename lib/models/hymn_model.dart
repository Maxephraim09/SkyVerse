class Hymn {
  final int id;
  final int number;
  final String title;
  final String titleHausa;
  final String content;
  final String contentHausa;
  final String hymnBook;
  final int? crossReferenceId;
  final String? crossReferenceBook;
  final int? crossReferenceNumber;
  final List<String>? verses;
  final List<String>? chorus;
  final String? meter;
  final String? composer;
  final bool isFavorite;

  Hymn({
    required this.id,
    required this.number,
    required this.title,
    required this.titleHausa,
    required this.content,
    required this.contentHausa,
    required this.hymnBook,
    this.crossReferenceId,
    this.crossReferenceBook,
    this.crossReferenceNumber,
    this.verses,
    this.chorus,
    this.meter,
    this.composer,
    this.isFavorite = false,
  });

  factory Hymn.fromMap(Map<String, dynamic> map) {
    return Hymn(
      id: map['id'],
      number: map['number'],
      title: map['title'],
      titleHausa: map['titleHausa'] ?? '',
      content: map['content'],
      contentHausa: map['contentHausa'] ?? '',
      hymnBook: map['hymnBook'],
      crossReferenceId: map['crossReferenceId'],
      crossReferenceBook: map['crossReferenceBook'],
      crossReferenceNumber: map['crossReferenceNumber'],
      meter: map['meter'],
      composer: map['composer'],
      isFavorite: map['isFavorite'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'title': title,
      'titleHausa': titleHausa,
      'content': content,
      'contentHausa': contentHausa,
      'hymnBook': hymnBook,
      'crossReferenceId': crossReferenceId,
      'crossReferenceBook': crossReferenceBook,
      'crossReferenceNumber': crossReferenceNumber,
      'meter': meter,
      'composer': composer,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }
}