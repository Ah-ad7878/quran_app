import 'package:quran_app/Api/model_class.dart';
import 'package:quran_app/Api/service_class.dart';

class SurahAudioService extends ServiceClass<Reciter> {
  @override
  String get apiUrl => 'api/quran/audio';

  @override
  Reciter parse(dynamic data) {
    if (data is Map<String, dynamic>) {
      final surahMap = data['surah'] as Map<String, dynamic>? ?? {};
      final recitersList = data['reciters'] as List? ?? [];

      String mp3Url = '';
      if (recitersList.isNotEmpty) {
        final firstReciter = recitersList.first as Map<String, dynamic>;
        mp3Url = firstReciter['full_surah_audio'] ?? '';
      }

      return Reciter(
        id: surahMap['number'] ?? 0,
        name: surahMap['name_english'] ?? '',
        nameArabic: surahMap['name_arabic'] ?? '',
        style: '${surahMap['verses_count'] ?? 0} verses',
        audioUrl: mp3Url,
      );
    }

    return Reciter(id: 0, name: '', nameArabic: '', style: '', audioUrl: '');
  }
}