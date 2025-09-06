import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/profile_picture.dart';

import '../../../controllers/friend_and_followers_controller.dart';

class FriendsAndFollowers extends StatefulWidget {
  const FriendsAndFollowers({super.key});

  @override
  State<FriendsAndFollowers> createState() => _FriendsAndFollowersState();
}

class _FriendsAndFollowersState extends State<FriendsAndFollowers> {
  int index = 0;
  final FriendsController friendController = Get.put(FriendsController());

  @override
  void initState() {
    super.initState();
    friendController.fetchFriends();
    friendController.fetchFollowers();
    friendController.getBlockListId();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      isScrollable: false,
      hasNavbar: false,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha((90 * 2.55).toInt()),
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                BoxShadow(
                  offset: const Offset(0, 4),
                  blurRadius: 24,
                  color: Colors.black.withAlpha((23 * 2.55).toInt()),
                ),
              ],
            ),
            child: Row(
              children: [
                buildTab("Friends", 0),
                buildTab("Followers", 1),
                buildTab("Blocked", 2),
              ],
            ),
          ),
        ),
        const SizedBox(height: 50),

        // List view
        Obx(() {
          final list = index == 0
              ? friendController.friends
              : index == 1
              ? friendController.followers
              : friendController.blocked;

          if (friendController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (list.isEmpty) {
            return const Center(child: Text("No data"));
          }

          return Column(
            children: list.map((user) {
              final image = friendController.getImageUrl(user['profile_pic']);
              String buttonText;
              VoidCallback onPressed;

              if (index == 0) {
                buttonText = "Unfriend";
                onPressed = () => friendController.unfriendUser(user['id']);
              } else if (index == 1) {
                buttonText = "Follow Back";
                onPressed = () => friendController.followBackUser(user['id']);
              } else {
                buttonText = "Unblock";
                onPressed = () => friendController.unblockUser(user['blocked_user']);
              }

              return Container(
                height: 64,
                margin: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha((80 * 2.55).toInt()),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    ProfilePicture(
                      size: 48,
                      borderWidth: 0,
                      image: image,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      user['full_name']?.isNotEmpty == true
                          ? user['full_name']
                          : user['username'] ?? "Anonymous",
                      style: const TextStyle(
                        color: Color(0xff1B1A57),
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onPressed,
                      child: Container(
                        height: 25,
                        width: 90,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: const Color(0xff090909)),
                        ),
                        child: Center(
                          child: Text(
                            buttonText,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                              fontFamily: "nunito",
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                  ],
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  Widget buildTab(String title, int tabIndex) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            index = tabIndex;
          });
        },
        behavior: HitTestBehavior.translucent,
        child: index == tabIndex
            ? CustomButton(
          text: title,
          fontSize: 15,
          height: 36,
          padding: 0,
        )
            : Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: "nunito",
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
