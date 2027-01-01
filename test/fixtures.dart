import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mocktail/mocktail.dart';
import 'package:playzo/domain/models.dart';
import 'package:playzo/domain/peer_link.dart';
import 'package:playzo/domain/repositories.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

const category = Category(1, 'Arcade', 'أركيد');

Game game(int id) => Game(
  id: id,
  name: 'Orbit $id',
  description: 'Find the little stars',
  url: Uri.parse('https://app.example.org/play/$id'),
  category: category,
  max: 2000,
);

const player = Player(
  id: 3,
  name: 'Luna',
  email: 'luna@example.org',
  country: 'JO',
  title: null,
  xp: 100,
  level: 2,
  coins: 5,
  streak: 1,
  nextLevel: 200,
  interests: {},
  titles: {},
);

class TestAccounts extends Mock implements Accounts {
  TestAccounts([this.saved]);
  final Player? saved;
  @override
  Stream<void> get expired => const Stream.empty();
  @override
  Future<Player?> restore() async => saved;
}

class TestCatalog extends Mock implements Catalog {
  final queries = <({Shelf shelf, String? search, int page, List<int> ids})>[];
  Future<Batch<Game>> Function(int index)? response;
  @override
  Future<List<Category>> categories() async => [category];
  @override
  Future<Batch<Game>> list(
    Shelf shelf, {
    int page = 1,
    int? category,
    String? search,
    List<int> exclude = const [],
    bool reel = false,
  }) async {
    queries.add((shelf: shelf, search: search, page: page, ids: exclude));
    return response?.call(queries.length) ??
        Batch([game(1), game(2), game(3)], false);
  }
}

class TestArena extends Mock implements Arena {}

/// Loads at once and records what the app posts to the game.
class FakeWeb extends WebViewPlatform {
  final List<FakeWebController> opened = [];
  Iterable<String> get rounds => opened
      .expand((c) => c.scripts)
      .where((script) => script.contains('playzo:init'));
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    final controller = FakeWebController(params);
    opened.add(controller);
    return controller;
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => _FakeNavigation(params);
  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _FakeWebWidget(params);
}

class FakeWebController extends PlatformWebViewController {
  FakeWebController(super.params) : super.implementation();
  final scripts = <String>[];
  String page = '';
  late JavaScriptChannelParams channel;
  void post(String message) {
    final nonce = RegExp(r"postMessage\('([^']+)'\+text").firstMatch(page)![1]!;
    channel.onMessageReceived(JavaScriptMessage(message: '$nonce$message'));
  }

  @override
  Future<void> setBackgroundColor(Color color) async {}
  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}
  @override
  Future<void> setOnPlatformPermissionRequest(
    void Function(PlatformWebViewPermissionRequest request) onPermission,
  ) async {}
  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}
  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async =>
      channel = params;
  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {
    page = html;
    post('loaded');
  }

  @override
  Future<void> runJavaScript(String javaScript) async =>
      scripts.add(javaScript);
}

class _FakeNavigation extends PlatformNavigationDelegate {
  _FakeNavigation(super.params) : super.implementation();
  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback cb) async {}
  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback cb) async {}
}

class _FakeWebWidget extends PlatformWebViewWidget {
  _FakeWebWidget(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

/// The server's watch table, for one host and one viewer.
class TestLive implements Live {
  String status = 'pending';
  String? offer, answer;
  bool reported = false;
  @override
  Future<LiveRoom> players() async =>
      (players: <LivePlayer>[], connection: servers);
  @override
  Future<String> ask(int player, String offer) async {
    this.offer = offer;
    return 'watch';
  }

  @override
  Future<({String status, String? answer})> watch(String id) async =>
      (status: status, answer: answer);
  @override
  Future<void> decide(
    String id,
    String status, {
    String? answer,
    bool report = false,
  }) async {
    this.status = status;
    this.answer = answer;
    reported |= report;
  }
}

const PeerServers servers = (servers: [], relay: false);

/// Two ends joined in memory.
class TestLink implements PeerLink {
  TestLink? other;
  final _messages = StreamController<Map<String, dynamic>>.broadcast();
  final _opened = Completer<void>(), _closed = Completer<void>();
  bool micFails = false, mic = false;
  void join(TestLink link) {
    other = link;
    link.other = this;
    _opened.complete();
    link._opened.complete();
  }

  @override
  Stream<Map<String, dynamic>> get messages => _messages.stream;
  @override
  Future<void> get opened => _opened.future;
  @override
  Future<void> get closed => _closed.future;
  @override
  Future<String> offer() async => 'offer';
  @override
  Future<String> answer(String offer) async => 'answer';
  @override
  Future<void> accept(String answer) async {}
  @override
  void send(Map<String, Object?> message) {
    final to = other?._messages;
    if (to != null && !to.isClosed) to.add({...message});
  }

  @override
  Future<void> microphone(bool on) async {
    if (micFails) throw StateError('denied');
    mic = on;
  }

  @override
  Future<void> close() async {
    if (!_closed.isCompleted) _closed.complete();
    final end = other;
    if (end != null && !end._closed.isCompleted) end._closed.complete();
  }
}
