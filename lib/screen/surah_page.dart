import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran_app/Api/model_class.dart';
import 'package:quran_app/Api/surah_api.dart';
import 'package:quran_app/Widget/audio_player_sheet.dart';
import 'package:quran_app/Widget/surah_tile_widget.dart';

class QuranHomeScreen extends StatefulWidget {
  static const String routeName = '/quran-home';

  const QuranHomeScreen({super.key});

  @override
  State<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends State<QuranHomeScreen> {
  static const Color bgColor = Color(0xFF0D1E19);
  static const Color cardBg = Color(0xFF132822);
  static const Color primaryGold = Color(0xFFE5B863);
  static const Color textMuted = Color(0xFFA3B3AC);

  late Future<List<Reciter>> _surahsFuture;

  final TextEditingController _searchController = TextEditingController();
  List<Reciter> _allSurahs = [];
  List<Reciter> _filteredSurahs = [];

  @override
  void initState() {
    super.initState();
    _surahsFuture = SurahApi().fetch();
  }

  void _filterSurahs(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredSurahs = _allSurahs;
      } else {
        _filteredSurahs = _allSurahs.where((surah) {
          final englishName = surah.name.toLowerCase();
          final arabicName = surah.nameArabic;
          final surahNumber = surah.id.toString();
          final input = query.toLowerCase().trim();

          return englishName.contains(input) ||
              arabicName.contains(input) ||
              surahNumber == input;
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 50.h,
        backgroundColor: primaryGold,
        title: Text(
          'Back to previous page',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20.sp,
            fontWeight: .bold,
          ),
        ),
      ),
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),

              Text(
                'Assalamu Alaikum',
                style: TextStyle(color: textMuted, fontSize: 14.sp),
              ),
              SizedBox(height: 2.h),
              Text(
                'Quran',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16.h),

              TextField(
                controller: _searchController,
                onChanged: _filterSurahs,
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                decoration: InputDecoration(
                  hintText: 'Search surah by name or number...',
                  hintStyle: TextStyle(color: textMuted, fontSize: 14.sp),
                  prefixIcon: Icon(Icons.search, color: textMuted, size: 20.sp),

                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: textMuted,
                            size: 18.sp,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _filterSurahs('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: cardBg,
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'All Surahs',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${_filteredSurahs.length} surahs',
                    style: TextStyle(color: textMuted, fontSize: 12.sp),
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              Expanded(
                child: FutureBuilder<List<Reciter>>(
                  future: _surahsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: primaryGold),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text(
                          'No Surahs found',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    if (_allSurahs.isEmpty) {
                      _allSurahs = snapshot.data!;
                      _filteredSurahs = _allSurahs;
                    }

                    if (_filteredSurahs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No matching Surah found',
                          style: TextStyle(color: textMuted),
                        ),
                      );
                    }

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: _filteredSurahs.length,
                      itemBuilder: (context, index) {
                        final item = _filteredSurahs[index];

                        return SurahTileWidget(
                          item: item,
                          index: index,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SurahAudioPlayerPage(surahNumber: item.id),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
