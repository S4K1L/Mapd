// views/screens/friends/follow_request.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/profile_picture.dart';

import '../../../controllers/friend_and_followers_controller.dart';

class FollowRequests extends StatelessWidget {
  FollowRequests({super.key});

  final FriendsAndFollowersController ctrl = Get.put(FriendsAndFollowersController());

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      tabIndex: 2,
      title: "Follow Requests",
      children: [
        Obx(() {
          if (ctrl.isLoading.value) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (ctrl.followerRequest.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text("No pending requests", style: TextStyle(color: Color(0xff65758C))),
              ),
            );
          }

          return Column(
            children: List.generate(ctrl.followerRequest.length, (i) {
              final item = ctrl.followerRequest[i];
              final followId = item['follow_id'] as int;
              final image = ctrl.getImageUrl(item['profile_pic']);
              final name = (item['requester_name'] ?? "").toString().trim();
              final email = (item['requester_email'] ?? "").toString().trim();
              final displayName = name.isNotEmpty ? name : email;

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
                        displayName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xff1B1A57),
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Row(
                      spacing: 3,
                      children: [
                        // ACCEPT
                        GestureDetector(
                          onTap: () => ctrl.acceptRequest(followId),
                          child: Container(
                            height: 22,
                            width: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xbf007AFF),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: const Center(
                              child: Text(
                                "Accept",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // REJECT
                        GestureDetector(
                          onTap: () => ctrl.rejectRequest(followId),
                          child: Container(
                            height: 22,
                            width: 60,
                            decoration: BoxDecoration(
                              color: const Color(0x8c808080),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: const Center(
                              child: Text(
                                "Reject",
                                style: TextStyle(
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
                    const SizedBox(width: 20),
                  ],
                ),
              );
            }),
          );
        }),
      ],
    );
  }
}
