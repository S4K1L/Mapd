import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wanderlink/views/base/profile_picture.dart';

class TitleMetaRow extends StatelessWidget {
  const TitleMetaRow({
    super.key,
    required this.countryName,
    required this.continent,
    required this.visitedFriendsProvider,
  });

  final String countryName;
  final String continent;
  final List<Map<String, dynamic>> Function() visitedFriendsProvider;

  @override
  Widget build(BuildContext context) {
    final visited = visitedFriendsProvider();
    final count = visited.length;

    // show up to 3 avatars stacked (real data where available)
    final avatars = visited.take(3).toList();

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4.0),
                child: Text(
                  countryName,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(Icons.place_rounded, size: 18, color: Color(0xff7A7289)),
                  const SizedBox(width: 4),
                  Text(
                    continent,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      color: Color(0xff7A7289),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "VISITED BY",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                  color: Colors.black.withAlpha((60 * 2.5).toInt()),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (int i = 0; i < avatars.length; i++)
                        Positioned(
                          left: (i * 16).toDouble(),
                          child: ProfilePicture(
                            size: 32,
                            image: avatars[i]['profile_pic'] ?? "",
                            whiteBorder: true,
                            borderWidth: 2,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(width: avatars.isEmpty ? 8 : 42),
                  Text(
                    "$count",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Color(0xB81B1F26),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Text(
                    "friends",
                    style: TextStyle(fontSize: 11, height: 1.1, color: Color(0xff999999)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
