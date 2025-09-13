import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/screens/explore/post_details.dart';

class GridThumb extends StatelessWidget {
  const GridThumb({
    super.key,
    required this.url,
    required this.size,
    required this.photo,
  });

  final String url;
  final double size;
  final Map<String, dynamic> photo;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => PostDetails(photo: photo)),
      child: CustomNetworkedImage(
        url: url, // make sure your CustomNetworkedImage has `url` param
        radius: 0,
        height: size,
        width: size,
      ),
    );
  }
}
