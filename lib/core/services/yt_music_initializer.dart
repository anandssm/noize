import 'dart:io';

import 'package:dart_ytmusic_api/dart_ytmusic_api.dart';

Future<YTMusic> initializeYTMusic(
  YTMusic music, {
  required String language,
}) async {
  try {
    return await music.initialize(hl: language);
  } catch (_) {
    if (!Platform.isLinux) rethrow;

    // On Linux the Dart HTTP client can receive an unsupported-browser page.
    // Retry the homepage with curl and let the existing client handle the API.
    final response = await Process.run('curl', [
      '--fail',
      '--silent',
      '--show-error',
      '--location',
      '--max-time',
      '2',
      '--user-agent',
      'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36',
      'https://music.youtube.com/',
    ]);
    final html = response.stdout as String;
    if (response.exitCode != 0 ||
        !RegExp(r'"INNERTUBE_API_VERSION":"[^"]+"').hasMatch(html) ||
        !RegExp(r'"INNERTUBE_CLIENT_VERSION":"[^"]+"').hasMatch(html)) {
      rethrow;
    }
    return music.initialize(hl: language, ytMusicHomeRawHtml: html);
  }
}
