import 'package:flutter/material.dart';
import 'package:est1/utils/config.dart';
import 'package:get/get.dart';
import 'package:est1/features/advisor/view/screen/conseiller_details.dart'; 
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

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
      height: 200,
      child: GestureDetector(
        onTap: () {
          Get.to(() => ConseillerDetails(conseiller: conseiller));
        },
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(

            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                  child: Image.network(
                    'http://192.168.28.116$conseillerProfile',
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset('assets/images/logo.png');
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "Mr $conseillerName",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      conseiller['category'] ?? 'No Category',
                      style: const TextStyle(
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    RatingBarIndicator(
                      rating: 4.5,
                      itemBuilder: (context, index) => const Icon(
                        Icons.star,
                        color: Colors.amber,
                      ),
                      itemCount: 5,
                      itemSize: 20.0,
                      direction: Axis.horizontal,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
