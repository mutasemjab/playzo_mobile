import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../ui/kit.dart';

class GameSurface extends StatefulWidget {
  const GameSurface({
    required this.url,
    this.prefetch,
    this.markup,
    required this.loaded,
    required this.message,
    required this.init,
    super.key,
  });
  final Uri url;
  final String? markup;
  final Uri? prefetch;
  final VoidCallback loaded;
  final ValueChanged<String> message;
  final String? init;
  @override
  State<GameSurface> createState() => _GameSurfaceState();
}

class _GameSurfaceState extends State<GameSurface> {
  web.HTMLIFrameElement? frame;
  web.HTMLLinkElement? hint;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  void attach(Object node) {
    final view = frame = node as web.HTMLIFrameElement;
    view.setAttribute('sandbox', 'allow-scripts');
    view.referrerPolicy = 'no-referrer';
    view.style.border = '0';
    view.style.backgroundColor = '#0d0e14';
    view.title = 'Playzo';
    _subscriptions.add(
      web.window.onMessage.listen((event) {
        if (!mounted ||
            event.origin != 'null' ||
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
        if (widget.prefetch case final Uri target) {
          hint?.remove();
          hint = web.HTMLLinkElement()
            ..rel = 'prefetch'
            ..as = 'document'
            ..href = target.toString();
          web.document.head?.appendChild(hint!);
        }
      }),
    );
    _subscriptions.add(
      view.onError.listen((_) {
        if (mounted) widget.message('{"type":"playzo:error"}');
      }),
    );
    if (widget.markup case final String doc) {
      view.setAttribute('srcdoc', doc);
    } else {
      view.src = widget.url.toString();
    }
  }

  @override
  void didUpdateWidget(GameSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.init != null && oldWidget.init != widget.init) {
      frame?.contentWindow?.postMessage(
        (jsonDecode(widget.init!) as Object?).jsify(),
        '*'.toJS,
      );
    }
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    hint?.remove();
    frame?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      HtmlElementView.fromTagName(tagName: 'iframe', onElementCreated: attach);
}
