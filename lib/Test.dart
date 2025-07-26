import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart'; // استيراد Firebase Realtime Database

class HomePage2 extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage2> {
  // ignore: unused_field
  final DatabaseReference _databaseReference = FirebaseDatabase.instance
      .ref(); // استخدام ref() بدلاً من reference()

  String updateStatus = '';
  String link = '';
  double version = 0.0;
  bool isLoading = true; // لتتبع حالة التحميل

  @override
  void initState() {
    super.initState();
    // _fetchData(); // استدعاء الدالة لتحميل البيانات عند بداية التطبيق
  }

  // استرجاع البيانات من Firebase

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Firebase Data Example")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // إذا كانت البيانات في حالة تحميل، عرض مؤشر التحميل
            isLoading
                ? Center(child: CircularProgressIndicator())
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Update Status: $updateStatus"),
                      Text("Link: $link"),
                      Text("Version: $version"),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:ffmpeg_kit_flutter_full_gpl/ffmpeg_kit.dart';
// import 'package:video_player/video_player.dart';
// import 'dart:io';
//
// class VideoPage extends StatefulWidget {
//   const VideoPage({super.key});
//
//   @override
//   _VideoPageState createState() => _VideoPageState();
// }
//
// class _VideoPageState extends State<VideoPage> {
//   VideoPlayerController? _videoController;
//   String? _firstVideoPath;
//   String? _secondVideoPath;
//
//   @override
//   void dispose() {
//     _videoController?.dispose();
//     super.dispose();
//   }
//
//   Future<void> pickVideo(bool isFirstVideo) async {
//     FilePickerResult? result =
//         await FilePicker.platform.pickFiles(type: FileType.video);
//
//     if (result != null) {
//       String? filePath = result.files.single.path;
//       if (filePath != null) {
//         setState(() {
//           if (isFirstVideo) {
//             _firstVideoPath = filePath;
//           } else {
//             _secondVideoPath = filePath;
//           }
//         });
//       }
//     }
//   }
//
//   Future<void> processVideos() async {
//     if (_firstVideoPath == null || _secondVideoPath == null) return;
//
//     int dd = Random().nextInt(10000000);
//     // المسار الذي سيتم حفظ الفيديو المعدل فيه
//     String outputPath = "/storage/emulated/0/Download/outp${dd}ut_video.mp4";
//
//     // تعديل أمر FFmpeg مع تحديد الترميز، الحجم، والدقة للفيديو الأول
//     String ffmpegCommand = '-i $_firstVideoPath -i $_secondVideoPath '
//         '-filter_complex "[0:v]colorkey=0x000000:0.3:0.0[fg];[1:v][fg]overlay=0:0:shortest=1" '
//         '-s 1280x720  -b:v 1k -r 24 -c:a aac -b:a 128k -map 0:a $outputPath';
//
//     await FFmpegKit.execute(ffmpegCommand);
//
//     // بعد معالجة الفيديو، يمكنك تشغيله
//     _videoController = VideoPlayerController.file(File(outputPath))
//       ..initialize().then((_) {
//         setState(() {});
//         _videoController!.play();
//       });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Video Processing')),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: <Widget>[
//             ElevatedButton(
//               onPressed: () => pickVideo(true),
//               child: Text('Pick First Video (Black Background)'),
//             ),
//             ElevatedButton(
//               onPressed: () => pickVideo(false),
//               child: Text('Pick Second Video (Background)'),
//             ),
//             if (_firstVideoPath != null || _secondVideoPath != null)
//               ElevatedButton(
//                 onPressed: processVideos,
//                 child: Text('Process Videos'),
//               ),
//             if (_videoController != null &&
//                 _videoController!.value.isInitialized)
//               Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: AspectRatio(
//                   aspectRatio: _videoController!.value.aspectRatio,
//                   child: VideoPlayer(_videoController!),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
