// ignore_for_file: unnecessary_null_comparison

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran_media/Model/PlayModel.dart';
import 'package:quran_media/Model/SurahModel.dart';
import 'package:quran_media/Model/readerNameSettingsModel.dart';
import 'package:quran_media/Model/tafserSettingsModel.dart';
import 'package:quran_media/Model/textSettingsModel.dart';
import 'package:quran_media/Model/videoConfig.dart';
import 'package:quran_media/service/services.dart';
import 'package:video_player/video_player.dart';
import 'apis.dart';

class AppState extends ChangeNotifier {
  String version = "0.0.1";
  int mainSelect = 0;
  int menu_edit = 0;
  int selectSurah = 1;
  int fromAyah = 1;
  int toAyah = 1;
  int selectAyah = 1;
  String selectedReciter = "";
  String selectedNameReciter = "";
  String selectedIDtafser = "";
  String selectedNametafser = "";
  bool showNotifitoEnd = true;
  late AudioPlayer audioPlayer;
  bool applyAllTextSettings = false;
  int selectBT = 1;
  int selectNSRA = 0;
  int selectNSRT = 0;
  int selectNSRR = 0;
  int? selectRadio;
  int isPlaying = 0;
  int isShowInfo = 0;
  bool showMenuEdit = true;
  bool basmalla = false;
  TypeProject mySelectPRO = TypeProject.video;
  List<Map<String, dynamic>> versesEV = [];
  bool showTextEdit = true;
  bool showFirstMenu = true;
  bool playViewPort = false;
  void playViewPortChange(bool value) {
    playViewPort = value;
    if (videoController != null && videoController!.value.isPlaying && value) {
      pauseVideo();
    } else if (videoController != null &&
        !videoController!.value.isPlaying &&
        !value) {
      playVideo();
    }
    notifyListeners();
  }

  void resetProjectState() {
    // Reset selected surah and ayahs to default (e.g., Al-Fatiha)
    selectSurah = 1;
    fromAyah = 1;
    toAyah = 7;

    // Clear and re-initialize the lists of ayahs
    ayahs.clear();
    ayahsNum.clear();
    for (int i = 1; i <= 7; i++) {
      ayahs.add(Ayah(surah: 1, ayah: i, text: ''));
      ayahsNum.add(i);
    }

    // Clear and re-initialize the settings models for each ayah
    ayahsModel.clear();
    tafsersModel.clear();
    readerModel.clear();
    for (int i = 0; i < ayahs.length; i++) {
      ayahsModel.add(TextSettingsModel());
      tafsersModel.add(TafserSettingsModel());
      readerModel.add(ReaderNameSettingsModel());
    }

    // Reset selected media files
    videoEditFile = File('');
    if (videoController != null) {
      videoController?.dispose();
      videoController = null;
    }

    // Reset other relevant states
    showFirstMenu = true;
    menu_edit = 0;

    // Notify all listeners about the state reset
    notifyListeners();
  }

  void showFirstMenuChange(bool value) {
    showFirstMenu = value;
    notifyListeners();
  }

  void showTextEditChange(bool value) {
    showTextEdit = value;
    notifyListeners();
  }

  void addVersesEV(Map<String, dynamic> v) {
    versesEV.add(v);
    notifyListeners();
  }

  void clearVersesEV() {
    versesEV.clear();
    notifyListeners();
  }

  File videoEditFile = File("");
  void selectVideoEditFile(File v) {
    videoEditFile = v;

    notifyListeners();
  }

  VideoPlayerController? videoController;

