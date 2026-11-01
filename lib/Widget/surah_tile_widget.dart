import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran_app/Api/model_class.dart';

class SurahTileWidget extends StatelessWidget {
  final Reciter item;
  final int index;
  final VoidCallback onTap;

  const SurahTileWidget({
    super.key,
    required this.item,
    required this.index,
    required this.onTap,
  });

  static const Color cardBg = Color(0xFF132822);
  static const Color primaryGold = Color(0xFFE5B863);
  static const Color textMuted = Color(0xFFA3B3AC);

  @override
  Widget build(BuildContext context) {
    final int displayId = item.id > 0 ? item.id : index + 1;

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: cardBg,
        borderRadius: BorderRadius.circular(12.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            debugPrint('Tile Pressed for Surah: $displayId'); 
            onTap();
          },
          splashColor: primaryGold.withValues(alpha: 0.2),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            child: Row(
              children: [
                
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: textMuted.withValues(alpha: 0.3),
                      width: 1.w,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$displayId',
                    style: TextStyle(
                      color: primaryGold,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name.isNotEmpty ? item.name : 'Surah $displayId',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (item.style.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        Text(
                          item.style,
                          style: TextStyle(color: textMuted, fontSize: 12.sp),
                        ),
                      ],
                    ],
                  ),
                ),

                // Arabic Name
                Text(
                  item.nameArabic,
                  style: TextStyle(
                    color: primaryGold,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
