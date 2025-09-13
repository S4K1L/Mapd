import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/utils/custom_svg.dart';

import 'grid_thumb.dart';

class PostsSection extends StatelessWidget {
  const PostsSection({
    super.key,
    required this.userController,
    required this.index,
    required this.onChanged,
  });

  final UserController userController;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 145,
          height: 45,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [BoxShadow(offset: Offset(0, 2), blurRadius: 4, color: Colors.black12)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => onChanged(0),
                  child: CustomSvg(
                    asset: "assets/icons/social.svg",
                    size: index == 0 ? 30 : 24,
                    color: index == 0 ? const Color(0xff007AFF) : const Color(0x4a3C3C43),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => onChanged(1),
                  child: CustomSvg(
                    asset: "assets/icons/world.svg",
                    size: index == 1 ? 30 : 24,
                    color: index == 1 ? const Color(0xff007AFF) : const Color(0x4a3C3C43),
                  ),
                ),
              ),
            ],
          ),
        ),
        if(index == 0)
          Obx(() {
            if (userController.isLoading.value) {
              return const Padding(
                padding: EdgeInsets.only(top: 28),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (userController.photos.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(top: 28),
                child: Center(child: Text("No photos yet")),
              );
            }

            final itemSize = MediaQuery.of(context).size.width / 3 - 1.5;
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 2,
                runSpacing: 2,
                children: userController.photos.map((p) {
                  final url = (p['url'] ?? '') as String;
                  return GridThumb(url: url, size: itemSize, photo: p);
                }).toList(),
              ),
            );
          }),
        if(index == 1)
          Obx(() {
          if (userController.isLoading.value) {
            return const Padding(
              padding: EdgeInsets.only(top: 28),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (userController.photos.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 28),
              child: Center(child: Text("No photos yet")),
            );
          }

          final itemSize = MediaQuery.of(context).size.width / 3 - 1.5;
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 2,
              runSpacing: 2,
              children: userController.photos.map((p) {
                final url = (p['url'] ?? '') as String;
                return GridThumb(url: url, size: itemSize, photo: p);
              }).toList(),
            ),
          );
        }),
      ],
    );
  }
}