  void initControllerVideo(File videoFile, bool isNotVolume) {
    videoController = VideoPlayerController.file(videoFile)
      ..initialize().then((_) {
        if (isNotVolume) {
          videoController!.setVolume(0);
        } else {
          final videoSize = videoController!.value.size;
          if (videoSize != Size.zero) {
            final config = videoConfig;
            config.resolution = videoSize;
            updateVideoConfigSettings(config);
          }
        }
        notifyListeners();

        // إضافة المستمع لتحديد الآية تلقائياً بناءً على وقت الفيديو
        videoController!.addListener(() {
          if (videoController!.value.isPlaying && versesEV.isNotEmpty) {
            for (var v in versesEV) {
              if (position.inMilliseconds >= v["time"] &&
                  position.inMilliseconds <= v["timeEnd"]) {
                // تجنب التحديد المتكرر لنفس الآية
                if (selectAyah != v["ayah"]) {
                  selectAyah_click(v["ayah"]);
                }
                break; // بمجرد العثور على الآية المطابقة، نخرج من الحلقة
              }
            }
          }
        });
      });
  }

  void playVideo() {
    videoController?.play();
    notifyListeners();
  }

  void pauseVideo() {
    videoController?.pause();
    notifyListeners();
  }

  void seekToVideo(Duration position) {
    videoController?.seekTo(position);

    notifyListeners();
  }

  Duration get position => videoController?.value.position ?? Duration.zero;

  Duration get duration => videoController?.value.duration ?? Duration.zero;

  bool get isPlayingVideo => videoController?.value.isPlaying ?? false;

  void disposeController() {
    videoController?.dispose();
    videoController = null;
  }

  void changeSelectType(TypeProject v) {
    mySelectPRO = v;
    notifyListeners();
  }

  void update() {
    notifyListeners();
  }

  PlayModel playModel = PlayModel(
    name: "غير متوفر",
    url: "",
    isPlaying: false,
    isRadio: true,
  );
  List<String> media = [];

  void addMedia(String value) {
    media.add(value);
    notifyListeners();
  }

  void clearMedia() {
    media.clear();
    notifyListeners();
  }

  VideoConfig videoConfig = VideoConfig();
  List<Ayah> ayahs = [
    Ayah(surah: 1, ayah: 1, text: "بِسْمِ اللَّهِ الرَّحْمَـٰنِ الرَّحِيمِ"),
  ];
  List<int> ayahsNum = [1];
  List<TextSettingsModel> ayahsModel = List.generate(
    1,
    (_) => TextSettingsModel(),
  ); // Init-*/ialize list correctly
  List<TafserSettingsModel> tafsersModel = List.generate(
    1,
    (_) => TafserSettingsModel(),
  ); // Initialize list correctly
  List<ReaderNameSettingsModel> readerModel = List.generate(
    1,
    (_) => ReaderNameSettingsModel(),
  ); // Initialize list correctly

  bool _isDarkMode = true; // الحالة الافتراضية هي الوضع النهاري

  bool get isDarkMode => _isDarkMode;

  Future<void> basmallaChange(bool value) async {
    basmalla = value;

    var textbasmallaAyah = "";
    if (selectSurah != 1 && basmalla && !ayahsNum.contains(1000)) {
      textbasmallaAyah = await fetchAyah(1, 1).toString();
      Ayah? basmallaAyah = Ayah(surah: 1, ayah: 1, text: "$textbasmallaAyah");

      if (basmallaAyah != null) {
        if (ayahs.isEmpty) {
          ayahs.add(basmallaAyah);
          ayahsNum.add(1000);
        } else {
          ayahs.insert(0, basmallaAyah);
          ayahsNum.insert(0, 1000);
        }
      }
    } else if (!basmalla && ayahsNum.contains(1000)) {
      int index = ayahsNum.indexOf(1000);
      if (index != -1) {
        ayahs.removeAt(index);
        ayahsNum.removeAt(index);
        selectAyah = fromAyah;
        versesEV.remove({
          "text": "${textbasmallaAyah.toString()}",
          "ayah": 1000,
          "time": 0,
          "timeEnd": 0,
        });
      }
    }

    notifyListeners();
  }

