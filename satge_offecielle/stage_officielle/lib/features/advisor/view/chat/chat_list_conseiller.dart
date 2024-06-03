import 'package:est1/features/advisor/view/chat/new_conversation_conseiller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:est1/providers/dio_provider.dart';
import 'chat_screen_conseiller.dart';

class ChatListScreenConseiller extends StatefulWidget {
  @override
  _ChatListScreenConseillerState createState() => _ChatListScreenConseillerState();
}

class _ChatListScreenConseillerState extends State<ChatListScreenConseiller> {
  List<dynamic> conversations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token != null) {
      final dioProvider = Provider.of<DioProvider>(context, listen: false);
      conversations = await dioProvider.getConversations(token);
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chats'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: conversations.length,
        itemBuilder: (context, index) {
          var conversation = conversations[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(conversation['profile_photo_url']),
            ),
            title: Text(conversation['name']),
            subtitle: Text(conversation['last_message']),
            trailing: conversation['unread_count'] > 0
                ? CircleAvatar(
              radius: 12,
              backgroundColor: Colors.green,
              child: Text(
                conversation['unread_count'].toString(),
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            )
                : null,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreenConseiller(conversationId: conversation['id']),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewConversationScreenConseiller(),
            ),
          );
        },
        child: Icon(Icons.chat),
      ),
    );
  }
}
