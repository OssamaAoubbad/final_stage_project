import 'package:est1/providers/dio_provider.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_screen_etudiant.dart';

class NewConversationScreenEtudiant extends StatefulWidget {
  @override
  _NewConversationScreenEtudiantState createState() =>
      _NewConversationScreenEtudiantState();
}

class _NewConversationScreenEtudiantState
    extends State<NewConversationScreenEtudiant> {
  List<dynamic> conseillers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConseillers();
  }

  Future<void> _loadConseillers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token != null) {
      try {
        List<dynamic> response = await DioProvider().getConseillers(token);
        setState(() {
          conseillers = response;
          print(conseillers);
          isLoading = false;
        });
      } catch (e) {
        print("Error fetching conseillers: $e");
      }
    }
  }

  Future<void> _createConversation(int conseillerId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    int? etudiantId = prefs.getInt('userId');
   

   
    
    if (token != null && etudiantId != null) {
      try {
        print(
            'Creating conversation with conseiller_id: $conseillerId and etudiant_id: $etudiantId');
        var response = await DioProvider()
        .createConversation(token, conseillerId, etudiantId);
        if (response.statusCode == 201) {
          print('Conversation created successfully: ${response.data}');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ChatScreenEtudiant(conversationId: response.data['id']),
            ),
          );
        } else if (response.statusCode == 302) {
          print('Redirected to: ${response.headers.value('location')}');
        } else {
          print(
              'Failed to create conversation, status code: ${response.statusCode}');
        }
      } catch (e) {
        print("Error creating conversation: $e");
      }
    } else {
      print("Token or etudiant_id is null");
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
                print(conseiller['id']);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        NetworkImage(conseiller['profile_photo_url']),
                  ),
                  title: Text(conseiller['name']),
                  onTap: () {
                    _createConversation(conseiller['id']);
                  },
                );
              },
            ),
    );
  }
}
