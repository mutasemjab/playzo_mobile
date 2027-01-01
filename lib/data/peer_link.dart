import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../domain/models.dart';
import '../domain/peer_link.dart';

export '../domain/peer_link.dart';

/// Game frames and chat use a data channel, voice uses an audio track.
/// The server only carries the offer and the answer.
class RtcLink implements PeerLink {
  RtcLink(this._servers);
  final PeerServers _servers;
  final _messages = StreamController<Map<String, dynamic>>.broadcast();
  final _opened = Completer<void>(), _closed = Completer<void>();
  final _gathered = Completer<void>();
  RTCPeerConnection? _peer;
  RTCDataChannel? _channel;
  RTCRtpSender? _voice;
  MediaStream? _microphone;
  RTCVideoRenderer? _speaker;
  bool _ended = false;

  @override
  Stream<Map<String, dynamic>> get messages => _messages.stream;
  @override
  Future<void> get opened => _opened.future;
  @override
  Future<void> get closed => _closed.future;

  Future<RTCPeerConnection> _connect() async {
    final peer = await createPeerConnection({
      'iceServers': _servers.servers,
      'iceTransportPolicy': _servers.relay ? 'relay' : 'all',
      'sdpSemantics': 'unified-plan',
    });
    if (_ended) {
      await peer.close();
      throw Problem.offline;
    }
    _peer = peer;
    peer.onIceGatheringState = (state) {
      if (state == RTCIceGatheringState.RTCIceGatheringStateComplete &&
          !_gathered.isCompleted) {
        _gathered.complete();
      }
    };
    peer.onConnectionState = (state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
        _finish();
      }
    };
    peer.onTrack = (event) async {
      // Phones play remote audio natively. Browsers need an audio element.
      if (!kIsWeb || event.streams.isEmpty || _speaker != null) return;
      final speaker = _speaker = RTCVideoRenderer();
      await speaker.initialize();
      if (!_ended) speaker.srcObject = event.streams.first;
    };
    return peer;
  }

  void _listen(RTCDataChannel channel) {
    _channel = channel;
    void state(RTCDataChannelState? value) {
      if (value == RTCDataChannelState.RTCDataChannelOpen &&
          !_opened.isCompleted) {
        _opened.complete();
        if (!kIsWeb) Helper.setSpeakerphoneOn(true).ignore();
      }
      if (value == RTCDataChannelState.RTCDataChannelClosed) _finish();
    }

    channel
      ..onDataChannelState = state
      ..onMessage = (message) {
        if (_ended || message.isBinary || message.text.length > 40000) return;
        try {
          final data = jsonDecode(message.text);
          if (data is Map<String, dynamic>) _messages.add(data);
        } on FormatException {
          return;
        }
      };
    state(channel.state);
  }

  // The exchange is a single request each way, so candidates travel in the SDP.
  Future<String> _describe(
    RTCPeerConnection peer,
    RTCSessionDescription description,
  ) async {
    await peer.setLocalDescription(description);
    await _gathered.future.timeout(
      const Duration(seconds: 3),
      onTimeout: () {},
    );
    return (await peer.getLocalDescription())!.sdp!;
  }

  @override
  Future<String> offer() async {
    final peer = await _connect();
    _listen(await peer.createDataChannel('playzo', RTCDataChannelInit()));
    final audio = await peer.addTransceiver(
      kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
      init: RTCRtpTransceiverInit(direction: TransceiverDirection.SendRecv),
    );
    _voice = audio.sender;
    return _describe(peer, await peer.createOffer());
  }

  @override
  Future<String> answer(String offer) async {
    final peer = await _connect();
    peer.onDataChannel = _listen;
    await peer.setRemoteDescription(RTCSessionDescription(offer, 'offer'));
    final audio = (await peer.getTransceivers()).firstOrNull;
    await audio?.setDirection(TransceiverDirection.SendRecv);
    _voice = audio?.sender;
    return _describe(peer, await peer.createAnswer());
  }

  @override
  Future<void> accept(String answer) async =>
      _peer?.setRemoteDescription(RTCSessionDescription(answer, 'answer'));

  @override
  void send(Map<String, Object?> message) {
    final channel = _channel;
    if (_ended || channel?.state != RTCDataChannelState.RTCDataChannelOpen) {
      return;
    }
    channel!.send(RTCDataChannelMessage(jsonEncode(message))).ignore();
  }

  // Muting releases the microphone, so the system indicator turns off too.
  @override
  Future<void> microphone(bool on) async {
    if (!on) {
      await _voice?.replaceTrack(null);
      await _release();
      return;
    }
    final stream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': false,
    });
    if (_ended) {
      await stream.dispose();
      return;
    }
    _microphone = stream;
    await _voice?.replaceTrack(stream.getAudioTracks().first);
  }

  Future<void> _release() async {
    final stream = _microphone;
    _microphone = null;
    for (final track in stream?.getTracks() ?? const <MediaStreamTrack>[]) {
      await track.stop();
    }
    await stream?.dispose();
  }

  void _finish() {
    if (!_closed.isCompleted) _closed.complete();
  }

  @override
  Future<void> close() async {
    if (_ended) return;
    _ended = true;
    _finish();
    await _release();
    await _channel?.close();
    await _peer?.close();
    await _speaker?.dispose();
    await _messages.close();
  }
}
