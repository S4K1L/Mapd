import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/views/screens/friends/user_profile.dart';
import 'package:wanderlink/views/screens/friends/user_profile_locked.dart';

import '../../../controllers/leader_board_controller.dart';
import 'public_user_details.dart';

class Leaderboard extends StatefulWidget {
  const Leaderboard({super.key});

  @override
  State<Leaderboard> createState() => _LeaderboardState();
}

class _LeaderboardState extends State<Leaderboard> {
  int tabIndex = 0; // 0 = Global, 1 = Friends
  final LeaderboardController lb = Get.put(LeaderboardController());
  final UserController userController = Get.find<UserController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      lb.setSource(LeaderboardSource.global);
      lb.fetchGlobalLeaderboard();
      lb.fetchFriendsLeaderboard();
    });
  }

  void _onTabChanged(int i) {
    if (tabIndex == i) return;
    setState(() => tabIndex = i);
    // Defer the Rx update one frame to avoid mutating during the same build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      lb.setSource(
        i == 0 ? LeaderboardSource.global : LeaderboardSource.friends,
      );
      // If lazy-loading friends only when selected:
      // if (i == 1 && lb.friendsEntries.isEmpty) lb.fetchFriendsLeaderboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      tabIndex: 2,
      title: "Leaderboard",
      children: [
        // Tabs (no Rx writes here directly)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            height: 60,
            width: double.infinity,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(230),
              borderRadius: BorderRadius.circular(99),
              boxShadow: [
                BoxShadow(
                  blurRadius: 24,
                  offset: const Offset(0, 4),
                  color: Colors.black.withAlpha(59),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _onTabChanged(0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: tabIndex == 0 ? const Color(0xffFC9300) : null,
                      ),
                      child: Center(
                        child: Text(
                          "Global",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                            color: tabIndex == 0 ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => _onTabChanged(1),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: tabIndex == 1 ? const Color(0xffFC9300) : null,
                      ),
                      child: Center(
                        child: Text(
                          "Friends",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                            color: tabIndex == 1 ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 30),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(230),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  offset: const Offset(3, 0),
                  color: Colors.black.withAlpha((15 * 2.55).toInt()),
                ),
              ],
            ),
            child: Obx(() {
              if (lb.isLoading.value) {
                return const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final data = lb.entries;
              if (data.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(child: Text("No leaderboard data")),
                );
              }

              return Column(
                children: List.generate(data.length, (i) {
                  final item = data[i];
                  final rank = i + 1;

                  final Widget rankWidget = (rank <= 3)
                      ? Image.asset("assets/images/medal$rank.png", height: 25)
                      : Text(
                          "$rank",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Color(0xff273430),
                          ),
                        );

                  final avatar = lb.getImageUrl(item['profile_pic']);
                  final name = lb.displayName(item);
                  final fraction = lb.progressFraction(item);
                  final percent = lb.progressPercent(item);

                  return GestureDetector(
                    onTap: () async {
                      bool? isPublic = await lb.getUserPublicProfile(
                        item['id'].toString(),
                      );
                      final userId = item['id'].toString();
                      final logeedInUserId = userController.userInfo.value!.id
                          .toString();
                      if (userId == logeedInUserId) {
                        Get.to(() => UserProfile(myProfile: true));
                      } else {
                        if (isPublic == true) {
                          Get.to(() => PublicUserDetails(userId: userId));
                        } else {
                          Get.to(() => UserProfileLocked(userId: userId));
                        }
                      }
                    },
                    behavior: HitTestBehavior.translucent,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              height: 56,
                              width: 60,
                              child: Center(child: rankWidget),
                            ),
                            ProfilePicture(
                              image: avatar,
                              size: 40,
                              borderWidth: 2.5,
                              whiteBorder: true,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xff273430),
                                ),
                              ),
                            ),
                            Text(
                              fraction,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black.withAlpha(
                                  (50 * 2.55).toInt(),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 60,
                              child: Center(
                                child: Text(
                                  percent,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                    color: Color(0xff6DA544),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (i != data.length - 1)
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: Color(0xffEEEAEE),
                          ),
                      ],
                    ),
                  );
                }),
              );
            }),
          ),
        ),
      ],
    );
  }
}
