import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/peer_link.dart';

typedef ChatLine = ({bool mine, String text});

class Talk {
  const Talk({this.lines = const [], this.mic = false, this.peerMic = false});
  final List<ChatLine> lines;
  final bool mic, peerMic;
}

/// Text and voice between the player and the viewer. Nothing is stored.
class Conversation extends Cubit<Talk> {
  Conversation(this._link) : super(const Talk()) {
    _messages = _link.messages.listen((message) {
      switch (message) {
        case {'t': 'chat', 'm': final String text} when text.trim().isNotEmpty:
          _add((mine: false, text: _clip(text)));
        case {'t': 'mic', 'on': final bool on}:
          emit(Talk(lines: state.lines, mic: state.mic, peerMic: on));
      }
    });
  }
  static const maxLength = 300;
  final PeerLink _link;
  late final StreamSubscription<void> _messages;
  bool _switching = false;

  String _clip(String text) =>
      text.length > maxLength ? text.substring(0, maxLength) : text;

  void _add(ChatLine line) {
    final lines = [...state.lines, line];
    emit(
      Talk(
        lines: lines.length > 50 ? lines.sublist(lines.length - 50) : lines,
        mic: state.mic,
        peerMic: state.peerMic,
      ),
    );
  }

  void say(String text) {
    final message = _clip(text.trim());
    if (message.isEmpty || isClosed) return;
    _link.send({'t': 'chat', 'm': message});
    _add((mine: true, text: message));
  }

  /// Returns false when the microphone is not available.
  Future<bool> toggleMic() async {
    if (_switching || isClosed) return true;
    _switching = true;
    final on = !state.mic;
    try {
      await _link.microphone(on);
      if (isClosed) return true;
      _link.send({'t': 'mic', 'on': on});
      emit(Talk(lines: state.lines, mic: on, peerMic: state.peerMic));
      return true;
    } catch (_) {
      return false;
    } finally {
      _switching = false;
    }
  }

  @override
  Future<void> close() async {
    await _messages.cancel();
    return super.close();
  }
}
