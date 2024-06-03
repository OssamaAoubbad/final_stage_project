import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:est1/common/widgets/image/circulat_image.dart';
import 'package:est1/utils/constants/colors.dart';
import 'package:est1/utils/constants/images_strings.dart';


class AppClientProfileTile extends StatelessWidget {
  const AppClientProfileTile({
    super.key, required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ListTile(
        leading: Obx((){
          final networkImage = '';
          final image = networkImage.isNotEmpty ? networkImage : AppImages.userImage;
          return AppCircularImage(image: image, width: 80, height: 80,isNetworkImage: networkImage.isNotEmpty,);
        }),
        title: Text('abde samili', style: Theme.of(context).textTheme.titleLarge!),
        subtitle: Text('abdesamili@gmail.com', style: Theme.of(context).textTheme.bodyMedium!),
        trailing: IconButton(onPressed: onPressed, icon: const Icon(Iconsax.edit, color: AppColors.white)),
      ),
    );
  }
}