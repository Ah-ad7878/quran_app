import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/screen/get_started_page.dart';
import 'package:quran_app/screen/surah_page.dart';

void main() {
  runApp(NameBar());
}

class NameBar extends StatelessWidget {
  const NameBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(375, 667),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          initialRoute: GetStartedPage.routeName,
          routes: {
            GetStartedPage.routeName: (context) => GetStartedPage(),
            QuranHomeScreen.routeName: (context) => QuranHomeScreen(),
          },
          title: 'Quran App',
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
