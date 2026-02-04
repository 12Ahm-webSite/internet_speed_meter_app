class SpeedFormatter {
  static String format(double speedKbps) {
    if (speedKbps < 1024) {
      return '${speedKbps.toStringAsFixed(2)} KB/s';
    } else if (speedKbps < 1024 * 1024) {
      return '${(speedKbps / 1024).toStringAsFixed(2)} MB/s';
    } else {
      return '${(speedKbps / 1024 / 1024).toStringAsFixed(2)} GB/s';
    }
  }
}
