import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:est1/utils/constants/colors.dart';
import 'package:est1/utils/constants/sizes.dart';
import 'package:est1/utils/helper/helper_function.dart';

class AppCircularImage extends StatelessWidget {
  const AppCircularImage({
    Key? key,
    this.width = 56,
    this.height = 56,
    this.overlayColor,
    this.backgroundColor,
    required this.image,
    this.fit = BoxFit.cover,
    this.padding = AppSizes.sm,
    this.isNetworkImage = false,
  }) : super(key: key);

  final BoxFit? fit; // Property: How the image should be inscribed into the space allocated for it
  final String image; // Property: Path of the image
  final bool isNetworkImage; // Property: Whether the image is loaded from network or asset
  final Color? overlayColor; // Property: Color to overlay on top of the image
  final Color? backgroundColor; // Property: Background color of the container
  final double width, height, padding; // Property: Width, height, and padding of the container

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: backgroundColor ?? (AppHelperFunctions.isDarkMode(context) ? AppColors.black : AppColors.white),
        borderRadius: BorderRadius.circular(108),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: Center(
          child: isNetworkImage ?
          CachedNetworkImage(
              fit: fit,
              imageUrl: image,
              errorWidget: (context,url,downloadProgress) => const Icon(Icons.error),
              color: overlayColor,
            ) :
              Image(
                  fit: fit,
                  image: AssetImage(image),
                  color: overlayColor,
              ),
          ),
      ), // Image// Center
    ); // Container
  } // build
} // AppCircularImage
