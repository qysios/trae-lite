import 'package:flutter/material.dart';

import '../../services/terminal/proot_service.dart';

/// Local environment terminal backed by proot (fallback: host shell).
class TerminalPage extends StatefulWidget {
  const TerminalPage({super.key});
  @override
  State<TerminalPage> createState() => _TerminalPageState();
}

class _TerminalPageState extends State<TerminalPage> {
  final _svc = ProotService();
  final _out = StringBuffer();
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _svc.output.listen((line) {
      setState(() => _out.write(line));
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
    _svc.boot();
  }

  @override
  void dispose() {
    _svc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mono = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(fontFamily: 'monospace');
    return Scaffold(
      appBar: AppBar(title: const Text('本地终端')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              child: Text(_out.toString(), style: mono),
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    style: mono,
                    decoration: const InputDecoration(hintText: '\$ 命令'),
                    onSubmitted: (cmd) {
                      _svc.exec(cmd);
                      _input.clear();
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.keyboard_return),
                  onPressed: () {
                    _svc.exec(_input.text);
                    _input.clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
