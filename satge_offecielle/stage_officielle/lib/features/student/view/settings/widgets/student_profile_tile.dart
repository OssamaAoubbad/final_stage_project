import 'package:est1/common/widgets/image/circulat_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:est1/utils/constants/colors.dart';
import 'package:est1/utils/constants/images_strings.dart';

class AppClientProfileTile extends StatelessWidget {
  final VoidCallback onPressed;
  final RxString profileImage;
  final RxString userName;
  final RxString userEmail;

  const AppClientProfileTile({
    super.key,
    required this.onPressed,
    required this.profileImage,
    required this.userName,
    required this.userEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ListTile(
        leading: Obx(() {
          final networkImage = profileImage.value;
          final isNetworkImage = networkImage.isNotEmpty;
          final image = isNetworkImage ? networkImage : AppImages.userImage;
          return AppCircularImage(
            image: image,
            width: 80,
            height: 80,
            isNetworkImage: isNetworkImage,
          );
        }),
        title: Obx(() => Text(userName.value, style: Theme.of(context).textTheme.titleLarge)),
        subtitle: Obx(() => Text(userEmail.value, style: Theme.of(context).textTheme.bodyMedium)),
        trailing: IconButton(
          onPressed: onPressed,
          icon: const Icon(Iconsax.edit, color: AppColors.white),
        ),
      ),
    );
  }
}
