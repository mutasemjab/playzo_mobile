import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../ui/kit.dart';
import '../../core/environment.dart';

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
  late final WebViewController controller;
  late final String nonce;
  bool ready = false;
  StreamSubscription<String>? feed;
  @override
  void initState() {
    super.initState();
    final random = Random.secure();
    nonce = base64UrlEncode(List.generate(24, (_) => random.nextInt(256)));
    controller = WebViewController(
      onPermissionRequest: (request) => request.deny(),
    );
    feed = widget.feed?.listen(post);
    configure(context.read<Environment>().api.origin);
  }

  void post(String json) => controller
      .runJavaScript("frame.contentWindow.postMessage($json, '*')")
      .catchError((Object _) => fail());

  void fail([Problem problem = Problem.unsupported]) {
    if (mounted) widget.failed?.call(problem);
  }

  @override
  void dispose() {
    feed?.cancel();
    super.dispose();
  }

  Future<void> configure(String host) async {
    try {
      // A failed frame still reports that it loaded, so look for a connection first.
      if (widget.external) {
        try {
          await InternetAddress.lookup(
            widget.url!.host,
          ).timeout(const Duration(seconds: 6));
        } catch (_) {
          return fail(Problem.offline);
        }
      }
      if (controller.platform case final AndroidWebViewController android) {
        await android.setAllowFileAccess(false);
        await android.setAllowContentAccess(false);
        await android.setMediaPlaybackRequiresUserGesture(true);
      }
      await controller.setBackgroundColor(const Color(0xff0d0e14));
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      // The sandboxed child never receives the per-frame channel nonce.
      await controller.addJavaScriptChannel(
        'PlayzoPipe',
        onMessageReceived: (message) {
          final text = message.message;
          if (!mounted || text.length > 33000 || !text.startsWith(nonce)) {
            return;
          }
          final payload = text.substring(nonce.length);
          if (payload == 'loaded') {
            if (!ready) {
              ready = true;
              widget.loaded();
            }
          } else if (ready) {
            widget.message(payload);
          }
        },
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (request.isMainFrame) {
              return !ready &&
                      (request.url == host ||
                          request.url == '$host/' ||
                          request.url == 'about:blank' ||
                          request.url.startsWith('data:text/html'))
                  ? NavigationDecision.navigate
                  : NavigationDecision.prevent;
            }
            if (request.url == 'about:srcdoc' && widget.markup != null) {
              return NavigationDecision.navigate;
            }
            final uri = Uri.tryParse(request.url);
            return uri != null &&
                    (uri.scheme == 'https' ||
                        (uri.scheme == 'http' &&
                            uri.hasAuthority &&
                            uri.origin == host))
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) fail();
          },
        ),
      );
      final document = jsonEncode(widget.markup).replaceAll('<', r'\u003c');
      final src = jsonEncode(widget.url.toString()).replaceAll('<', r'\u003c');
      // Its own origin keeps saves without reaching the app's page.
      final sandbox =
          'allow-scripts${widget.external ? ' allow-same-origin' : ''}';
      await controller.loadHtmlString('''<!doctype html>
<html><head><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<style>body{margin:0;background:#0d0e14}iframe{position:fixed;inset:0;width:100%;height:100%;border:0}</style></head>
<body><iframe id="game" sandbox="$sandbox" referrerpolicy="no-referrer"></iframe>
<script>
const frame = document.getElementById('game');
const relay = text => PlayzoPipe.postMessage('$nonce'+text);
window.addEventListener('message', e=>{
 if (e.source !== frame.contentWindow || (!${widget.external} && e.origin !== 'null') || !e.data) return;
 const msg = JSON.stringify(e.data);
 if (msg && msg.length <= 32768) relay(msg);
});
frame.onload=()=>{
 relay('loaded');
};
frame.onerror=()=>relay('{"type":"playzo:error"}');
const doc = $document;
if (doc !== null) frame.srcdoc = doc;
else frame.src = $src;
</script></body></html>''', baseUrl: '$host/');
    } catch (_) {
      fail();
    }
  }

  @override
  void didUpdateWidget(GameSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.init != null && oldWidget.init != widget.init) {
      post(widget.init!);
    }
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(
    controller: controller,
    // Other games may need drags. Originals leave them to the reel.
    gestureRecognizers: {
      if (widget.external)
        const Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
    },
  );
}