  void changeBT(int i) {
    if (i == 1) {
      showTextEditChange(true);
    }
    selectBT = i;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void showMenuChange(bool value) {
    showMenuEdit = value;
    notifyListeners();
  }

  void notifyEndChange(bool value) {
    showNotifitoEnd = value;
    notifyListeners();
  }

  void changeShowInfo(int value) {
    isShowInfo = value;
    Future.delayed(Duration(seconds: 30), () {
      changeShowInfo(1);
    });
    notifyListeners();
  }

  void audioPlayerChange(AudioPlayer value, int tt) {
    if (tt == 0) {
      value.setUrl(playModel.url);
      value.play();
      isPlayingChange(2);
      value.playerStateStream.listen((onData) {
        if (onData.processingState == ProcessingState.completed) {
          playModel.isPlaying = false;
          isPlayingChange(1);

          Future.delayed(Duration(seconds: 5), () {
            changeShowInfo(1);
          });
        }
        notifyListeners();
      });
    } else if (tt == 1) {
      value.pause();
      isPlayingChange(1);
    } else if (tt == 2) {
      value.stop();
      isPlayingChange(1);
    }
    notifyListeners();
  }

  void selectRadioChange(PlayModel value) {
    playModel = value;
    notifyListeners();
  }

  void isPlayingChange(int value) {
    isPlaying = value;
    notifyListeners();
  }

  void mainSelectChange(int value) {
    mainSelect = value;
    notifyListeners();
  }

  void selectNSRAChange(int value) {
    selectNSRA = value;
    notifyListeners();
  }

  void selectNSRTChange(int value) {
    selectNSRT = value;
    notifyListeners();
  }

  void selectNSRRChange(int value) {
    selectNSRR = value;
    notifyListeners();
  }

  void updateVideoConfigSettings(VideoConfig newSettings) {
    videoConfig = newSettings;
    notifyListeners();
  }

  void applySettingsAllText(bool b, TextSettingsModel textsettings) {
    applyAllTextSettings = b;
    if (b) {
      ayahsModel = List.generate(ayahsNum.length, (_) => textsettings);
    } else {
      if (ayahsModel.length != ayahsNum.length) {
        ayahsModel = List.generate(ayahsNum.length, (_) => TextSettingsModel());
      }
    }

    notifyListeners();
  }

  void selectAyah_click(int? index) {
    selectAyah = index!.toInt();
    var myindex = ayahsNum.indexOf(selectAyah);
    final settings = applyAllTextSettings ? textSettings : ayahsModel[myindex];
    if (mySelectPRO == TypeProject.edit) {
      //initControllerVideo( File(videoEditFile.path), false);
    } else if (mySelectPRO == TypeProject.video) {
      initControllerVideo(File(settings.backgroundVideoPath), true);
    }
    notifyListeners();
  }

  void selectedTafser_select(String id, String name) async {
    selectedIDtafser = id;
    selectedNametafser = name;
    notifyListeners();
    if (tafsersModel.length < ayahsNum.length) {
      tafsersModel = List.generate(
        ayahsNum.length,
        (_) => TafserSettingsModel(),
      );
    }
    for (int i = fromAyah; i <= toAyah; i++) {
      var getText = await getTafser(selectSurah, i, id);
      tafsersModel[ayahsNum.indexOf(i)].interpretation = getText;
    }
  }

  void selectedReciter_select(String id, String name) {
    selectedReciter = id;
    selectedNameReciter = name;
    notifyListeners();
  }

  void menu_edit_click(int index) {
    menu_edit = index;
    notifyListeners();
  }

  void selectSurah_click(int index) {
    selectSurah = index;
    fromAyah = 1;
    toAyah = 2;
    if (selectedIDtafser != "") {
      selectedTafser_select(selectedIDtafser, selectedNametafser);
    }
    notifyListeners();
  }

  Future<void> selectAyahs(int from, int to) async {
    ayahs.clear();
    ayahsNum.clear(); // إعادة تعيين القائمة

    selectAyah = from;
    fromAyah = from;
    toAyah = to;

    List<Future<Ayah?>> requests = [];

    // ✅ إضافة البسملة لمرة واحدة فقط
    if (selectSurah != 1 && !ayahsNum.contains(1000) && basmalla) {
      requests.add(fetchAyah(1, 1));
      ayahsNum.add(1000);
    }

    for (int i = fromAyah; i <= toAyah; i++) {
      requests.add(fetchAyah(selectSurah, i));
    }

    List<Ayah?> results = await Future.wait(requests);

    for (var ayah in results) {
      if (ayah != null) {
        ayahs.add(Ayah(surah: ayah.surah, ayah: ayah.ayah, text: ayah.text));
      }
    }

    ayahsModel = List.generate(ayahs.length, (_) => TextSettingsModel());
    ayahsNum.addAll(ayahs.map((e) => e.ayah));
    tafsersModel = List.generate(ayahs.length, (_) => TafserSettingsModel());
    readerModel = List.generate(ayahs.length, (_) => ReaderNameSettingsModel());

    if (selectedIDtafser.isNotEmpty) {
      selectedTafser_select(selectedIDtafser, selectedNametafser);
    }
    // ✅ إزالة أي تكرار من القائمة
    ayahsNum = ayahsNum.toSet().toList();

    notifyListeners();
  }

  String? get selectedReciterName =>
      reciters.isNotEmpty ? reciters.first["name"] : null;

  String? generatedVideoPath;
  double progress = 0.0;

  void updateProgress(double newProgress) {
    progress = newProgress;
    notifyListeners();
  }

  void setGeneratedVideo(String path) {
    generatedVideoPath = path;
    notifyListeners();
  }

  TextSettingsModel _textSettings = TextSettingsModel();

  TextSettingsModel get textSettings => _textSettings;

  void updateTextSettings(TextSettingsModel newSettings) {
    if (applyAllTextSettings) {
      _textSettings = newSettings;

      ayahsModel = List.generate(ayahsNum.length, (_) => newSettings.copy());
    } else {
      int index = ayahsNum.indexOf(selectAyah);
      if (index != -1 && index < ayahsModel.length) {
        ayahsModel[index] = newSettings.copy();
      }
    }
    notifyListeners();
  }

  void resetPositon(TextSettingsModel textSettingsModel1) {
    textSettingsModel1.position = Offset(
      videoConfig.resolution.width / 9,
      videoConfig.resolution.height / 2.5,
    );

    notifyListeners();
  }

  TafserSettingsModel _TafserSettings = TafserSettingsModel();

  TafserSettingsModel get tafserSettings => _TafserSettings;

  void updateTafserSettings(TafserSettingsModel newSettings) {
    int index = ayahsNum.indexOf(selectAyah);
    if (index != -1 && index < tafsersModel.length) {
      // Check index validity
      tafsersModel[index] = newSettings;
    }
    _TafserSettings =
        newSettings; // Also update the general tafser settings if needed for other parts of UI
    notifyListeners();
  }

  ReaderNameSettingsModel _ReaderNameSettings = ReaderNameSettingsModel();

  ReaderNameSettingsModel get readerNameSettings => _ReaderNameSettings;

  List<String> audioPathsRe = [];

  void addAudioPath(String path) {
    audioPathsRe.add(path);
    notifyListeners();
  }

  void removeAudioPath(String path) {
    audioPathsRe.remove(path);
    notifyListeners();
  }

  void clearAudioPath() {
    audioPathsRe = [];
    notifyListeners();
  }

  void updateReaderSettings(ReaderNameSettingsModel newSettings) {
    _ReaderNameSettings = newSettings;

    int index = ayahsNum.indexOf(selectAyah);
    if (index != -1 && index < readerModel.length) {
      // Check index validity
      readerModel[index] = newSettings;
    }
    notifyListeners();
  }

  void updateReaderNameSize(double size) {
    _ReaderNameSettings.fontSize = size;
    notifyListeners();
  }

  void updateReaderNameColor(Color color) {
    _ReaderNameSettings.textColor = color;
    notifyListeners();
  }
}
