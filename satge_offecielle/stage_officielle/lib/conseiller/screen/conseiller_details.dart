import 'package:est1/common/components/button.dart';
import 'package:est1/common/components/custom_appbar.dart';

import 'package:est1/features/authentification/model/auth_model.dart';
import 'package:est1/my_App.dart';
import 'package:est1/providers/dio_provider.dart';
import 'package:est1/conseiller/screen/booking_page.dart';
import 'package:est1/features/student/model/auth_model.dart';
import 'package:est1/providers/dio_provider.dart';
import 'package:est1/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConseillerDetails extends StatefulWidget {
  const ConseillerDetails({super.key, required this.conseiller});
  final Map<String, dynamic> conseiller;

  @override
  State<ConseillerDetails> createState() => _ConseillerDetailsState();
}

class _ConseillerDetailsState extends State<ConseillerDetails> {
  Map<String, dynamic> conseiller = {};

  @override
  void initState() {
    conseiller = widget.conseiller;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Add default values to avoid null or empty values
    String conseillerName = conseiller['name'] ?? 'Unknown';
    String conseillerProfile = conseiller['profile_photo_url'] ?? 'assets/default_profile.png';
    String conseillerCategory = conseiller['conseiller']['category'] ?? 'No Category';
    String conseillerBio = conseiller['conseiller']['bio_data'] ?? 'No Bio Data';
    int conseillerExperience = conseiller['conseiller'] ['experience']?? 0;

    return Scaffold(
      appBar: CustomAppBar(
        appTitle: 'Conseiller Details',
        icon: const FaIcon(Icons.arrow_back_ios),
        actions: [
        
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AboutConseiller(
              conseillerName: conseillerName,
              conseillerProfile: conseillerProfile,
              conseillerCategory: conseillerCategory,
              conseillerBio: conseillerBio,
            ),
            DetailBody(
              conseillerName: conseillerName,
              conseillerCategory: conseillerCategory,
              conseillerExperience: conseillerExperience,
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Button(
                width: double.infinity,
                title: 'Book Appointment',
                onPressed: () {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => BookingPage(idConseiller: conseiller['id']), // Assuming 'cons_id' is the identifier for the conseiller
      ));
    },
                disable: false, disabled: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutConseiller extends StatelessWidget {
  const AboutConseiller({
    super.key,
    required this.conseillerName,
    required this.conseillerProfile,
    required this.conseillerCategory,
    required this.conseillerBio,
  });

  final String conseillerName;
  final String conseillerProfile;
  final String conseillerCategory;
  final String conseillerBio;

  @override
  Widget build(BuildContext context) {
    Config().init(context);
    return Container(
      width: double.infinity,
      child: Column(
        children: <Widget>[
          CircleAvatar(
            radius: 65.0,
            backgroundImage: NetworkImage(conseillerProfile),
            backgroundColor: Colors.white,
          ),
          Config.spaceMedium,
          Text(
            "Mrs $conseillerName",
            style: const TextStyle(
              color: Colors.black,
              fontSize: 24.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          Config.spaceSmall,
          SizedBox(
            width: Config.widthSize * 0.75,
            child: Text(
              conseillerCategory,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 20,
              ),
              softWrap: true,
              textAlign: TextAlign.center,
            ),
          ),
          Config.spaceSmall,
          SizedBox(
            width: Config.widthSize * 0.75,
            child: Text(
              conseillerBio,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
              softWrap: true,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class DetailBody extends StatelessWidget {
  const DetailBody({
    Key? key,
    required this.conseillerName,
    required this.conseillerCategory,
    required this.conseillerExperience,
  }) : super(key: key);

  final String conseillerName;
  final String conseillerCategory;
  final int conseillerExperience;

  @override
  Widget build(BuildContext context) {
    Config().init(context);
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Config.spaceSmall,
          ConseillerInfo(
            exp: conseillerExperience,
          ),
          Config.spaceMedium,
          const Text(
            'About Conseiller',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
          ),
          Config.spaceSmall,
          Text(
            'Mr. $conseillerName is an experienced $conseillerCategory Specialist at informatique.',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
            softWrap: true,
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }
}

class ConseillerInfo extends StatelessWidget {
  const ConseillerInfo({super.key, required this.exp});

  final int exp;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        InfoCard(
          label: 'Experiences',
          value: '$exp years',
        ),
        const SizedBox(
          width: 15,
        ),
        const InfoCard(
          label: 'Rating',
          value: '4.6',
        ),
      ],
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Config.primaryColor,
        ),
        padding: const EdgeInsets.symmetric(
          vertical: 15,
          horizontal: 15,
        ),
        child: Column(
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
