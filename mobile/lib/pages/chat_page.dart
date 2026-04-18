import 'package:flutter/material.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('chat_page.dart\n$groupId', textAlign: TextAlign.center),
      ),
    );
  }
}
