import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wanderlink/controllers/country_details_controller.dart';
import '../../models/favorite_model.dart';
import 'friend_chip.dart';
import 'friend_count_badge.dart';

class FriendsSection extends StatelessWidget {
  const FriendsSection({
    super.key,
    required this.controller,
    required this.countryCode,
  });

  final CountryDetailsController controller;
  final String countryCode;

  @override
  Widget build(BuildContext context) {
    final cc = countryCode.trim().toLowerCase();

    // REACTIVE: rebuild when controller.friends changes
    return Obx(() {
      final visited    = controller.friendsHaving('visited', cc);     // List<Friend>
      final livedIn    = controller.friendsHaving('lived_in', cc);    // List<Friend>
      final bucketList = controller.friendsHaving('bucket_list', cc); // List<Friend>
      final favourite  = controller.friendsHaving('favourite', cc);   // List<Friend>

      final hasAny = visited.isNotEmpty || livedIn.isNotEmpty || bucketList.isNotEmpty || favourite.isNotEmpty;
      if (!hasAny) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Text(
            "No friends recorded for ${countryCode.toUpperCase()} yet.",
            style: GoogleFonts.nunito(fontSize: 13, color: const Color(0x99000000)),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _friendSection("Visited", visited),
            const SizedBox(height: 22),
            _friendSection("Lived in", livedIn),
            const SizedBox(height: 22),
            _friendSection("Bucket Listed", bucketList),
            const SizedBox(height: 22),
            _friendSection("Favourite", favourite),
            const SizedBox(height: 22),
          ],
        ),
      );
    });
  }

  // NOTE: items are List<Friend> (model), we adapt only what's needed for FriendChip
  Widget _friendSection(String title, List<Friend> items) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 8),
            FriendCountBadge(count: items.length),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 74, // avatar + name
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final f = items[i];
              // adapter map for your existing FriendChip (expects Map with profile_pic)
              final dataForChip = {'profile_pic': f.profilePic};

              return FriendChip(
                data: dataForChip,
                displayName: controller.displayName(f), // controller helper now accepts Friend
                resolveMedia: controller.resolveMedia,
                initials: controller.initials,
              );
            },
          ),
        ),
      ],
    );
  }
}
