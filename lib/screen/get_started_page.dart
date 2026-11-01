import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/screen/surah_page.dart';

class GetStartedPage extends StatelessWidget {
  static const String routeName = '/';
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D1E19),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
        child: Column(
          children: [
            SizedBox.shrink(),
            Center(
              child: Container(
                width: 200.w,
                height: 200.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Color(0xFFE5B863).withValues(alpha: 0.3),
                    width: 1.5.w,
                  ),
                ),
                alignment: .center,
                child: Container(
                  width: 150.w,
                  height: 150.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF132822),
                    border: Border.all(
                      color: Color(0xFFE5B863).withValues(alpha: 0.5),
                      width: 1.w,
                    ),
                  ),
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 60.sp,
                    color: Color(0xFFE5B863),
                  ),
                ),
              ),
            ),

            SizedBox(height: 20.h),
            Text(
              'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              style: TextStyle(
                fontSize: 30.sp,
                color: Color(0xFFE5B863),
                fontWeight: .bold,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              'Recite the Quran, \n     every day',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26.sp,
                fontWeight: .bold,
                height: 1.2,
              ),
            ),

            SizedBox(height: 12.h),

            // Description Text
            Text(
              'Read with clear Arabic text, listen to\nbeautiful recitations, and pick up right\nwhere you left off.',
              style: TextStyle(
                color: Colors.white30,
                fontSize: 14.sp,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 23.h),
            SizedBox(
              height: 57.h,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, QuranHomeScreen.routeName);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFE5B863),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26.r),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Get Started',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.black,
                      size: 20.sp,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
