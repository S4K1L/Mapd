import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/country_widget.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_modal_sheet.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/custom_switch.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/views/base/world_map.dart';
import 'package:wanderlink/views/screens/explore/post_details.dart';
import 'package:wanderlink/views/screens/settings/report_form.dart';
import 'package:wanderlink/views/screens/settings/settings.dart';
import '../../../controllers/home_controller.dart';
import '../../../controllers/my_countries_controller.dart';
import '../modal_sheets/record_a_country.dart';

class UserProfile extends StatefulWidget {
  final bool myProfile;
  const UserProfile({super.key, this.myProfile = false});

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  final UserController userController = Get.put(UserController());
  final HomeController homeController = Get.put(HomeController());
  final MyCountriesController myController = Get.put(MyCountriesController());

  int index = 0;
  bool enableBlur = false;
  bool compare = false;
  String? id;

  @override
  void initState() {
    super.initState();
    id = userController.userInfo.value!.id.toString();
    _initData();
  }

  Future<void> _initData() async {
    await userController.getInfo();
    await homeController.fetchTravelStats();
    await myController.fetchTravelData(id!);
    await userController.fetchTravelPhotos(id!);
  }

  Widget? overlay;
  @override
  Widget build(BuildContext context) {
    debugPrint("Profile=====> ${userController.getImageUrl()}");
    return CustomModalSheet(
      overlay: overlay,
      showModal: overlay != null,
      onTapOutside: () {
        setState(() {
          overlay = null;
        });
      },
      child: RefreshIndicator(
        onRefresh: () async {
          await _initData();
        },
        child: CustomScaffold(
          hasNavbar: widget.myProfile,
          enableBlur: enableBlur,
          hasLeading: !widget.myProfile,
          appbarPadding: !widget.myProfile,
          tabIndex: 3,
          trailing: widget.myProfile
              ? GestureDetector(
                  onTap: () {
                    Get.to(() => Settings());
                  },
                  child: Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: CustomSvg(asset: "assets/icons/settings.svg"),
                    ),
                  ),
                )
              : Row(
                  spacing: 6,
                  children: [
                    GestureDetector(
                      onTap: () {
                        // Get.to(() => Inbox());
                      },
                      child: Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: CustomSvg(asset: "assets/icons/message.svg"),
                        ),
                      ),
                    ),
                    actionButton(),
                  ],
                ),
          children: [
            Obx(
              () => Row(
                children: [
                  const SizedBox(width: 24),
                  ProfilePicture(
                    image: userController.getImageUrl(),
                    size: 68.5,
                    borderWidth: 3.25,
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (userController.userInfo.value?.fullName
                                .split(" ")
                                .first) ??
                            '',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 22,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "@${userController.userInfo.value!.username}",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: Color(0xB81B1F26),
                        ),
                      ),
                    ],
                  ),
                  Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Followers",
                        style: TextStyle(
                          fontFamily: "nunito",
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                          color: Color(0xff1C73A3),
                        ),
                      ),
                      Text(
                        userController.userInfo.value!.followersCount
                            .toString(),
                        style: TextStyle(
                          fontFamily: "nunito",
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Color(0xff273430),
                        ),
                      ),
                    ],
                  ),
                  Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Following",
                        style: TextStyle(
                          fontFamily: "nunito",
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                          color: Color(0xff1C73A3),
                        ),
                      ),
                      Text(
                        userController.userInfo.value!.followingCount
                            .toString(),
                        style: TextStyle(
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
            ),
            const SizedBox(height: 18),
            Obx(
              () => Row(
                spacing: 12,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 38,
                    width: 145,
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      spacing: 6,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadiusGeometry.circular(4),
                          child: CustomSvg(
                            asset:
                                "assets/flags/${userController.userInfo.value!.country}.svg",
                            height: 22,
                            width: 31,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            spacing: 2,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "From",
                                style: TextStyle(
                                  fontFamily: "nunito",
                                  fontWeight: FontWeight.w700,
                                  fontSize: 8,
                                  color: Color(0xff0289F2),
                                ),
                              ),
                              FittedBox(
                                child: Text(
                                  userController.fromCountryName.value
                                      .toString(),
                                  style: TextStyle(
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
                  ),
                  Container(
                    height: 38,
                    width: 145,
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      spacing: 6,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadiusGeometry.circular(4),
                          child: CustomSvg(
                            asset:
                                "assets/flags/${userController.userInfo.value!.livesIn}.svg",
                            height: 21,
                            width: 31,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            spacing: 2,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Lives In",
                                style: TextStyle(
                                  fontFamily: "nunito",
                                  fontWeight: FontWeight.w700,
                                  fontSize: 8,
                                  color: Color(0xff0289F2),
                                ),
                              ),
                              FittedBox(
                                child: Text(
                                  userController.livedInCountryName.value
                                      .toString(),
                                  style: TextStyle(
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
                  ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            if (!widget.myProfile)
              compare
                  ? CustomButton(
                      text: "Follow",
                      width: 230,
                      leading: "assets/icons/follow.svg",
                    )
                  : Container(
                      height: 40,
                      width: 230,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Color(0xffE3E3E3)),
                      ),
                      child: Row(
                        spacing: 12,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomSvg(
                            asset: "assets/icons/follow.svg",
                            color: Colors.black,
                          ),
                          Text(
                            "Following",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              color: Color(0xff090909),
                            ),
                          ),
                        ],
                      ),
                    ),
            const SizedBox(height: 24),
            Container(
              width: 145,
              height: 45,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    offset: Offset(0, 2),
                    blurRadius: 4,
                    color: Colors.black12,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () {
                        setState(() {
                          index = 0;
                        });
                      },
                      child: CustomSvg(
                        asset: "assets/icons/world.svg",
                        size: index == 0 ? 30 : 24,
                        color: index == 0
                            ? Color(0xff007AFF)
                            : Color(0x4a3C3C43),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () {
                        setState(() {
                          index = 1;
                        });
                      },
                      child: CustomSvg(
                        asset: "assets/icons/camera.svg",
                        size: index == 1 ? 30 : 24,
                        color: index == 1
                            ? Color(0xff007AFF)
                            : Color(0x4a3C3C43),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // const SizedBox(height: 28),
            index == 1
                ? _photosGrid()
                : Column(
                    children: [
                      Obx(
                        () => WorldMap(
                          myCountries: homeController.visitedCountries.toList(),
                        ),
                      ),
                      if (compare)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 22),
                          child: Row(
                            children: [
                              const SizedBox(width: 24),
                              Spacer(),
                              Container(
                                height: 14,
                                width: 14,
                                decoration: BoxDecoration(
                                  color: Color(0xffFC9300),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "My Countries",
                                style: TextStyle(
                                  fontFamily: "Nunito",
                                  fontSize: 8,
                                ),
                              ),
                              Spacer(),
                              Container(
                                height: 14,
                                width: 14,
                                decoration: BoxDecoration(
                                  color: Color(0xff6DA544),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Derek's Countries",
                                style: TextStyle(
                                  fontFamily: "nunito",
                                  fontSize: 8,
                                ),
                              ),
                              Spacer(),
                              Container(
                                height: 14,
                                width: 14,
                                decoration: BoxDecoration(
                                  color: Color(0xffFF73C7),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Common Countries",
                                style: TextStyle(
                                  fontFamily: "nunito",
                                  fontSize: 8,
                                ),
                              ),
                              Spacer(),
                              const SizedBox(width: 24),
                            ],
                          ),
                        ),
                      if (!widget.myProfile)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Compare",
                              style: TextStyle(
                                fontFamily: "nunito",
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: Color(0xff273430),
                              ),
                            ),
                            const SizedBox(width: 24),
                            CustomSwitch(
                              value: compare,
                              isOval: false,
                              color: Color(0xff007AFF),
                              onChange: () {
                                setState(() {
                                  compare = !compare;
                                });
                              },
                            ),
                          ],
                        ),
                      const SizedBox(height: 30),
                      Obx(
                        () => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 26),
                          child: Row(
                            spacing: 10,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              progressCard(
                                "Countries",
                                homeController.countriesVisited.value,
                                homeController.countriesTotal.value,
                              ),
                              progressCard(
                                "Continents",
                                homeController.continentsVisited.value,
                                homeController.continentsTotal.value,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsetsGeometry.symmetric(
                                vertical: 20,
                              ),
                              child: Text(
                                "Visited",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0xff273430),
                                ),
                              ),
                            ),
                            Obx(() {
                              final countryList = myController.visitedCountries;

                              if (countryList.isEmpty) {
                                return const Center(
                                  child: Text("No visited countries yet"),
                                );
                              }

                              return SizedBox(
                                height: 90,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: countryList.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (context, index) {
                                    return CountryWidget(
                                      countryCode: countryList[index],
                                      isSelected: false,
                                    );
                                  },
                                ),
                              );
                            }),

                            Padding(
                              padding: EdgeInsetsGeometry.symmetric(
                                vertical: 20,
                              ),
                              child: Text(
                                "Bucket List",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0xff273430),
                                ),
                              ),
                            ),
                            Obx(() {
                              final countryList =
                                  myController.bucketListCountries;

                              if (countryList.isEmpty) {
                                return const Center(
                                  child: Text("No bucket list countries yet"),
                                );
                              }

                              return SizedBox(
                                height: 90,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount:
                                      countryList.length +
                                      1, // +1 for Add button
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (context, index) {
                                    if (index < countryList.length) {
                                      return CountryWidget(
                                        countryCode: countryList[index],
                                        isSelected: false,
                                      );
                                    } else {
                                      // Add button
                                      return InkWell(
                                        onTap: () {
                                          setState(() {
                                            overlay = RecordACountry(
                                              onSubmit: (val) {
                                                setState(() {
                                                  overlay = null;
                                                });
                                              },
                                            );
                                          });
                                        },
                                        child: Container(
                                          height: 90,
                                          width: 90,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black12,
                                                blurRadius: 4,
                                                offset: Offset(2, 2),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: CustomSvg(
                                              asset: "assets/icons/add.svg",
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              );
                            }),
                            Padding(
                              padding: EdgeInsetsGeometry.symmetric(
                                vertical: 20,
                              ),
                              child: Text(
                                "Favourites",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0xff273430),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 90,
                              child: Obx(() {
                                final countryList =
                                    myController.favoriteCountries;
                                if (countryList.isEmpty) {
                                  return const Center(
                                    child: Text("No favorite countries yet"),
                                  );
                                }

                                return ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: countryList.length + 1,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (context, index) {
                                    if (index < countryList.length) {
                                      return CountryWidget(
                                        countryCode: countryList[index],
                                        isSelected: false,
                                      );
                                    } else {
                                      // Add button at the end
                                      return InkWell(
                                        onTap: () {
                                          setState(() {
                                            overlay = RecordACountry(
                                              onSubmit: (val) {
                                                setState(() {
                                                  overlay = null;
                                                });
                                              },
                                            );
                                          });
                                        },
                                        child: Container(
                                          height: 90,
                                          width: 90,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Center(
                                            child: CustomSvg(
                                              asset: "assets/icons/add.svg",
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                );
                              }),
                            ),

                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Container progressCard(String title, int value, int total) {
    double progress = total > 0 ? (value / total) * 100 : 0;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 14,
            color: Colors.black.withAlpha((7 * 2.55).toInt()),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xffFC9300),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                value.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                  height: 16 / 22,
                  color: Color(0xff273430),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "out of $total",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  height: 16 / 14,
                  color: Color(0xffAEAEAE),
                ),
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
                color: Color(0xffFC9300),
                backgroundColor: Color(0xffd9d9d9),
                strokeCap: StrokeCap.round,
                constraints: BoxConstraints(
                  minHeight: 48,
                  maxHeight: 48,
                  minWidth: 48,
                  maxWidth: 48,
                ),
              ),
              SizedBox(
                height: 38,
                width: 38,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "${progress.toInt()}%",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Color(0xff273430),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuButton<dynamic> actionButton() {
    return PopupMenuButton(
      onSelected: (value) {
        setState(() {
          enableBlur = false;
        });
        if (value == 0) {
          Get.to(() => ReportForm());
        }
      },
      onCanceled: () {
        setState(() {
          enableBlur = false;
        });
      },
      onOpened: () {
        setState(() {
          enableBlur = true;
        });
      },
      itemBuilder: (context) => <PopupMenuEntry>[
        PopupMenuItem<int>(
          value: 0,
          height: 25,
          child: Container(
            width: double.infinity,
            height: 25,
            padding: EdgeInsets.only(left: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Report',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 10,
                  color: Color(0xB81B1F26),
                ),
              ),
            ),
          ),
        ),
        PopupMenuItem(
          height: 7,
          enabled: false,
          child: Container(
            width: double.infinity,
            height: 1,
            color: Color(0xffc4c4c4),
          ),
        ),
        PopupMenuItem<int>(
          value: 1,
          height: 25,
          child: Container(
            width: double.infinity,
            height: 25,
            padding: EdgeInsets.only(left: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Block',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 10,
                  color: Color(0xB81B1F26),
                ),
              ),
            ),
          ),
        ),
      ],
      child: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Center(child: CustomSvg(asset: "assets/icons/three_dot.svg")),
      ),
    );
  }

  Widget _photosGrid() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Obx(() {
        if (userController.isLoading.value &&
            userController.userPhotos.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (userController.userPhotos.isEmpty) {
          return const Center(child: Text("No photos yet"));
        }

        final itemSize = MediaQuery.of(context).size.width / 3 - 1.5;
        return Wrap(
          spacing: 2,
          runSpacing: 2,
          children: userController.userPhotos.map((p) {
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
}

class GridThumb extends StatelessWidget {
  final String url;
  final double size;
  const GridThumb({super.key, required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    // If your CustomNetworkedImage supports a `url:` param, use it:
    return CustomNetworkedImage(url: url, radius: 0, height: size, width: size);

    // If not, comment the above and use:
    // return ClipRRect(
    //   borderRadius: BorderRadius.zero,
    //   child: Image.network(
    //     url,
    //     height: size,
    //     width: size,
    //     fit: BoxFit.cover,
    //   ),
    // );
  }
}
