import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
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

  @override
  void initState() {
    super.initState();
    _surahsFuture = SurahApi().fetch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Color(0xFFE5B863),
        title: Text(
          'Back to Prevoius page',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16.sp,
            fontWeight: .bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),

              Text(
                'Assalamu Alaikum',
                style: TextStyle(
                  color: textMuted,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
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
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                decoration: InputDecoration(
                  hintText: 'Search surah',
                  hintStyle: TextStyle(color: textMuted, fontSize: 14.sp),
                  prefixIcon: Icon(Icons.search, color: textMuted, size: 20.sp),
                  filled: true,
                  fillColor: cardBg,
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 20.h),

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
                    '114 surahs',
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

                    final items = snapshot.data!;

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final surahId = item.id > 0 ? item.id : index + 1;

                        return SurahTileWidget(
                          item: item,
                          index: index,
                          onTap: () {
                            AudioPlayerSheet.show(context, surahId);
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
