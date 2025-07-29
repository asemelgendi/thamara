// AUDIO FEATURE REMOVED - Entire audio controller commented out
// This file contains all audio-related functionality including:
// - Audio player controls (play, pause, stop)
// - Text-to-speech generation
// - Playback speed controls
// - Audio file management
// - Voice selection functionality

/*
// audio_controller.dart
import 'dart:io';
import 'dart:convert';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:thamra/models/books_model.dart';

class AudioController extends GetxController {
  RxBool isPlaying = false.obs;
  RxDouble progress = 0.0.obs;
  RxString currentTime = "0:00".obs;
  RxString totalTime = "45:30".obs;
  RxDouble playbackSpeed = 1.0.obs;
  Rx<BooksModel?> currentBook = Rx<BooksModel?>(null);
  RxBool isOpen = false.obs;

  final AudioPlayer audioPlayer = AudioPlayer();
  File? downloadedAudioFile;
  RxInt selectedindex = RxInt(0);

  @override
  dispose() {
    audioPlayer.stop();
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    initAudioPlayer();
  }

  void initAudioPlayer() {
    audioPlayer.playerStateStream.listen((state) {
      isPlaying.value = state.playing;
    });
  }

  void togglePlayPause(BooksModel book) async {
    print('This is the downloadedAudioFile: $downloadedAudioFile');
    if (downloadedAudioFile == null) {
      await downloadAndPlayTTS(
          book.content ?? 'No Content', book.title ?? "No Title");
    } else if (audioPlayer.playing) {
      print('Pause');
      audioPlayer.pause();
    }
    // else if(audioPlayer.)
    else {
      if (audioPlayer.position >= (audioPlayer.duration ?? Duration.zero)) {
        await audioPlayer.seek(Duration.zero);
      }
      print('Play');
      await audioPlayer.play();
    }
    isPlaying.value = audioPlayer.playing;
    print('audio player value ${isPlaying.value}');
  }

  void stopAudio() async {
    await audioPlayer.stop();
    isPlaying.value = false;
    progress.value = 0.0;
    currentTime.value = "0.00";
    downloadedAudioFile = null;
  }

  void setPlaybackSpeed(double speed) async {
    playbackSpeed.value = speed;
    await audioPlayer.setSpeed(speed);
    update();
  }

  void updateProgress(double value) {
    progress.value = value;
    // Update current time based on progress
    int totalSeconds = _timeToSeconds(totalTime.value);
    int currentSeconds = (totalSeconds * value).round();
    currentTime.value = _formatTime(currentSeconds);
    update();
  }

  int _timeToSeconds(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  // Using RxInt for better type safety
  RxInt selectedIndex = RxInt(-1);

  RxList<String> audioData = <String>[
    "خيار الصوت 1",
    "خيار الصوت 2",
    "خيار الصوت 3",
  ].obs;

  void onTap(int index) {
    selectedIndex.value = selectedIndex.value == index ? -1 : index;

    update();
  }

  void seekForward() async {
    int totalSeconds = _timeToSeconds(totalTime.value);
    int currentSeconds = _timeToSeconds(currentTime.value);
    int newTime = (currentSeconds + 5).clamp(0, totalSeconds);

    progress.value = newTime / totalSeconds;
    currentTime.value = _formatTime(newTime);
    await audioPlayer.seek(Duration(seconds: newTime));

    update();
  }

  // Move Backward 5 Seconds
  void seekBackward() async {
    int totalSeconds = _timeToSeconds(totalTime.value);
    int currentSeconds = _timeToSeconds(currentTime.value);
    int newTime = (currentSeconds - 5).clamp(0, totalSeconds);

    progress.value = newTime / totalSeconds;
    currentTime.value = _formatTime(newTime);
    await audioPlayer.seek(Duration(seconds: newTime));

    update();
  }

  // Future<void> downloadAndPlayTTS() async {
  //   downloadedAudioFile = await generateTTS(
  //     text: 'Hello, this is a test text-to-speech conversion.',
  //     bookName: 'Thamra',
  //     voiceId: '29vD33N1CtxCmqQRPOHJ',
  //     apiKey: 'sk_3cc1af2846054aa282bdc456ff6f2a5622e7ef3a9f22e21c',
  //   );

  //   if (downloadedAudioFile != null) {
  //     await audioPlayer.setFilePath(downloadedAudioFile!.path);
  //     totalTime.value = _formatTime(audioPlayer.duration?.inSeconds ?? 0);
  //     audioPlayer.play();
  //     isPlaying.value = true;

  //     // Listen to position updates
  //     audioPlayer.positionStream.listen((position) {
  //       int totalSeconds = audioPlayer.duration?.inSeconds ?? 1;
  //       progress.value = position.inSeconds / totalSeconds;
  //       currentTime.value = _formatTime(position.inSeconds);
  //     });

  //     audioPlayer.playerStateStream.listen((state) {
  //       if (state.processingState == ProcessingState.completed) {
  //         isPlaying.value = false;
  //         progress.value = 0.0;
  //         currentTime.value = "0:00";
  //       }
  //     });
  //   }
  // }
  Future<void> downloadAndPlayTTS(
    String content,
    String bookName,
  ) async {
    try {
      String voiceId = '29vD33N1CtxCmqQRPOHJ';
      if (selectedIndex.value == 1) {
        voiceId = 'TX3LPaxmHKxFdv7VOQHJ';
      } else if (selectedIndex.value == 2) {
        voiceId = 'CwhRBWXzGAHq8TQ4Fs17';
      } else if (selectedIndex.value == 3) {
        voiceId = 'CwhRBWXzGAHq8TQ4Fs17';
      }
      downloadedAudioFile = await generateTTS(
        text: content,
        bookName: bookName,
        voiceId: voiceId,
        apiKey: 'sk_fcdc1d2a8054cbcb2a0700f08442fac5047ebc77f7b88015',
      );

      if (downloadedAudioFile != null) {
        await audioPlayer.setFilePath(downloadedAudioFile!.path);
        totalTime.value = _formatTime(audioPlayer.duration?.inSeconds ?? 0);
        //  final duration = audioPlayer.duration ?? Duration.zero;
        //  totalTime.value = _formatTime(duration.inSeconds);
        audioPlayer.play();
        isPlaying.value = true;

        // Listen to position updates
        audioPlayer.positionStream.listen((position) {
          int totalSeconds = audioPlayer.duration?.inSeconds ?? 1;
          progress.value = position.inSeconds / totalSeconds;
          currentTime.value = _formatTime(position.inSeconds);
        });

        audioPlayer.playerStateStream.listen((state) {
          if (state.processingState == ProcessingState.completed) {
            isPlaying.value = false;
            progress.value = 0.0;
            currentTime.value = "0:00";
          }
        });
      }
    } catch (e) {
      print('Error in downloadAndPlayTTS: $e');
      EasyLoading.showError(
        Get.locale?.languageCode == 'ar'
            ? 'حدث خطأ أثناء تشغيل الصوت'
            : 'An error occurred while playing audio',
      );
    }
  }

  Future<File?> generateTTS({
    required String text,
    required String bookName,
    required String voiceId,
    required String apiKey,
  }) async {
    EasyLoading.show(
      status: Get.locale?.languageCode == 'ar'
          ? 'يرجى الانتظار بينما نقوم بإعداد الصوت الخاص بك'
          : 'Please Wait While We Ready Your Audio',
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );

    try {
      print('This button is Pressed');
      final url =
          'https://api.elevenlabs.io/v1/text-to-speech/$voiceId?optimize_streaming_latency=0';

      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'audio/mpeg',
        'xi-api-key': apiKey,
      };

      final body = jsonEncode({
        'text': text,
        'voice_settings': {
          'stability': 0.75,
          'similarity_boost': 0.75,
        },
      });

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: body,
      );

      print('This is the response: ${response.body}');

      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final filePath = '${tempDir.path}/$bookName.mp3';

        final audioFile = File(filePath);
        await audioFile.writeAsBytes(response.bodyBytes);

        EasyLoading.dismiss();
        return audioFile;
      } else {
        throw Exception(
            'Failed to generate TTS. Status code: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error in generateTTS: $e');
      EasyLoading.showError(
        Get.locale?.languageCode == 'ar'
            ? 'فشل في إنشاء الصوت'
            : 'Failed to generate audio',
      );
      return null;
    } finally {
      EasyLoading.dismiss();
    }
  }
}
*/
