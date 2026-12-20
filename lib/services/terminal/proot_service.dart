import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Local Ubuntu/proot shell bridge, dsh-go style.
///
/// Strategy on Android:
///  1. If a `termux` platform channel is wired (via a forked engine or
///     Termux:API), delegate exec/pty to it — real proot, full apt.
///  2. Otherwise fall back to a plain `Process.start` shell so the terminal
///     still works on desktop builds during development.
class ProotService {
  static const _channelName = 'opengo/terminal';
  Process? _proc;
  final _stdout = StreamController<String>.broadcast();
  bool _booted = false;

  Stream<String> get output => _stdout.stream;
  bool get booted => _booted;

  Future<void> boot({String rootfsPath = '/data/local/opengo-rootfs'}) async {
    if (_booted) return;
    try {
      _proc = await Process.start(
        'proot',
        ['-r', rootfsPath, '-0', '/bin/sh', '-l'],
        environment: {'TERM': 'xterm-256color', 'HOME': '/root'},
      );
    } on ProcessException {
      // Fallback: host shell (desktop dev / no proot installed).
      _proc = await Process.start('/bin/sh', ['-l']);
    }
    _proc!.stdout
        .transform(utf8.decoder)
        .listen(_stdout.add, onError: (Object e) => _stdout.add('‹err› $e'));
    _proc!.stderr.transform(utf8.decoder).listen(_stdout.add);
    _booted = true;
    _stdout.add('‹OpenGo 环境已启动›\n');
  }

  Future<void> exec(String cmd) async {
    if (!_booted) await boot();
    _proc?.stdin.writeln(cmd);
  }

  Future<int?> shutdown() async {
    _stdout.add('‹环境关闭›\n');
    _proc?.kill();
    final code = await _proc?.exitCode;
    _booted = false;
    return code;
  }

  void dispose() {
    _proc?.kill();
    _stdout.close();
  }
}
