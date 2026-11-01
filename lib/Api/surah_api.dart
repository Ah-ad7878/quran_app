import 'package:quran_app/Api/model_class.dart';
import 'package:quran_app/Api/service_class.dart';

class SurahApi extends ServiceClass<List<Reciter>> {
  @override
  String get apiUrl => 'api/quran/surahs';

  @override
  List<Reciter> parse(dynamic data) {
    List<dynamic> list = [];
    if (data is Map<String, dynamic> && data.containsKey('surahs')) {
      list = data['surahs'] as List;
    } else if (data is List) {
      list = data;
    }

    return list.map((e) => Reciter.fromMap(e as Map<String, dynamic>)).toList();
  }
}