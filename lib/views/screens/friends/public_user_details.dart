import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/friend_and_followers_controller.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/country_widget.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/views/base/world_map.dart';
import 'package:wanderlink/views/screens/explore/post_details.dart';
import 'package:wanderlink/views/screens/friends/inbox.dart';
import 'package:wanderlink/views/screens/settings/report_form.dart';
import '../../../controllers/my_countries_controller.dart';
import '../../../controllers/public_user_controller.dart';
import '../../../controllers/user_controller.dart';
import '../../../utils/show_snackbar.dart';
import '../../base/custom_button.dart';
import '../../base/custom_switch.dart';

class PublicUserDetails extends StatefulWidget {
  final String userId;
  final bool? friend;

  const PublicUserDetails({
    super.key,
    required this.userId,
    this.friend = false,
  });

  @override
  State<PublicUserDetails> createState() => _PublicUserDetailsState();
}

class _PublicUserDetailsState extends State<PublicUserDetails> {
  final PublicUserController controller = Get.put(PublicUserController());
  final MyCountriesController myCountriesController = Get.put(
    MyCountriesController(),
  );
  final FriendsAndFollowersController friendController = Get.put(
    FriendsAndFollowersController(),
  );
  List<String> get myCountries =>
      myCountriesController.travelLists.value?.visitedCountries ?? [];

  List<String> get otherCountries => controller.visitedCountries.toList();

  List<String> get commonCountries =>
      myCountries.where((c) => otherCountries.contains(c)).toList();

