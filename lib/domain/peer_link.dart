import 'models.dart';

/// A direct connection between a player and the one viewer they accepted.
abstract interface class PeerLink {
  Stream<Map<String, dynamic>> get messages;
  Future<void> get opened;
  Future<void> get closed;
  Future<String> offer();
  Future<String> answer(String offer);
  Future<void> accept(String answer);
  void send(Map<String, Object?> message);
  Future<void> microphone(bool on);
  Future<void> close();
}

typedef LinkFactory = PeerLink Function(PeerServers servers);
