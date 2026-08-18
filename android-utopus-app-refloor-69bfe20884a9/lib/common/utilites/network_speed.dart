import 'dart:io';

/// Downloads a small chunk from a reliable public endpoint and measures speed.
/// Returns a formatted string like "2.45Mbps".
/// Falls back to "0.00Mbps" if measurement fails (no internet, timeout, etc.).
Future<String> measureNetworkSpeed() async {
  try {
    final stopwatch = Stopwatch()..start();

    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 5);

    // 200KB test file from Cloudflare — reliable, no auth, globally available
    final request = await client.getUrl(
      Uri.parse('https://speed.cloudflare.com/__down?bytes=200000'),
    );
    final response = await request.close().timeout(const Duration(seconds: 8));

    int bytes = 0;
    await for (final chunk in response) {
      bytes += chunk.length;
    }

    stopwatch.stop();
    client.close();

    if (bytes == 0 || stopwatch.elapsedMilliseconds == 0) return '0.00Mbps';

    // bits / milliseconds = kilobits/ms = megabits/s
    final mbps = (bytes * 8) / (stopwatch.elapsedMilliseconds * 1000);
    return '${mbps.toStringAsFixed(2)}Mbps';
  } catch (_) {
    return '0.00Mbps';
  }
}
