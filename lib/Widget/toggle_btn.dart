import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SurahPlayerControls extends StatelessWidget {
  final bool isPlaying;
  final bool isLoading;
  final Color primaryGold;
  final VoidCallback onPlayPause;
  final VoidCallback onRewind;
  final VoidCallback onForward;

  const SurahPlayerControls({
    super.key,
    required this.isPlaying,
    required this.isLoading,
    required this.primaryGold,
    required this.onPlayPause,
    required this.onRewind,
    required this.onForward,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: onRewind,
          iconSize: 40.sp,
          icon: Icon(Icons.replay_10_rounded, color: primaryGold),
        ),
        SizedBox(width: 24.w),
        isLoading
            ? CircularProgressIndicator(color: primaryGold)
            : GestureDetector(
                onTap: onPlayPause,
                child: CircleAvatar(
                  radius: 36.r,
                  backgroundColor: primaryGold,
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.black,
                    size: 44.sp,
                  ),
                ),
              ),
        SizedBox(width: 24.w),
        IconButton(
          onPressed: onForward,
          iconSize: 40.sp,
          icon: Icon(Icons.forward_10_rounded, color: primaryGold),
        ),
      ],
    );
  }
}
