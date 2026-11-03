import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran_app/Api/surah_audio%20service.dart';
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
  late VideoPlayerController _videoController;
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

    _videoController = VideoPlayerController.asset('assets/videos/video.mp4')
      ..setLooping(true)
      ..setVolume(0.0);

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

          if (state.processingState == ProcessingState.completed) {
            _isPlaying = false;
            _audioPlayer.seek(Duration.zero);
            _audioPlayer.pause();
            _videoController.pause();
          }
        });
      }
    });

    _initAndFetch();
  }

  Future<void> _initAndFetch() async {
    try {
      await _videoController.initialize();

      final Reciter data = await SurahAudioService().fetch(
        endPoint: '${widget.surahNumber}',
      );

      _reciterData = data;
      final String targetAudioUrl = data.audioUrl;

      if (mounted) setState(() {});

      if (targetAudioUrl.isNotEmpty) {
        await _audioPlayer.setUrl(targetAudioUrl);
        await _audioPlayer.play();
        _videoController.play();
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
      debugPrint('Error: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load player: $e';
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
      _videoController.pause();
    } else {
      _audioPlayer.play();
      _videoController.play();
    }
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _videoController.dispose();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_videoController.value.isInitialized)
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController.value.size.width,
                  height: _videoController.value.size.height,
                  child: VideoPlayer(_videoController),
                ),
              ),
            ),

          Container(color: Colors.black.withValues(alpha: 0.5)),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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

                 
                  if (_isLoading)
                    const CircularProgressIndicator(color: primaryGold)
                  else if (_errorMessage.isNotEmpty)
                    Text(
                      _errorMessage,
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 14.sp,
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.only(bottom: 30.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: _rewind10,
                            iconSize: 40.sp,
                            icon: const Icon(
                              Icons.replay_10_rounded,
                              color: primaryGold,
                            ),
                          ),
                          SizedBox(width: 24.w),
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: CircleAvatar(
                              radius: 36.r,
                              backgroundColor: primaryGold,
                              child: Icon(
                                _isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.black,
                                size: 44.sp,
                              ),
                            ),
                          ),
                          SizedBox(width: 24.w),
                          IconButton(
                            onPressed: _forward10,
                            iconSize: 40.sp,
                            icon: const Icon(
                              Icons.forward_10_rounded,
                              color: primaryGold,
                            ),
                          ),
                        ],
                      ),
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