  int tab = 0;
  bool compare = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadAll(widget.userId);
      myCountriesController.fetchTravelData(
        Get.find<UserController>().userInfo.value!.id.toString(),
      ); // my countries
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      hasNavbar: false,
      hasLeading: true,
      tabIndex: 2,
      appbarPadding: true,
      trailing: Row(
        children: [
          GestureDetector(
            onTap: () async {
              int id = int.parse(widget.userId);

              // Wait for API result
              final res = await controller.createThread(id);

              debugPrint("threadId response: $res");

              if (res == null) {
                debugPrint("Error: threadId is null");
                return;
              }

              int threadId = int.parse(res.toString());
              debugPrint("Parsed threadId: $threadId");

              Get.to(
                () => Inbox(
                  threadId: threadId,
                  username: controller.user.value!["username"].split(" ").first,
                ),
              );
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
          SizedBox(width: 10),
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: PopupMenuButton<int>(
              icon: CustomSvg(asset: "assets/icons/three_dot.svg"),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              onSelected: (value) {
                if (value == 1) {
                  int id = int.parse(widget.userId);
                  String userFullName = controller.user.value!["full_name"]
                      .split(" ")
                      .first;
                  String userName = controller.user.value!["username"]
                      .split(" ")
                      .first;
                  String userImage = controller.user.value!["profile_pic"];
                  Get.to(
                    () => ReportForm(
                      reportedUserId: id,
                      reportedUserImage: userImage,
                      reportedUserName: userName,
                      reporteduserFullName: userFullName,
                    ),
                  );
                  // showReportUserSheet(context, reportedUserId: id);
                } else if (value == 2) {
                  if (widget.friend == true) {
                    friendController.blockUser(int.parse(widget.userId));
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 1, child: Text("Report")),
                // if(widget.friend == true) PopupMenuItem(value: 2, child: Text("Unfriend")),
                if (widget.friend == true)
                  PopupMenuItem(value: 2, child: Text("Block")),
              ],
            ),
          ),
        ],
      ),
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
          final id = (data['id'] ?? 0).toString();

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
                          fullName.isNotEmpty
                              ? fullName.split(" ").first
                              : (username.isNotEmpty ? username : "User"),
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
                  Obx(
                    () => _infoPill(
                      code: countryCode,
                      labelTop: "From",
                      name: controller.fromCountryName.value.toString(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Obx(
                    () => _infoPill(
                      code: livesInCode,
                      labelTop: "Lives In",
                      name: controller.livesInCountryName.value.toString(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (widget.friend == false)
                Obx(
                  () => CustomButton(
                    onTap: () async {
                      controller.success.value = await friendController
                          .sendFollowRequest(widget.userId);
                    },
                    text: controller.success.value ? 'Requested' : "Follow",
                    isDisabled: controller.success.value,
                    width: MediaQuery.of(context).size.width / 1.63,
                    leading: "assets/icons/follow.svg",
                  ),
                ),
              const SizedBox(height: 24),

              // Two-icon tabs (world / camera)
              Container(
                width: 145,
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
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
                        onTap: () => setState(() => tab = 0),
                        child: CustomSvg(
                          asset: "assets/icons/world.svg",
                          size: tab == 0 ? 30 : 24,
                          color: tab == 0
                              ? const Color(0xff007AFF)
                              : const Color(0x4a3C3C43),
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
                          color: tab == 1
                              ? const Color(0xff007AFF)
                              : const Color(0x4a3C3C43),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (tab == 1) _photosGrid() else _mapAndStats(id, fullName),
            ],
          );
        }),
      ],
    );
  }

  Widget _infoPill({
    required String code,
    required String labelTop,
    required String name,
  }) {
    if (code.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 38,
      width: 145,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: CustomSvg(
              asset: "assets/flags/$code.svg",
              height: 21,
              width: 31,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  labelTop,
                  style: const TextStyle(
                    fontFamily: "nunito",
                    fontWeight: FontWeight.w700,
                    fontSize: 8,
                    color: Color(0xff0289F2),
                  ),
                ),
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

  Widget _mapAndStats(String id, String fullName) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Obx(() {
          return Column(
            children: [
              WorldMap(
                myCountries: compare ? myCountries : [],
                otherCountries: otherCountries,
              ),
              const SizedBox(height: 30),
              if (compare)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 22,
                    left: 24,
                    right: 24,
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 24),
                      _legendDot(Color(0xffFC9300), "My Countries"),
                      Spacer(),
                      _legendDot(
                        Color(0xff6DA544),
                        "${fullName.split(" ").first}'s Countries",
                      ),
                      Spacer(),
                      _legendDot(Color(0xffFF73C7), "Common Countries"),
                      const SizedBox(width: 24),
                    ],
                  ),
                ),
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
              const SizedBox(height: 16),
              Padding(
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
              ),
            ],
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

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          height: 14,
          width: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontFamily: "Nunito",
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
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
                itemBuilder: (_, i) =>
                    CountryWidget(countryCode: codes[i], isSelected: false),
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
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 14,
            color: Colors.black.withAlpha(18),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xffFC9300),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "$value",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                  height: 16 / 22,
                  color: Color(0xff273430),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "out of $total",
                style: const TextStyle(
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
                    style: const TextStyle(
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

  Future<void> showReportUserSheet(
    BuildContext context, {
    required int reportedUserId,
  }) async {
    final reasonCtrl = TextEditingController(text: "misinformation");
    final detailsCtrl = TextEditingController();

    bool submitting = false;

    await showCupertinoModalPopup<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AnimatedPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: CupertinoActionSheet(
                title: const Text('Report user'),
                message: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'Reason',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    CupertinoTextField(
                      controller: reasonCtrl,
                      placeholder: 'e.g. misinformation, spam, harassment',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Details',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    CupertinoTextField(
                      controller: detailsCtrl,
                      placeholder: 'Add more context so our team can verify…',
                      maxLines: 5,
                    ),
                  ],
                ),
                actions: [
                  CupertinoActionSheetAction(
                    isDefaultAction: true,
                    onPressed: () async {
                      if (submitting) return;

                      final reason = reasonCtrl.text.trim();
                      final details = detailsCtrl.text.trim();

                      if (reason.isEmpty || details.isEmpty) {
                        // Use your existing snackbar helper if you prefer:
                        customSnackBar(
                          "Missing info",
                          "Please provide both reason and details.",
                        );
                        return;
                      }

                      setState(() => submitting = true);
                      final ok = await friendController.reportUserApi(
                        reportedUserId: reportedUserId,
                        reason: reason,
                        details: details,
                      );
                      setState(() => submitting = false);

                      if (ok) {
                        customSnackBar(
                          "Report sent",
                          "Thanks for letting us know.",
                        );
                        // ignore: use_build_context_synchronously
                        Navigator.of(ctx).pop(true);
                      } else {
                        customSnackBar(
                          "Error",
                          "Could not send report. Please try again.",
                        );
                      }
                    },
                    child: submitting
                        ? const CupertinoActivityIndicator()
                        : const Text('Submit'),
                  ),
                ],
                cancelButton: CupertinoActionSheetAction(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  isDestructiveAction: false,
                  child: const Text('Cancel'),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
