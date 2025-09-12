import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/public_user_controller.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/guide_widget.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/views/screens/onboarding/demo_home.dart';

import '../../../controllers/leader_board_controller.dart';
import '../friends/public_user_details.dart';

class FriendSuggestions extends StatefulWidget {
  const FriendSuggestions({super.key});

  @override
  State<FriendSuggestions> createState() => _FriendSuggestionsState();
}

class _FriendSuggestionsState extends State<FriendSuggestions> {
  final double swipeThreshold = 20.0;
  double _initialX = 0;
  final List<int> selected = [];

  final LeaderboardController controller = Get.put(LeaderboardController());

  void onSwipeLeft() => Get.to(() => const FriendSuggestions(),
      transition: Transition.rightToLeft);
  void onSwipeRight() => Get.back();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) => _initialX = details.localPosition.dx,
      onPanUpdate: (details) {
        final deltaX = details.localPosition.dx - _initialX;
        if (deltaX > swipeThreshold) {
          onSwipeRight();
          _initialX = details.localPosition.dx;
        } else if (deltaX < -swipeThreshold) {
          onSwipeLeft();
          _initialX = details.localPosition.dx;
        }
      },
      child: CustomScaffold(
        hasAppbar: false,
        hasNavbar: false,
        isScrollable: true,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GuideWidget(
                text:
                "If you’ve connected your contacts, why don’t you add a few suggested friends?",
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: MediaQuery.of(context).size.height/1.7,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Obx(() {
                if (controller.isLoading.value && controller.users.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                final items = controller.users;          // <-- now comes from controller
                if (items.isEmpty) {
                  return GridView.count(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    physics: const NeverScrollableScrollPhysics(),
                    children: List.generate(9, (i) {
                      return _tile(
                        i,
                        imageUrl: "https://thispersondoesnotexist.com",
                        userId: null,
                      );
                    }),
                  );
                }

                return GridView.builder(
                  itemCount: items.length.clamp(0, 12),
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemBuilder: (_, i) {
                    final u = items[i];
                    final avatar = controller.avatarUrl(u) ?? "https://thispersondoesnotexist.com";
                    final id = (u['id'] ?? u['user_id'] ?? u['user']?['id'])?.toString();
                    return _tile(i, imageUrl: avatar, userId: id);
                  },
                );
              }),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GuideWidget(
              text:
              "Long press to peek at the profile. Click their faces to add or request to follow them!",
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewPadding.bottom,
              left: 60,
              right: 60,
            ),
            child: CustomButton(
              text: "Next / Skip",
              onTap: () => Get.to(() => const DemoHome()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(int i, {required String imageUrl, required String? userId}) {
    final isSelected = selected.contains(i);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xff34C759) : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: Stack(
        children: [
          ProfilePicture(image: imageUrl, borderWidth: 0),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                setState(() {
                  if (isSelected) {
                    selected.remove(i);
                  } else {
                    selected.add(i);
                  }
                });
              },
              onLongPress: () {
                if (userId == null || userId.isEmpty) {
                  Get.snackbar(
                    "Profile",
                    "User details not available",
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 2),
                  );
                  return;
                }
                Get.to(() => PublicUserDetails(userId: userId));
              },
              child: Container(),
            ),
          ),
          if (isSelected)
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: CustomSvg(asset: "assets/icons/tick.svg"),
            ),
        ],
      ),
    );
  }
}