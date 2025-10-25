import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/friend_and_followers_controller.dart';
import 'package:wanderlink/controllers/public_user_controller.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/utils/custom_svg.dart';

import '../../base/custom_button.dart';

class UserProfileLocked extends StatefulWidget {
  final String userId;

  const UserProfileLocked({super.key, required this.userId});

  @override
  State<UserProfileLocked> createState() => _UserProfileLockedState();
}

class _UserProfileLockedState extends State<UserProfileLocked> {
  final PublicUserController controller = Get.put(PublicUserController());
  final FriendsAndFollowersController friendController = Get.put(
    FriendsAndFollowersController(),
  );

  bool success = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadAll(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      hasNavbar: false,
      hasLeading: true,
      trailing: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: PopupMenuButton<int>(
          icon: CustomSvg(asset: "assets/icons/three_dot.svg"),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          onSelected: (value) {
            if (value == 1) {
              // Handle Report action
            } else if (value == 2) {
              // Handle Block action
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(value: 1, child: Text("Report")),
          ],
        ),
      ),

      children: [
        Stack(
          children: [
            // Main UI
            Obx(() {
              final data = controller.user.value ?? {};
              final fullName = (data['full_name'] ?? '').toString();
              final username = (data['username'] ?? '').toString();
              final avatarUrl = controller.avatarUrl();
              final followers = (data['followers_count'] ?? 0).toString();
              final following = (data['following_count'] ?? 0).toString();
              final fromCode = (data['country'] ?? '').toString();
              final livesInCode = (data['lives_in'] ?? '').toString();
              final fromName = controller.fromCountryName.value;
              final livesInName = controller.livesInCountryName.value;

              return Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 24),
                      ProfilePicture(
                        image: avatarUrl,
                        size: 68.5,
                        borderWidth: 3.25,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fullName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 22,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              "@$username",
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                                color: Color(0xB81B1F26),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Followers",
                            style: TextStyle(
                              fontFamily: "nunito",
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                              color: Color(0xff1C73A3),
                            ),
                          ),
                          Text(
                            followers,
                            style: const TextStyle(
                              fontFamily: "nunito",
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Color(0xff273430),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Following",
                            style: TextStyle(
                              fontFamily: "nunito",
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                              color: Color(0xff1C73A3),
                            ),
                          ),
                          Text(
                            following,
                            style: const TextStyle(
                              fontFamily: "nunito",
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Color(0xff273430),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 24),
                    ],
                  ),

                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _infoPill(
                        code: fromCode,
                        labelTop: "From",
                        name: fromName.toString(),
                      ),
                      const SizedBox(width: 12),
                      _infoPill(
                        code: livesInCode,
                        labelTop: "Lives In",
                        name: livesInName.toString(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Follow button
                  Obx(
                    () => CustomButton(
                      onTap: () async {
                        controller.success.value = await friendController
                            .sendFollowRequest(widget.userId);
                      },
                      text: controller.success.value ? 'Requested' : "Follow",
                      isDisabled: controller.success.value,
                      width: MediaQuery.of(context).size.width / 1.63,
                      leading: "assets/icons/follow.svg",
                    ),
                  ),

                  const SizedBox(height: 24),
                  CustomSvg(asset: "assets/icons/lock.svg"),
                  const SizedBox(height: 12),
                  Text(
                    "Account is private",
                    style: TextStyle(
                      fontFamily: "nunito",
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: Color(0xff273430),
                    ),
                  ),
                ],
              );
            }),

            // Loader overlay (only when loading)
            Obx(() {
              return controller.isLoading.value
                  ? Positioned.fill(
                      child: Container(
                        color: Colors.white.withValues(alpha: 0.6),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xff0289F2),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink();
            }),
          ],
        ),
      ],
    );
  }

  Widget _infoPill({
    required String code,
    required String labelTop,
    required String name,
  }) {
    if (code.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 38,
      width: 145,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: CustomSvg(
              asset: "assets/flags/$code.svg",
              height: 21,
              width: 31,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  labelTop,
                  style: const TextStyle(
                    fontFamily: "nunito",
                    fontWeight: FontWeight.w700,
                    fontSize: 8,
                    color: Color(0xff0289F2),
                  ),
                ),
                FittedBox(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontFamily: "nunito",
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      color: Color(0xff273430),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
