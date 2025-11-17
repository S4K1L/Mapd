import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/friend_and_followers_controller.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/custom_search_bar.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/views/screens/friends/follow_request.dart';
import 'package:wanderlink/views/screens/friends/leaderboard.dart';
import 'package:wanderlink/views/screens/friends/messages.dart';
import 'package:wanderlink/views/screens/friends/user_profile.dart';
import 'package:wanderlink/views/screens/friends/user_profile_locked.dart';
import '../../../controllers/leader_board_controller.dart';
import 'public_user_details.dart';

class Friends extends StatefulWidget {
  const Friends({super.key});

  @override
  State<Friends> createState() => _FriendsState();
}

class _FriendsState extends State<Friends> {
  final FriendsAndFollowersController controller = Get.put(
    FriendsAndFollowersController(),
  );
  final uc = Get.find<UserController>();
  final LeaderboardController lb = Get.put(LeaderboardController());

  String _query = "";

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      hasLeading: false,
      appbarPadding: false,
      tabIndex: 2,
      children: [
        Obx(
          () => Row(
            children: [
              const SizedBox(width: 24),
              Expanded(child: card("Messages", Messages(), 5)),
              const SizedBox(width: 24),
              Expanded(
                child: card(
                  "Follow Requests",
                  FollowRequests(),
                  controller.followerRequest.length,
                ),
              ),
              const SizedBox(width: 24),
            ],
          ),
        ),
        const SizedBox(height: 30),

        // 🔎 Search
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: CustomSearchBar(
            hintText: "Search User...",
            autoFocus: false,
            onChanged: (val) => setState(() => _query = val.trim()),
            onSubmitted: (val) => setState(() => _query = val.trim()),
          ),
        ),

        const SizedBox(height: 16),

        // Results (live filter over the currently selected leaderboard source)
        Obx(() {
          final List<Map<String, dynamic>> all =
              List<Map<String, dynamic>>.from(lb.entries);
          final List<Map<String, dynamic>> results = _query.isEmpty
              ? const []
              : all.where((e) => _matches(e, _query)).toList();

          if (_query.isEmpty) return const SizedBox(height: 8);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(230),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 2),
                    blurRadius: 8,
                    color: Colors.black.withAlpha((12 * 2.55).toInt()),
                  ),
                ],
              ),
              child: results.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Center(child: Text("No users found")),
                    )
                  : Column(
                      children: List.generate(results.length, (i) {
                        final item = results[i];
                        final avatar = lb.getImageUrl(item['profile_pic']);
                        final id = item['id'];
                        final name = lb.displayName(item);
                        final fraction = lb.progressFraction(item);
                        final percent = lb.progressPercent(item);
                        final loggedInUser = uc.userInfo.value?.id;

                        return Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                // ignore: unrelated_type_equality_checks
                                if (id == loggedInUser) {
                                  Get.to(() => UserProfile(myProfile: true));
                                } else {
                                  Get.to(() => PublicUserDetails(userId: id));
                                }
                              },
                              behavior: HitTestBehavior.translucent,
                              child: Row(
                                children: [
                                  const SizedBox(width: 12),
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
                                  const SizedBox(width: 12),
                                ],
                              ),
                            ),
                            if (i != results.length - 1)
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: Color(0xffEEEAEE),
                              ),
                          ],
                        );
                      }),
                    ),
            ),
          );
        }),

        const SizedBox(height: 30),

        // Keep your leaderboard preview section
        const SizedBox(height: 30),
        leaderboardSection(),
      ],
    );
  }

  bool _matches(Map<String, dynamic> item, String q) {
    final query = q.toLowerCase();
    final fullName = (item['full_name'] ?? "").toString().toLowerCase();
    final username = (item['username'] ?? "").toString().toLowerCase();
    return fullName.contains(query) || username.contains(query);
  }

  Widget card(String name, Widget link, int unreadCount) {
    return GestureDetector(
      onTap: () => Get.to(() => link),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha((90 * 2.55).toInt()),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const SizedBox(width: 12),
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: Color(0xff273430),
                  ),
                ),
                const Spacer(),
                const CustomSvg(asset: "assets/icons/arrow_forward.svg"),
                const SizedBox(width: 16),
              ],
            ),
          ),
          if (name == 'Follow Requests' && unreadCount > 0)
            Positioned(
              right: -6,
              top: -8,
              child: Container(
                height: 20,
                width: 20,
                decoration: const BoxDecoration(
                  color: Color(0xffF7002D),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    unreadCount.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Padding leaderboardSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Obx(() {
          final header = GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => Get.to(() => const Leaderboard()),
            child: Row(
              children: [
                Container(
                  height: 38,
                  width: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xffE9F5FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: CustomSvg(asset: "assets/icons/leaderboard.svg"),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  "Leaderboard",
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    color: Color(0xff273430),
                  ),
                ),
                const Spacer(),
                const CustomSvg(asset: "assets/icons/arrow_right_colored.svg"),
              ],
            ),
          );

          if (lb.isLoading.value) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(),
                ),
              ],
            );
          }

          final top = lb.entries.take(3).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header,
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.center,
                child: CustomSvg(asset: "assets/icons/seperated.svg"),
              ),
              const SizedBox(height: 16),
              if (top.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(child: Text("No leaderboard data")),
                )
              else
                ...List.generate(top.length, (i) {
                  final item = top[i];
                  final rank = i + 1;

                  String medalAsset;
                  if (rank == 1) {
                    medalAsset = "assets/images/medal1.png";
                  } else if (rank == 2) {
                    medalAsset = "assets/images/medal2.png";
                  } else {
                    medalAsset = "assets/images/medal3.png";
                  }

                  final avatar = lb.getImageUrl(item['profile_pic']);
                  final id = item['id'];
                  final name = lb.displayName(item);
                  final fraction = lb.progressFraction(item);
                  final percent = lb.progressPercent(item);
                  final logeedInUserId = uc.userInfo.value!.id;

                  final row = Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: GestureDetector(
                      onTap: () async {
                        bool? isPublic = await lb.getUserPublicProfile(
                          item['id'].toString(),
                        );
                        if (id == logeedInUserId) {
                          Get.to(() => UserProfile(myProfile: true));
                        } else {
                          if (isPublic == true) {
                            Get.to(
                              () => PublicUserDetails(userId: id.toString()),
                            );
                          } else {
                            Get.to(
                              () => UserProfileLocked(userId: id.toString()),
                            );
                          }
                        }
                      },
                      behavior: HitTestBehavior.translucent,
                      child: Row(
                        children: [
                          SizedBox(
                            height: 56,
                            width: 35,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Image.asset(medalAsset, height: 25),
                            ),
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
                              style: const TextStyle(color: Color(0xff273430)),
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
                    ),
                  );

                  if (i == top.length - 1) return row;
                  return Column(
                    children: const [
                      // row,
                      // divider after each except last
                    ],
                  ).copyWith(
                    children: [
                      row,
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xffEEEAEE),
                      ),
                    ],
                  );
                }),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.center,
                child: CustomSvg(asset: "assets/icons/friends_more.svg"),
              ),
            ],
          );
        }),
      ),
    );
  }
}

extension _ColumnCopy on Column {
  Column copyWith({List<Widget>? children}) => Column(
    crossAxisAlignment: crossAxisAlignment,
    mainAxisSize: mainAxisSize,
    mainAxisAlignment: mainAxisAlignment,
    children: children ?? this.children,
  );
}
