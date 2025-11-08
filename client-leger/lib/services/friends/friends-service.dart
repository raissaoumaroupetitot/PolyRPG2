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
    // server expects payload key { requesterUid }
    socket.emit("acceptFriendRequest", {"requesterUid": requesterUid});
  }

  void rejectFriendRequest(String requesterUid) {
    // server expects payload key { requesterUid }
    socket.emit("rejectFriendRequest", {"requesterUid": requesterUid});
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

  void getFriends() {
    socket.emit("getFriends");
  }

  void removeFriend(String friendUid) {
    socket.emit("removeFriend", {"friendUid": friendUid});
  }

  void blockUser(String blockedUid) {
    socket.emit("blockUser", {"blockedUid": blockedUid});
  }

  void unblockUser(String blockedUid) {
    socket.emit("unblockUser", {"blockedUid": blockedUid});
  }

  void getBlockedUsers() {
    socket.emit("getBlockedUsers");
  }
}
