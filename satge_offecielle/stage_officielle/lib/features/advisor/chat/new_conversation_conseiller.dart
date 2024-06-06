import 'package:est1/features/advisor/chat/chat_screen_conseiller.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:est1/providers/dio_provider.dart';

class NewConversationScreenConseiller extends StatefulWidget {
  @override
  _NewConversationScreenConseillerState createState() =>
      _NewConversationScreenConseillerState();
}

class _NewConversationScreenConseillerState
    extends State<NewConversationScreenConseiller> {
  List<dynamic> etudiants = [];
  List<dynamic> conversations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEtudiants();
    _loadConversations();
  }

  Future<void> _loadEtudiants() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token != null) {
      try {
        List<dynamic> response = await DioProvider().getEtudiants(token);
        if (mounted) {
          setState(() {
            etudiants = response;
            isLoading = false;
          });
        }
      } catch (e) {
        print("Error fetching etudiants: $e");
      }
    }
  }

  Future<void> _loadConversations() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token != null) {
      try {
        List<dynamic> response = await DioProvider().getConversations(token);
        if (mounted) {
          setState(() {
            conversations = response;
          });
        }
      } catch (e) {
        print("Error fetching conversations: $e");
      }
    }
  }

  Future<void> _createOrOpenConversation(int etudiantId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    int? conseillerId = prefs.getInt('userId');

    if (token != null && conseillerId != null) {
      var existingConversation = conversations.firstWhere(
        (conversation) =>
            conversation['etudiant_id'] == etudiantId &&
            conversation['conseiller_id'] == conseillerId,
        orElse: () => null,
      );

      if (existingConversation != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreenConseiller(
                conversationId: existingConversation['id']),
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
                  builder: (context) => ChatScreenConseiller(
                      conversationId: response.data['id']),
                ),
              );
            });
          } else if (response.statusCode == 302) {
            print('Redirected to: ${response.headers.value('location')}');
          } else {
            print( 'Failed to create conversation, status code: ${response.statusCode}');
          }
        } catch (e) {
          print("Error creating conversation: $e");
        }
      }
    } else {
      print("Token or conseiller_id is null");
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
              itemCount: etudiants.length,
              itemBuilder: (context, index) {
                var etudiant = etudiants[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: etudiant['profile_photo_path'] != null
                        ? NetworkImage(etudiant['profile_photo_path'])
                        : AssetImage('assets/images/default_profile.png')
                            as ImageProvider, // Use a default image if null
                  ),
                  title: Text(
                      etudiant['name'] ?? 'Unknown Name'), // Handle null name
                  onTap: () {
                    _createOrOpenConversation(etudiant['id']);
                  },
                );
              },
            ),
    );
  }
}
