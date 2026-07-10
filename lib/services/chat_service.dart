import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class ChatService extends ChangeNotifier {
  static const String httpUrl = "http://10.0.2.2:8080/api";
  static const String wsUrl = "ws://10.0.2.2:8080/ws";

  final String currentUserId;
  final String token;

  StompClient? _stompClient;
  bool _isConnected = false;

  final StreamController<MessageModel> _messageStreamController =
  StreamController<MessageModel>.broadcast();

  Stream<MessageModel> get messageStream => _messageStreamController.stream;
  bool get isConnected => _isConnected;

  ChatService({required this.currentUserId, required this.token}) {
    _initWebSocket();
  }

  Future<List<UserModel>> fetchUsers() async {
    final response = await http.get(
      Uri.parse("$httpUrl/users"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => UserModel.fromJson(json)).toList();
    } else {
      throw Exception("Failed to fetch users");
    }
  }

  Future<String> getOrCreateRoom(String recipientId) async {
    final response = await http.get(
      Uri.parse("$httpUrl/chat/room/$recipientId"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> data = jsonDecode(response.body);
      return data['id'] ?? '';
    } else {
      throw Exception("Failed to get or create chat room");
    }
  }

  Future<List<MessageModel>> fetchChatHistory(String roomId) async {
    final response = await http.get(
      Uri.parse("$httpUrl/chat/history/$roomId"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => MessageModel.fromJson(json)).toList();
    } else {
      throw Exception("Failed to fetch chat history");
    }
  }

  void _initWebSocket() {
    _stompClient = StompClient(
      config: StompConfig(
        url: wsUrl,
        onConnect: _onConnect,
        onDisconnect: _onDisconnect,
        onStompError: (frame) => debugPrint("STOMP error: ${frame.body}"),
        onWebSocketError: (error) => debugPrint("WebSocket error: $error"),
        webSocketConnectHeaders: {
          'transports': ['websocket'],
        },
      ),
    );

    _stompClient?.activate();
  }

  void _onConnect(StompFrame frame) {
    debugPrint("WebSocket/STOMP connected successfully!");
    _isConnected = true;
    notifyListeners();

    _stompClient?.subscribe(
      destination: '/topic/user/$currentUserId',
      callback: (frame) {
        if (frame.body != null) {
          Map<String, dynamic> json = jsonDecode(frame.body!);
          MessageModel message = MessageModel.fromJson(json);
          _messageStreamController.add(message);
        }
      },
    );
  }

  void _onDisconnect(StompFrame frame) {
    debugPrint("WebSocket disconnected.");
    _isConnected = false;
    notifyListeners();
  }

  void sendMessage(String recipientId, String content) {
    if (_stompClient == null || !_isConnected) {
      debugPrint("WebSocket is not connected. Message not sent.");
      return;
    }

    final messagePayload = {
      "senderId": currentUserId,
      "recipientId": recipientId,
      "content": content,
    };

    _stompClient?.send(
      destination: '/app/chat',
      body: jsonEncode(messagePayload),
    );
  }

  @override
  void dispose() {
    _stompClient?.deactivate();
    _messageStreamController.close();
    super.dispose();
  }
}
