import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_screen_conseiller.dart';
import 'package:est1/providers/dio_provider.dart';

class NewConversationScreenConseiller extends StatefulWidget {
  @override
  _NewConversationScreenConseillerState createState() => _NewConversationScreenConseillerState();
}

class _NewConversationScreenConseillerState extends State<NewConversationScreenConseiller> {
  List<dynamic> etudiants = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEtudiants();
  }

  Future<void> _loadEtudiants() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token != null) {
      Dio dio = Dio();
      try {
        var response = await dio.get(
          'http://192.168.102.116:80/api/etudiants',
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );
        setState(() {
          etudiants = response.data;
          isLoading = false;
        });
      } catch (e) {
        print("Error fetching etudiants: $e");
      }
    }
  }

  Future<void> _createConversation(int etudiantId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    int? conseillerId = prefs.getInt('conseiller_id'); // Retrieve the conseiller_id

    if (token != null && conseillerId != null) {
      Dio dio = Dio();
      try {
        print('Creating conversation with etudiant_id: $etudiantId and conseiller_id: $conseillerId');
        var response = await dio.post(
          'http://192.168.102.116:80/api/conversations',
          data: {'etudiant_id': etudiantId, 'conseiller_id': conseillerId},
          options: Options(
            headers: {'Authorization': 'Bearer $token'},
            validateStatus: (status) {
              return status != null && status < 500;
            },
          ),
        );
        if (response.statusCode == 201) {
          print('Conversation created successfully: ${response.data}');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreenConseiller(conversationId: response.data['id']),
            ),
          );
        } else if (response.statusCode == 302) {
          print('Redirected to: ${response.headers.value('location')}');
        } else {
          print('Failed to create conversation, status code: ${response.statusCode}');
        }
      } catch (e) {
        print("Error creating conversation: $e");
      }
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
              backgroundImage: NetworkImage(etudiant['profile_photo_url']),
            ),
            title: Text(etudiant['name']),
            onTap: () {
              _createConversation(etudiant['id']);
            },
          );
        },
      ),
    );
  }
}
