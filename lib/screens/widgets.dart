import 'package:flutter/material.dart';

class AsyncView<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext, T) builder;
  const AsyncView({super.key, required this.load, required this.builder});
  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> f = widget.load();
  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: f,
        builder: (c, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.wifi_off_rounded, size: 48),
                const SizedBox(height: 8),
                Text('${s.error}'.replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                FilledButton(onPressed: () => setState(() => f = widget.load()), child: const Text('إعادة المحاولة')),
              ]),
            );
          }
          return widget.builder(c, s.data as T);
        },
      );
}

class Page1 extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  const Page1(this.title, this.body, {super.key, this.actions});
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(title), actions: actions), body: SafeArea(child: body));
}
