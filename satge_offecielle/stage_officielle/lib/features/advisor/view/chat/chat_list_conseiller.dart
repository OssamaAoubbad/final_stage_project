import 'package:est1/features/advisor/view/chat/new_conversation_conseiller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:est1/providers/dio_provider.dart';
import 'chat_screen_conseiller.dart';

class ChatListScreenConseiller extends StatefulWidget {
  @override
  _ChatListScreenConseillerState createState() =>
      _ChatListScreenConseillerState();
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
      try {
        List<dynamic> response = await dioProvider.getConversations(token);
        if (mounted) {
          setState(() {
            conversations = response;
            isLoading = false;
          });
        }
      } catch (e) {
        print("Error fetching conversations: $e");
      }
    }
  }

  void _deleteConversationFromFront(int conversationId) {
    setState(() {
      conversations
          .removeWhere((conversation) => conversation['id'] == conversationId);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Conversation deleted from front-end')),
    );
  }

  void _showConversationActions(BuildContext context, int conversationId) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Delete'),
              onTap: () {
                Navigator.pop(context);
                _deleteConversationFromFront(conversationId);
              },
            ),
            ListTile(
              leading: Icon(Icons.cancel),
              title: Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadConversations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chats'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadConversations,
              child: ListView.builder(
                itemCount: conversations.length,
                itemBuilder: (context, index) {
                  var conversation = conversations[index];
                  var urlImage = conversation['profile_photo_url'];

                  return GestureDetector(
                    onLongPress: () =>
                        _showConversationActions(context, conversation['id']),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage:
                            NetworkImage('http://192.168.28.116$urlImage'),
                      ),
                      title: Text(conversation['name']),
                      subtitle: Text(conversation['last_message']),
                      trailing: conversation['unread_count'] > 0
                          ? CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.green,
                              child: Text(
                                conversation['unread_count'].toString(),
                                style: TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                            )
                          : null,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatScreenConseiller(
                                conversationId: conversation['id']),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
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
