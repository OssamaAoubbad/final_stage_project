import 'package:est1/features/authentification/model/auth_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:est1/providers/dio_provider.dart';
import 'package:intl/intl.dart';

class ChatScreenConseiller extends StatefulWidget {
  final int conversationId;

  ChatScreenConseiller({required this.conversationId});

  @override
  _ChatScreenConseillerState createState() => _ChatScreenConseillerState();
}

class _ChatScreenConseillerState extends State<ChatScreenConseiller> {
  List<dynamic> messages = [];
  bool isLoading = true;
  TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token != null) {
      final dioProvider = Provider.of<DioProvider>(context, listen: false);
      messages = await dioProvider.getMessages(token, widget.conversationId);
      setState(() {
        isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _sendMessage(String content) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token != null) {
      final dioProvider = Provider.of<DioProvider>(context, listen: false);
      bool success = await dioProvider.sendMessage(token, widget.conversationId, content);
      if (success) {
        _controller.clear();
        await _loadMessages();
        _scrollToBottom();
      }
    }
  }

  String formatDate(String dateTime) {
    DateTime parsedDate = DateTime.parse(dateTime);
    return DateFormat('hh:mm a').format(parsedDate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat'),
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
              controller: _scrollController,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                var message = messages[index];
                bool isMe = message['sender_id'] == Provider.of<AuthModel>(context, listen: false).getUser['id'];
                bool isSeen = message['seen'] == 1 || message['seen'] == true;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.all(10),
                    margin: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue[100] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(message['content']),
                        SizedBox(height: 5),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatDate(message['created_at']),
                              style: TextStyle(fontSize: 10, color: Colors.black54),
                            ),
                            SizedBox(width: 5),
                            if (isMe)
                              Icon(
                                isSeen ? Icons.done_all : Icons.check,
                                size: 12,
                                color: isSeen ? Colors.blue : Colors.black54,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(hintText: 'Enter your message...'),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: () {
                    if (_controller.text.trim().isNotEmpty) {
                      _sendMessage(_controller.text.trim());
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
