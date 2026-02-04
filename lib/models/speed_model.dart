  class SpeedData {
  final double download; // KB/s
  final double upload;   // KB/s
  final DateTime timestamp;

  SpeedData({
    required this.download,
    required this.upload,
    required this.timestamp,
  });
}
