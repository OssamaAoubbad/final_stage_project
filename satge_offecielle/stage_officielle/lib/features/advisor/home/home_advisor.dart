import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:est1/providers/etudiant_service.dart';
import 'package:est1/providers/user_service.dart';

class HomePageConseiller extends StatefulWidget {
  const HomePageConseiller({super.key});

  @override
  _HomePageConseillerState createState() => _HomePageConseillerState();
}

class _HomePageConseillerState extends State<HomePageConseiller> {
  late UserService _userService;
  late EtudiantService _etudiantService;

  bool _isLoading = true;
  Map<String, dynamic>? _profileData;
  List<dynamic> _etudiants = [];
  String? _conseillerName;
  String? _profilePhotoUrl;

  @override
  void initState() {
    super.initState();
    _userService = Provider.of<UserService>(context, listen: false);
    _etudiantService = Provider.of<EtudiantService>(context, listen: false);
    _loadData();
  }

  Future<void> _loadData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    // Fetch user profile
    try {
      _profileData = await _userService.getUser(token);
      // Extract necessary profile data
      _conseillerName = _profileData?['user']['name'];
      _profilePhotoUrl = _profileData?['user']['profile_photo_url'] ??
          'https://via.placeholder.com/150';
      print(_profilePhotoUrl);

      // Fetch list of students
      _etudiants = await _etudiantService.getEtudiants(token);
      print(_etudiants);
    } catch (error) {
      print('Error loading data: $error');
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            _conseillerName ?? 'Conseiller Name',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: NetworkImage(
                              'http://192.168.28.116$_profilePhotoUrl',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'Appointments Today',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'No Appointments Today',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'Our Students',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Column(
                        children: List.generate(_etudiants.length, (index) {
                          var etudiant = _etudiants[index];
                           var profilePhotoEtudiant = etudiant['profile_photo_url'];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: <Widget>[
                                CircleAvatar(
                                  radius: 30,
                                  backgroundImage: NetworkImage(
                                    "http://192.168.28.116$profilePhotoEtudiant" ??
                                        'https://via.placeholder.com/150',
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      etudiant['name'] ?? 'Student Name',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Category: ${etudiant['gender'] ?? 'Unknown'}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.star,
                                  color: index % 2 == 0
                                      ? Colors.yellow.shade700
                                      : Colors.grey,
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
