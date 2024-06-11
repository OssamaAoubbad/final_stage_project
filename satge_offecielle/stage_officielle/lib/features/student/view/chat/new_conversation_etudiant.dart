import 'package:est1/features/student/view/chat/chat_list_etudiant.dart';
import 'package:est1/features/student/view/chat/chat_screen_etudiant.dart';
import 'package:est1/providers/dio_provider.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NewConversationScreenEtudiant extends StatefulWidget {
  @override
  _NewConversationScreenEtudiantState createState() =>
      _NewConversationScreenEtudiantState();
}

class _NewConversationScreenEtudiantState
    extends State<NewConversationScreenEtudiant> {
  List<dynamic> conseillers = [];
  List<dynamic> conversations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConseillers();
    _loadConversations();
  }

  Future<void> _loadConseillers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token != null) {
      try {
        List<dynamic> response = await DioProvider().getConseillers(token);
        setState(() {
          conseillers = response;
          isLoading = false;
        });
        print(conseillers);
      } catch (e) {
        print("Error fetching conseillers: $e");
      }
    } else {
      print("Token is null");
    }
  }

  Future<void> _loadConversations() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token != null) {
      try {
        List<dynamic> response = await DioProvider().getConversations(token);
        setState(() {
          conversations = response;
        });
      } catch (e) {
        print("Error fetching conversations: $e");
      }
    } else {
      print("Token is null");
    }
  }

  Future<void> _createOrOpenConversation(int conseillerId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    int? etudiantId = prefs.getInt('userId');

    if (token != null && etudiantId != null) {
      var existingConversation = conversations.firstWhere(
        (conversation) =>
            conversation['etudiant_id'] == etudiantId &&
            conversation['conseiller_id'] == conseillerId,
        orElse: () => null,
      );

      if (existingConversation != null) {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ChatScreenEtudiant(conversationId: existingConversation['id']),
          ),
        );
      } else {
        try {
          var response = await DioProvider()
              .createConversation(token, etudiantId, conseillerId);
          if (response.statusCode == 201) {
            // Reload conversations
            await _loadConversations();
            setState(() {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ChatScreenEtudiant(conversationId: response.data['id']),
                ),
              );
            });
          } else if (response.statusCode == 302) {
            print('Redirected to: ${response.headers.value('location')}');
          } else {
            print(
                'Failed to create conversation, status code: ${response.statusCode}');
          }
        } catch (e) {
          print("Error creating conversation: $e");
        }
      }
    } else {
      print("Token or etudiantId is null");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('New Conversation'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: conseillers.length,
              itemBuilder: (context, index) {
                var conseiller = conseillers[index];
                var image=conseiller['profile_photo_path'];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        NetworkImage('http://192.168.28.116/storage/$image'),
                  ),
                  title: Text(conseiller['name']),
                  onTap: () {
                    _createOrOpenConversation(conseiller['id']);
                  },
                );
              },
            ),
    );
  }
}
