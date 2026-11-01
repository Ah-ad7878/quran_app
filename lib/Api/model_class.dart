class Reciter {
  final int id;
  final String name;
  final String nameArabic;
  final String style;
  final String audioUrl;

  Reciter({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.style,
    required this.audioUrl,
  });

  factory Reciter.fromMap(Map<String, dynamic> m) {
    return Reciter(
      id: m['number'] ?? m['id'] ?? 0,
      name: m['name_english'] ?? m['name'] ?? '',
      nameArabic: m['name_arabic'] ?? '',
      style: m['style'] ??
          '${m['revelation_place'] ?? ''} · ${m['verses_count'] ?? 0} ayahs',
      audioUrl: m['full_surah_audio'] ?? m['audio_url'] ?? '',
    );
  }
}