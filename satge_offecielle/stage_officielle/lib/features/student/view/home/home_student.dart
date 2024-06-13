import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:est1/features/authentification/model/auth_model.dart';
import 'package:est1/features/appointments/components/appointments_card.dart';
import 'package:est1/features/advisor/view/components/conseiller_card.dart';
import 'package:est1/utils/config.dart';
import 'package:intl/intl.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';  // Ajouter cette ligne

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? _profileImage;

  // Ajouter une méthode pour sélectionner une image
  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Config().init(context);
    Map<String, dynamic> user = Provider.of<AuthModel>(context).getUser;
    Map<String, dynamic> appointment = Provider.of<AuthModel>(context).getAppointment;
    List<dynamic> conseillers = Provider.of<AuthModel>(context).getConseiller;

    if (user.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    String userName = user['name'] ?? 'No Name';
    String? profilePhotoPath = user['profile_photo_url'];
    final profilePhotoUrl = profilePhotoPath != null && profilePhotoPath.isNotEmpty
        ? 'http://192.168.28.116$profilePhotoPath'
        : null;

    String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    List<dynamic> todayAppointments = appointment['appointments']?.where((appt) {
      return appt['date'] == todayDate;
    }).toList() ?? [];

    for (var appt in todayAppointments) {
      if (appt['category'] == null) {
        var conseiller = conseillers.firstWhere(
          (con) => con['cons_id'] == appt['cons_id'],
          orElse: () => null,
        );
        if (conseiller != null) {
          appt['category'] = conseiller['category'];
        }
      }
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: _pickImage,  // Permettre à l'utilisateur de cliquer pour sélectionner une image
                      child: CircleAvatar(
                        radius: 30,
                        backgroundImage: _profileImage != null
                            ? FileImage(_profileImage!)
                            : (profilePhotoUrl != null
                                ? CachedNetworkImageProvider(profilePhotoUrl)
                                : const AssetImage('assets/images/users-icon.jpg')) as ImageProvider,
                      ),
                    ),
                  ],
                ),
                Config.spaceSmall,
                const Center(
                  child: Text(
                    'Appointment Today',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Config.spaceSmall,
                todayAppointments.isNotEmpty
                    ? AppointmentCard(
                        conseiller: todayAppointments.first,
                        color: Config.primaryColor,
                      )
                    : Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'No Appointment Today',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                Config.spaceSmall,
                const Center(
                  child: Text(
                    'Nos Conseillers',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Config.spaceSmall,
                conseillers.isNotEmpty
                    ? CarouselSlider.builder(
                        itemCount: conseillers.length,
                        itemBuilder: (context, index, realIdx) {
                          return ConseillerCard(
                            conseiller: conseillers[index],
                          );
                        },
                        options: CarouselOptions(
                          height: 200,
                          autoPlay: true,
                          enlargeCenterPage: true,
                        ),
                      )
                    : const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'No Conseillers Available',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
