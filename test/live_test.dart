import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:playzo/domain/models.dart';
import 'package:playzo/features/live/conversation.dart';
import 'package:playzo/features/live/host_cubit.dart';
import 'package:playzo/features/live/watch_cubit.dart';

import 'fixtures.dart';

void main() {
  late TestLive live;
  late TestLink hostLink, viewerLink;
  late HostCubit host;
  late WatchCubit viewer;
  const request = WatchRequest('watch', 'Rami', 'offer', servers);
  Future<void> settle() => Future.delayed(const Duration(milliseconds: 20));

  setUp(() {
    live = TestLive();
    hostLink = TestLink();
    viewerLink = TestLink();
    host = HostCubit(live, (_) => hostLink);
    viewer = WatchCubit(
      live,
      viewerLink,
      const LivePlayer(3, 'Luna', null, 'quiz'),
      pause: const Duration(milliseconds: 1),
    );
  });
  tearDown(() async {
    await viewer.close();
    await host.close();
  });

  Future<void> connect() async {
    viewer.start();
    host.pulsed(request);
    final accepted = host.accept();
    hostLink.join(viewerLink);
    expect(await accepted, isTrue);
    await settle();
  }

  test('an accepted viewer sees frames and can chat and talk', () async {
    viewer.start();
    await settle();
    expect(viewer.state.phase, WatchPhase.waiting);
    host.frame('quiz', '<b>secret</b>', false);
    host.pulsed(request);
    expect(host.state.seat, Seat.asking);
    expect(host.watchId, isNull);
    final accepted = host.accept();
    expect(host.watchId, 'watch');
    // A heartbeat during the handshake must not drop the request.
    host.pulsed(null);
    hostLink.join(viewerLink);
    expect(await accepted, isTrue);
    await settle();
    expect(viewer.state.phase, WatchPhase.watching);
    expect(viewer.state.game, isNull);

    final frames = <Map<String, dynamic>>[];
    viewer.frames.listen((frame) => frames.add(jsonDecode(frame)));
    host.frame('quiz', '<b>1</b>', true);
    hostLink.send({'t': 'frame', 'g': 'evil', 'h': 'x', 'r': false});
    hostLink.send({'t': 'frame', 'g': 'quiz', 'h': 'x' * 16001, 'r': false});
    await settle();
    expect(viewer.state.game, 'quiz');
    expect(frames, [
      {'type': 'playzo:mirror', 'html': '<b>1</b>', 'rtl': true},
    ]);

    viewer.state.talk!.say('  hello ${'x' * 400}');
    await settle();
    final line = host.state.talk!.state.lines.single;
    expect(line.mine, isFalse);
    expect(line.text.length, Conversation.maxLength);
    expect(await host.state.talk!.toggleMic(), isTrue);
    await settle();
    expect(hostLink.mic, isTrue);
    expect(viewer.state.talk!.state.peerMic, isTrue);
    viewerLink.micFails = true;
    expect(await viewer.state.talk!.toggleMic(), isFalse);
    expect(viewer.state.talk!.state.mic, isFalse);

    host.idle();
    await settle();
    expect(viewer.state.game, isNull);
  });

  test('the host can remove and report the viewer at any time', () async {
    await connect();
    await host.remove(report: true);
    await settle();
    expect(host.state.seat, Seat.empty);
    expect(host.watchId, isNull);
    expect(live.status, 'ended');
    expect(live.reported, isTrue);
    expect(viewer.state.phase, WatchPhase.ended);
  });

  test('a viewer who leaves frees the seat', () async {
    await connect();
    await viewer.leave();
    await settle();
    expect(host.state.seat, Seat.empty);
  });

  test('declined and withdrawn requests close on both sides', () async {
    viewer.start();
    await settle();
    host.pulsed(request);
    await host.remove();
    await settle();
    expect(live.status, 'declined');
    expect(viewer.state.phase, WatchPhase.declined);
    host.pulsed(request);
    host.pulsed(null);
    expect(host.state.seat, Seat.empty);
  });
}
