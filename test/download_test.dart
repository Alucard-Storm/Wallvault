import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:wallvault/providers/downloads_provider.dart';
import 'package:wallvault/utils/download_manager.dart';

void main() {
  test('failed download leaves no partial file', () async {
    final server = await HttpServer.bind('127.0.0.1', 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      // Promise 1000 bytes, send 10, then drop the connection.
      final socket = await req.response.detachSocket(writeHeaders: false);
      socket.write('HTTP/1.1 200 OK\r\nContent-Length: 1000\r\n\r\n0123456789');
      await socket.flush();
      socket.destroy();
    });

    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/a.jpg';
    final port = ReceivePort();
    await downloadWorker(DownloadConfig(
      url: 'http://127.0.0.1:${server.port}/a.jpg',
      savePath: path,
      sendPort: port.sendPort,
    ));
    final messages = await port.timeout(const Duration(seconds: 1),
        onTimeout: (sink) => sink.close()).toList();

    expect(File(path).existsSync(), isFalse);
    expect(messages.any((m) => m == 'DONE'), isFalse);
  });

  test('progress notifies on 1% steps and restarts after removeFromQueue', () {
    final p = DownloadsProvider();
    var n = 0;
    p.addListener(() => n++);
    p.updateProgress('x', 0.5);
    p.updateProgress('x', 0.505); // under 1% step: ignored
    expect(n, 1);
    p.removeFromQueue('x');
    p.updateProgress('x', 0.05); // retry starts low, must not be suppressed
    expect(p.getProgress('x'), 0.05);
  });
}
