import 'dart:async';

import 'package:client_leger/services/socket/socket_service.dart';

class FriendService {
  final socket = SocketService.I;

  final StreamController<Map<String, dynamic>>
  _friendRequestReceivedController = StreamController.broadcast();

  Stream<Map<String, dynamic>> get friendRequestReceivedStream =>
      _friendRequestReceivedController.stream;

  unfriendPlayer(dynamic user) {}

  blockPlayer(bool isFriend, dynamic user) {}

  void sendFriendRequest(String receiverUid) {
    socket.emit("sendFriendRequest", {"receiverUid": receiverUid});
  }

  void acceptFriendRequest(String requesterUid) {
    socket.emit("acceptFriendRequest", {"uid": requesterUid});
  }

  void rejectFriendRequest(String requesterUid) {
    socket.emit("rejectFriendRequest", {"uid": requesterUid});
  }

  void onFriendRequestReceived() {
    socket.on("friendRequestReceived", (data) {
      // _friendRequestReceivedController.add(Map<String, dynamic>.from(data));

      // getFriendRequests();
    });
  }

  void getFriendRequests() {
    socket.emit("getFriendRequests");
  }
}
