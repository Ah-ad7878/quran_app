import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran_app/Api/model_class.dart';
import 'package:quran_app/Api/surah_audio%20service.dart';

class AudioPlayerSheet extends StatefulWidget {
  final int surahNumber;

  const AudioPlayerSheet({super.key, required this.surahNumber});

  static void show(BuildContext context, int surahNumber) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF132822),
      isScrollControlled: true,
      useRootNavigator: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => AudioPlayerSheet(surahNumber: surahNumber),
    );
  }

  @override
  State<AudioPlayerSheet> createState() => _AudioPlayerSheetState();
}

class _AudioPlayerSheetState extends State<AudioPlayerSheet> {
  late AudioPlayer _audioPlayer;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  bool _isPlaying = false;
  bool _isLoading = true;
  Reciter? _reciterData;
  String _errorMessage = '';

  static const Color primaryGold = Color(0xFFE5B863);
  static const Color textMuted = Color(0xFFA3B3AC);

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;

          if (state.processingState == ProcessingState.loading ||
              state.processingState == ProcessingState.buffering) {
            _isLoading = true;
          } else {
            _isLoading = false;
          }

          // Audio Finish State Reset
          if (state.processingState == ProcessingState.completed) {
            _isPlaying = false;
            _audioPlayer.seek(Duration.zero);
            _audioPlayer.pause();
          }
        });
      }
    });

    _initAndFetch();
  }

  Future<void> _initAndFetch() async {
    try {
      debugPrint('Fetching Audio API for Surah: ${widget.surahNumber}');

      final Reciter data = await SurahAudioService().fetch(
        endPoint: '${widget.surahNumber}',
      );

      _reciterData = data;
      final String targetAudioUrl = data.audioUrl;

      if (mounted) setState(() {});

      if (targetAudioUrl.isNotEmpty) {
        await _audioPlayer.setUrl(targetAudioUrl);
        await _audioPlayer.play();
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage =
                'Audio URL not found for Surah ${widget.surahNumber}';
          });
        }
      }
    } catch (e) {
      debugPrint('Audio Error: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load audio: $e';
        });
      }
    }
  }

  void _rewind10() async {
    final pos = _audioPlayer.position - const Duration(seconds: 10);
    await _audioPlayer.seek(pos < Duration.zero ? Duration.zero : pos);
  }

  void _forward10() async {
    final total = _audioPlayer.duration ?? Duration.zero;
    final pos = _audioPlayer.position + const Duration(seconds: 10);
    await _audioPlayer.seek(pos > total ? total : pos);
  }

  void _togglePlayPause() {
    if (_audioPlayer.playing) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play();
    }
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: textMuted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 20.h),

          Text(
            _reciterData?.name.isNotEmpty == true
                ? _reciterData!.name
                : 'Surah ${widget.surahNumber}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (_reciterData?.nameArabic.isNotEmpty == true) ...[
            SizedBox(height: 4.h),
            Text(
              _reciterData!.nameArabic,
              style: TextStyle(
                color: primaryGold,
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          SizedBox(height: 24.h),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(color: primaryGold),
            )
          else if (_errorMessage.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(12.0.r),
              child: Text(
                _errorMessage,
                style: TextStyle(color: Colors.redAccent, fontSize: 13.sp),
                textAlign: TextAlign.center,
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _rewind10,
                  iconSize: 36.sp,
                  icon: const Icon(Icons.replay_10_rounded, color: primaryGold),
                ),
                SizedBox(width: 20.w),
                GestureDetector(
                  onTap: _togglePlayPause,
                  child: CircleAvatar(
                    radius: 32.r,
                    backgroundColor: primaryGold,
                    child: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.black,
                      size: 40.sp,
                    ),
                  ),
                ),
                SizedBox(width: 20.w),
                IconButton(
                  onPressed: _forward10,
                  iconSize: 36.sp,
                  icon: const Icon(
                    Icons.forward_10_rounded,
                    color: primaryGold,
                  ),
                ),
              ],
            ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
