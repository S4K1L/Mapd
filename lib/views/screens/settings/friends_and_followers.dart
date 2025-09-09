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
  final FriendsAndFollowersController friendController =
  Get.put(FriendsAndFollowersController());

  @override
  void initState() {
    super.initState();
    friendController.fetchFriends();   // ✅ friends
    friendController.fetchFollowers(); // ✅ followers
    friendController.getBlockListId(); // ✅ blocked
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

              // Decide the trailing action (none for Friends tab)
              Widget trailing = const SizedBox.shrink();
              if (index == 1) {
                // Followers -> Follow Back
                trailing = _actionButton(
                  label: "Follow Back",
                  onTap: () => friendController.followBackUser(user['id']),
                );
              } else if (index == 2) {
                // Blocked -> Unblock
                trailing = _actionButton(
                  label: "Unblock",
                  onTap: () => friendController.unblockUser(user['blocked_user']),
                );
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
                    Expanded(
                      child: Text(
                        user['full_name']?.isNotEmpty == true
                            ? user['full_name']
                            : user['username'] ?? user['name'] ?? "Anonymous",
                        style: const TextStyle(
                          color: Color(0xff1B1A57),
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Only show trailing action on non-Friends tabs
                    if (index != 0) trailing,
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

  Widget _actionButton({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 25,
        width: 90,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: const Color(0xff090909)),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 10,
              fontFamily: "nunito",
            ),
          ),
        ),
      ),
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
