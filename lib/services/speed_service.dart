import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/speed_model.dart';

class SpeedService {
  static final SpeedService _instance = SpeedService._internal();
  
  factory SpeedService() {
    return _instance;
  }
  
  SpeedService._internal();

  Future<SpeedData> measureSpeed() async {
    try {
      final result = await Connectivity().checkConnectivity();
      
      if (result == ConnectivityResult.none) {
        return SpeedData(download: 0, upload: 0, timestamp: DateTime.now());
      }

      // قياس التنزيل
      final downloadSpeed = await _measureDownload();
      
      // قياس الرفع
      final uploadSpeed = await _measureUpload();

      return SpeedData(
        download: downloadSpeed,
        upload: uploadSpeed,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      return SpeedData(download: 0, upload: 0, timestamp: DateTime.now());
    }
  }

  Future<double> _measureDownload() async {
    try {
      final stopwatch = Stopwatch()..start();
      final client = HttpClient();
      
      final request = await client.getUrl(Uri.parse(
        'http://www.google.com/images/branding/googlelogo/1x/googlelogo_color_272x92dp.png'
      ));
      
      final response = await request.close();
      final bytes = await response.toList();
      
      stopwatch.stop();
      client.close();

      final totalBytes = bytes.fold<int>(0, (sum, list) => sum + list.length);
      final seconds = stopwatch.elapsedMilliseconds / 1000;
      
      return (totalBytes / 1024) / seconds; // KB/s
    } catch (e) {
      return 0;
    }
  }

  Future<double> _measureUpload() async {
    try {
      final stopwatch = Stopwatch()..start();
      final client = HttpClient();
      
      final request = await client.postUrl(Uri.parse(
        'http://httpbin.org/post'
      ));
      
      final data = List<int>.generate(100000, (i) => i % 256);
      request.add(data);
      
      final response = await request.close();
      stopwatch.stop();
      client.close();

      final seconds = stopwatch.elapsedMilliseconds / 1000;
      return (data.length / 1024) / seconds; // KB/s
    } catch (e) {
      return 0;
    }
  }
}
