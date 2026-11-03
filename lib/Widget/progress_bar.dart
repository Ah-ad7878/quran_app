import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';

class SurahProgressSlider extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final Color primaryGold;

  const SurahProgressSlider({
    super.key,
    required this.audioPlayer,
    required this.primaryGold,
  });

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: audioPlayer.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final total = audioPlayer.duration ?? Duration.zero;

        return Column(
          children: [
            Slider(
              activeColor: primaryGold,
              inactiveColor: Colors.white24,
              min: 0.0,
              max: total.inMilliseconds > 0
                  ? total.inMilliseconds.toDouble()
                  : 1.0,
              value: position.inMilliseconds.toDouble().clamp(
                0.0,
                total.inMilliseconds > 0
                    ? total.inMilliseconds.toDouble()
                    : 1.0,
              ),
              onChanged: (value) {
                audioPlayer.seek(Duration(milliseconds: value.toInt()));
              },
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(position),
                    style: TextStyle(color: Colors.white, fontSize: 12.sp),
                  ),
                  Text(
                    _formatDuration(total),
                    style: TextStyle(color: Colors.white, fontSize: 12.sp),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
