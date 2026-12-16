import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';

/// Akışın son değerini çizer. [id] değişince akışı yeniden açar, yenisi gelene
/// kadar eski değeri göstermez.
class Live<T> extends StatefulWidget {
  const Live({
    required this.id,
    required this.open,
    required this.builder,
    super.key,
  });

  final Object id;
  final Stream<T> Function() open;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<Live<T>> {
  StreamSubscription<T>? _subscription;
  Timer? _timer;
  bool _ready = false;
  Object? _error;
  late T _value;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(Live<T> old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) _listen();
  }

  void _listen() {
    _subscription?.cancel();
    _timer?.cancel();
    _ready = false;
    _error = null;
    _subscription = widget.open().listen(
      _receive,
      onError: (Object error, StackTrace stack) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack),
        );
        setState(() => _error = error);
      },
    );
  }

  void _receive(T value) {
    // Yeni işaretlenen satır, çizimi bitmeden yer değiştirmesin.
    final wait = _ready ? context.read<AppActions>().hold : Duration.zero;
    _timer?.cancel();
    if (wait == Duration.zero) return _apply(value);
    _timer = Timer(wait, () => _apply(value));
  }

  void _apply(T value) => setState(() {
    _value = value;
    _ready = true;
    _error = null;
  });

  @override
  void dispose() {
    _subscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return widget.builder(context, _value);
    if (_error == null) return const SizedBox.shrink();
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Kayıtlar okunamadı. Uygulamayı kapatıp yeniden aç.'),
      ),
    );
  }
}
