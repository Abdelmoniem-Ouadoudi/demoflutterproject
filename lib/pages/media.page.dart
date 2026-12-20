import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../theme.dart';

const audioUrl = 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
const videoUrl =
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';

class MediaPage extends StatefulWidget {
  const MediaPage({super.key});

  @override
  State<MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<MediaPage> {
  Uint8List? _photo; // the picked photo, kept in memory as bytes
  final _audio = AudioPlayer();
  final _video = VideoPlayerController.networkUrl(Uri.parse(videoUrl));

  @override
  void initState() {
    super.initState();
    // Redraw the Play/Pause button when the audio state changes.
    _audio.onPlayerStateChanged.listen((_) {
      if (mounted) setState(() {});
    });
    // The error (no internet...) is shown by the video builder below.
    _video.initialize().catchError((_) {});
  }

  @override
  void dispose() {
    _audio.dispose();
    _video.dispose();
    super.dispose();
  }

  // Image from the phone's storage (gallery), shown with Image.memory.
  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return; // the user cancelled
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _photo = bytes);
  }

  Future<void> _playPauseAudio() async {
    try {
      switch (_audio.state) {
        case PlayerState.playing:
          await _audio.pause();
        case PlayerState.paused:
          await _audio.resume();
        default:
          await _audio.play(UrlSource(audioUrl));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Cannot play the audio'),
          backgroundColor: Theme.of(context).colorScheme.error));
    }
  }

  // A titled block: the title in the text face, the content full width.
  Widget _section(String title, Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );

  Widget _picture(Widget image) => ClipRRect(
        borderRadius: AppTheme.radius,
        child: SizedBox(width: double.infinity, child: image),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final audioPlaying = _audio.state == PlayerState.playing;
    return Scaffold(
      appBar: AppBar(title: const Text('Media')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          _section(
            'Image asset',
            _picture(Image.asset('assets/tram.jpg',
                height: 220, fit: BoxFit.cover)),
          ),
          _section(
            'Image network',
            _picture(Image.network(
              'https://docs.flutter.dev/assets/images/dash/dash-fainting.gif',
              height: 220,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Container(
                height: 220,
                color: cs.surfaceContainerLow,
                alignment: Alignment.center,
                child: const Text('Cannot load the image'),
              ),
            )),
          ),
          _section(
            'Image from the phone',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_photo != null) ...[
                  _picture(
                      Image.memory(_photo!, height: 220, fit: BoxFit.cover)),
                  const SizedBox(height: 12),
                ],
                FilledButton.tonalIcon(
                  onPressed: _pickPhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(_photo == null ? 'Pick a photo' : 'Change photo'),
                ),
              ],
            ),
          ),
          _section(
            'Audio',
            Row(
              children: [
                IconButton.filled(
                  iconSize: 32,
                  tooltip: audioPlaying ? 'Pause' : 'Play',
                  icon: Icon(audioPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: _playPauseAudio,
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  iconSize: 32,
                  tooltip: 'Stop',
                  icon: const Icon(Icons.stop),
                  onPressed: () => _audio.stop(),
                ),
              ],
            ),
          ),
          _section(
            'Video',
            // Rebuilds only this part when the video changes
            // (loaded, playing, position...).
            ValueListenableBuilder(
              valueListenable: _video,
              builder: (context, v, _) {
                if (v.hasError) {
                  return Text('Cannot load the video',
                      style: TextStyle(color: cs.error));
                }
                if (!v.isInitialized) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _picture(AspectRatio(
                      aspectRatio: v.aspectRatio,
                      child: VideoPlayer(_video),
                    )),
                    const SizedBox(height: 8),
                    VideoProgressIndicator(_video,
                        allowScrubbing: true,
                        colors: VideoProgressColors(
                            playedColor: cs.primary,
                            bufferedColor: cs.surfaceContainerHighest,
                            backgroundColor: cs.surfaceContainer)),
                    const SizedBox(height: 12),
                    IconButton.filled(
                      iconSize: 32,
                      tooltip: v.isPlaying ? 'Pause' : 'Play',
                      icon: Icon(v.isPlaying ? Icons.pause : Icons.play_arrow),
                      onPressed: v.isPlaying ? _video.pause : _video.play,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
