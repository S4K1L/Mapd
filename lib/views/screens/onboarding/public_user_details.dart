import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/country_widget.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/views/base/world_map.dart';
import 'package:wanderlink/views/screens/explore/post_details.dart';
import '../../../controllers/public_user_controller.dart';

class PublicUserDetails extends StatefulWidget {
  final String userId;
  const PublicUserDetails({super.key, required this.userId});

  @override
  State<PublicUserDetails> createState() => _PublicUserDetailsState();
}

class _PublicUserDetailsState extends State<PublicUserDetails> {
  final PublicUserController controller = Get.find<PublicUserController>();
  int tab = 0;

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
      tabIndex: 2,
      appbarPadding: true,
      children: [
        Obx(() {
          if (controller.isLoading.value && controller.user.value == null) {
            return const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final data = controller.user.value ?? {};
          final fullName = (data['full_name'] ?? '').toString();
          final username = (data['username'] ?? '').toString();
          final countryCode = (data['country'] ?? '').toString();
          final livesInCode = (data['lives_in'] ?? '').toString();
          final followers = (data['followers_count'] ?? 0).toString();
          final following = (data['following_count'] ?? 0).toString();

          return Column(
            children: [
          Row(
            children: [
              const SizedBox(width: 24),
              ProfilePicture(
                image: controller.avatarUrl(),
                size: 68.5,
                borderWidth: 3.25,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName.isNotEmpty ? fullName.split(" ").first : (username.isNotEmpty ? username : "User"),
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 22,
                        color: Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
              const SizedBox(width: 16),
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
                  Obx(() => _infoPill(
                    code: countryCode,
                    labelTop: "From",
                    name: controller.fromCountryName.value.toString(),
                  )),
                  const SizedBox(width: 12),
                  Obx(() => _infoPill(
                    code: livesInCode,
                    labelTop: "Lives In",
                    name: controller.livesInCountryName.value.toString(),
                  )),
                ],
              ),
              const SizedBox(height: 24),

              // Two-icon tabs (world / camera)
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
                        onTap: () => setState(() => tab = 0),
                        child: CustomSvg(
                          asset: "assets/icons/world.svg",
                          size: tab == 0 ? 30 : 24,
                          color: tab == 0 ? const Color(0xff007AFF) : const Color(0x4a3C3C43),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => setState(() => tab = 1),
                        child: CustomSvg(
                          asset: "assets/icons/camera.svg",
                          size: tab == 1 ? 30 : 24,
                          color: tab == 1 ? const Color(0xff007AFF) : const Color(0x4a3C3C43),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (tab == 1) _photosGrid() else _mapAndStats(),
              // in PublicUserDetails.build()

            ],
          );
        }),
      ],
    );
  }

  Widget _infoPill({required String code, required String labelTop, required String name}) {
    if (code.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 38,
      width: 145,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: CustomSvg(asset: "assets/flags/$code.svg", height: 21, width: 31),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(labelTop,
                    style: const TextStyle(
                      fontFamily: "nunito",
                      fontWeight: FontWeight.w700,
                      fontSize: 8,
                      color: Color(0xff0289F2),
                    )),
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

  // in PublicUserDetails._mapAndStats()
  Widget _mapAndStats() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Obx(() => WorldMap(myCountries: controller.visitedCountries.toList())),
        const SizedBox(height: 30),

        // 🔒 Lock vs progress cards
        Obx(() {
          if (!controller.travelStatsAccessible.value) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.lock, size: 24, color: Color(0xB81B1F26)),
                  SizedBox(width: 8),
                  Text(
                    "Travel stats are private",
                    style: TextStyle(fontSize: 13, color: Color(0xB81B1F26)),
                  ),
                ],
              ),
            );
          }

          // progress cards when accessible
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _progressCard(
                  "Countries",
                  controller.countriesVisited.value,
                  controller.countriesTotal.value,
                ),
                _progressCard(
                  "Continents",
                  controller.continentsVisited.value,
                  controller.continentsTotal.value,
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 20),
        _countryStrip("Visited", controller.visitedCountries),
        const SizedBox(height: 20),
        _countryStrip("Bucket List", controller.bucketListCountries),
        const SizedBox(height: 20),
        _countryStrip("Favourites", controller.favoriteCountries),
        const SizedBox(height: 24),
      ],
    );
  }


  Widget _photosGrid() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Obx(() {
        if (controller.isLoading.value && controller.photos.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.photos.isEmpty) {
          return const Center(child: Text("No photos yet"));
        }

        final itemSize = MediaQuery.of(context).size.width / 3 - 1.5;
        return Wrap(
          spacing: 2,
          runSpacing: 2,
          children: controller.photos.map((p) {
            return GestureDetector(
              onTap: () => Get.to(() => PostDetails(photo: p)),
              child: CustomNetworkedImage(
                url: p['url'],
                radius: 0,
                height: itemSize,
                width: itemSize,
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  Widget _countryStrip(String title, RxList<String> codes) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xff273430),
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            if (controller.isLoading.value && codes.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (codes.isEmpty) {
              return const Center(child: Text("No data"));
            }
            return SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: codes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => CountryWidget(countryCode: codes[i], isSelected: false),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _progressCard(String title, int value, int total) {
    final progress = total > 0 ? (value / total) * 100 : 0.0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(offset: const Offset(0, 4), blurRadius: 14, color: Colors.black.withAlpha(18))],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xffFC9300))),
              const SizedBox(height: 10),
              Text(
                "$value",
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 22, height: 16 / 22, color: Color(0xff273430)),
              ),
              const SizedBox(height: 4),
              Text(
                "out of $total",
                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, height: 16 / 14, color: Color(0xffAEAEAE)),
              ),
            ],
          ),
          const SizedBox(width: 7),
          Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress / 100,
                strokeWidth: 5,
                color: const Color(0xffFC9300),
                backgroundColor: const Color(0xffd9d9d9),
                strokeCap: StrokeCap.round,
              ),
              SizedBox(
                height: 38,
                width: 38,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "${progress.toInt()}%",
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: Color(0xff273430)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
