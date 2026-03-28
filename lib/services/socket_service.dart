
import 'package:socket_io_client/socket_io_client.dart' as io;

class TrackingSocketService {
  io.Socket? socket;

  void connect(String baseUrl, {required String roomId}) {
    socket = io.io(
      baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );
    socket!.connect();
    socket!.emit('join-room', {'roomId': roomId});
  }

  void sendLocation({
    required String roomId,
    required double lat,
    required double lng,
  }) {
    socket?.emit('location-update', {
      'roomId': roomId,
      'lat': lat,
      'lng': lng,
    });
  }

  void onLocation(void Function(dynamic data) callback) {
    socket?.on('location-update', callback);
  }

  void dispose() {
    socket?.dispose();
    socket = null;
  }
}
