import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../ui/kit.dart';

class GameSurface extends StatefulWidget {
  const GameSurface({
    this.url,
    this.markup,
    this.external = false,
    required this.loaded,
    required this.message,
    this.failed,
    this.init,
    this.feed,
    super.key,
  }) : assert(url != null || markup != null);
  final Uri? url;
  final String? markup;

  /// A game on another origin than the app's server.
  final bool external;
  final VoidCallback loaded;
  final ValueChanged<String> message;
  final ValueChanged<Problem>? failed;
  final String? init;

  /// Further JSON messages for the game.
  final Stream<String>? feed;
  @override
  State<GameSurface> createState() => _GameSurfaceState();
}

class _GameSurfaceState extends State<GameSurface> {
  web.HTMLIFrameElement? frame;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  void attach(Object node) {
    final view = frame = node as web.HTMLIFrameElement;
    view.setAttribute(
      'sandbox',
      'allow-scripts${widget.external ? ' allow-same-origin' : ''}',
    );
    if (widget.feed case final Stream<String> feed) {
      _subscriptions.add(feed.listen(post));
    }
    view.referrerPolicy = 'no-referrer';
    view.style.border = '0';
    view.style.backgroundColor = '#0d0e14';
    view.title = 'Playzo';
    _subscriptions.add(
      web.window.onMessage.listen((event) {
        if (!mounted ||
            (!widget.external && event.origin != 'null') ||
            !event.source.strictEquals(view.contentWindow).toDart) {
          return;
        }
        try {
          final text = jsonEncode(event.data.dartify());
          if (text.length <= 32768) widget.message(text);
        } catch (_) {
          return;
        }
      }),
    );
    _subscriptions.add(
      view.onLoad.listen((_) {
        if (!mounted) return;
        widget.loaded();
      }),
    );
    _subscriptions.add(
      view.onError.listen((_) {
        if (mounted) widget.failed?.call(Problem.unsupported);
      }),
    );
    if (widget.markup case final String doc) {
      view.setAttribute('srcdoc', doc);
    } else {
      view.src = widget.url.toString();
    }
  }

  void post(String json) => frame?.contentWindow?.postMessage(
    (jsonDecode(json) as Object?).jsify(),
    '*'.toJS,
  );

  @override
  void didUpdateWidget(GameSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.init != null && oldWidget.init != widget.init) {
      post(widget.init!);
    }
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    frame?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      HtmlElementView.fromTagName(tagName: 'iframe', onElementCreated: attach);
}
