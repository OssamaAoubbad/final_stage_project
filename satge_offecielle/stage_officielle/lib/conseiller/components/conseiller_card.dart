import 'package:flutter/material.dart';
import 'package:est1/utils/config.dart';
import 'package:get/get.dart';
import 'package:est1/conseiller/screen/conseiller_details.dart'; // Assurez-vous que le chemin est correct

class ConseillerCard extends StatelessWidget {
  const ConseillerCard({
    super.key,
    required this.conseiller,
  });

  final Map<String, dynamic> conseiller;

  @override
  Widget build(BuildContext context) {
    Config().init(context);
    String conseillerName = conseiller['name'] ?? 'Unknown';
    String conseillerProfile = conseiller['profile_photo_url'] ?? 'assets/images/logo.png';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      height: 150,
      child: GestureDetector(
        child: Card(
          elevation: 5,
          color: Colors.white,
          child: Row(
            children: [
              SizedBox(
                width: Config.widthSize * 0.33,
                child: Image.network(
                  conseillerProfile,
                  fit: BoxFit.fill,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset('assets/images/logo.png');
                  },
                ),
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        "Mr $conseillerName",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        conseiller['category'] ?? 'No Category',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      const Spacer(),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.star_border,
                            color: Colors.yellow,
                            size: 16,
                          ),
                          Spacer(flex: 1),
                          Text('4.5'),
                          Spacer(flex: 1),
                          Text('Reviews'),
                          Spacer(flex: 1),
                          Text('(20)'),
                          Spacer(flex: 7),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        onTap: () {
          Get.to(() => ConseillerDetails(conseiller: conseiller));
        },
      ),
    );
  }
}
