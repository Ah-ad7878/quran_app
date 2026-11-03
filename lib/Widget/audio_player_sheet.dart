import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran_app/Api/surah_audio%20service.dart';
import 'package:quran_app/Widget/progress_bar.dart';
import 'package:quran_app/Widget/toggle_btn.dart';
import 'package:video_player/video_player.dart';
import 'package:quran_app/Api/model_class.dart';

class SurahAudioPlayerPage extends StatefulWidget {
  final int surahNumber;

  const SurahAudioPlayerPage({super.key, required this.surahNumber});

  @override
  State<SurahAudioPlayerPage> createState() => _SurahAudioPlayerPageState();
}

class _SurahAudioPlayerPageState extends State<SurahAudioPlayerPage> {
  late AudioPlayer _audioPlayer;
  VideoPlayerController? _videoController;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  bool _isPlaying = false;
  bool _isLoading = true;
  Reciter? _reciterData;
  String _errorMessage = '';

  static const Color primaryGold = Color(0xFFE5B863);

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _setupVideo();
    _initAudioAndFetch();
  }

  Future<void> _setupVideo() async {
    try {
      _videoController = VideoPlayerController.asset('assets/video/video.mp4');
      await _videoController!.initialize();
      await _videoController!.setLooping(true);
      await _videoController!.setVolume(0.0);
      if (mounted) {
        setState(() {});
        _videoController!.play();
      }
    } catch (e) {
      debugPrint("Video Error: $e");
    }
  }

  Future<void> _initAudioAndFetch() async {
    try {
      final Reciter data = await SurahAudioService().fetch(
        endPoint: '${widget.surahNumber}',
      );

      _reciterData = data;
      if (data.audioUrl.isNotEmpty) {
        await _audioPlayer.setUrl(data.audioUrl);

        _playerStateSubscription = _audioPlayer.playerStateStream.listen((
          state,
        ) {
          if (mounted) {
            setState(() {
              _isPlaying = state.playing;
              _isLoading =
                  (state.processingState == ProcessingState.loading ||
                  state.processingState == ProcessingState.buffering);

              // Jab audio completed ho jaye tab reset karein
              if (state.processingState == ProcessingState.completed) {
                _isPlaying = false;
                _audioPlayer.seek(Duration.zero);
                _audioPlayer.pause();
                _videoController?.seekTo(Duration.zero);
                _videoController?.pause();
              }
            });
          }
        });

        await _audioPlayer.play();
        _videoController?.play();
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Audio URL not found';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load audio';
        });
      }
    }
  }

  void _togglePlayPause() {
    if (_audioPlayer.playing) {
      _audioPlayer.pause();
      _videoController?.pause();
    } else {
      _audioPlayer.play();
      _videoController?.play();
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

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _videoController?.dispose();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1E19),
      body: Stack(
        children: [
          // 1. Video Layer
          if (_videoController?.value.isInitialized ?? false)
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController!.value.size.width,
                  height: _videoController!.value.size.height,
                  child: VideoPlayer(_videoController!),
                ),
              ),
            ),

          // 2. Overlay
          Container(color: Colors.black.withValues(alpha: 0.50)),

          // 3. UI Controls
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // App Bar
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        'Now Playing',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  // Surah Title
                  if (_reciterData != null)
                    Column(
                      children: [
                        Text(
                          _reciterData!.name,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          _reciterData!.nameArabic,
                          style: TextStyle(
                            color: primaryGold,
                            fontSize: 28.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                  // Bottom Controls Section
                  Column(
                    children: [
                      if (_errorMessage.isNotEmpty)
                        Text(
                          _errorMessage,
                          style: const TextStyle(color: Colors.redAccent),
                        )
                      else ...[
                        SurahProgressSlider(
                          audioPlayer: _audioPlayer,
                          primaryGold: primaryGold,
                        ),
                        SizedBox(height: 12.h),
                        SurahPlayerControls(
                          isPlaying: _isPlaying,
                          isLoading: _isLoading,
                          primaryGold: primaryGold,
                          onPlayPause: _togglePlayPause,
                          onRewind: _rewind10,
                          onForward: _forward10,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
