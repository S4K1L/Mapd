import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/country_details_controller.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/views/base/custom_modal_sheet.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';

import '../../base/friends_section.dart';
import '../../base/header_hero.dart';
import '../../base/posts_section.dart';
import '../../base/profile_section.dart';
import '../../base/record_section.dart';
import '../../base/tabs_bar.dart';
import '../../base/title_meta.dart';

class CountryDetails extends StatefulWidget {
  final String countryCode;
  const CountryDetails({super.key, required this.countryCode});

  @override
  State<CountryDetails> createState() => _CountryDetailsState();
}

class _CountryDetailsState extends State<CountryDetails> {
  final CountryDetailsController c = Get.put(CountryDetailsController());
  final UserController userController = Get.find<UserController>();

  int _carouselIndex = 0;
  int _tabIndex = 1;
  int _postsIndex = 0;
  Widget? _overlay;

  // local toggles for Record preview
  bool visited = false;
  bool bucket = false;
  bool fav = false;
  bool lived = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      c.load(widget.countryCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomModalSheet(
      overlay: _overlay,
      showModal: _overlay != null,
      onTapOutside: () => setState(() => _overlay = null),
      child: CustomScaffold(
        hasAppbar: false,
        sidePadding: 0,
        floatingBackButton: true,
        tabIndex: 1,
        children: [
          // HEADER IMAGE + FLAG
          CountryHeaderHero(
            carouselIndex: _carouselIndex,
            backgroundImage: userController.photos,
            onBack: () => setState(() => _carouselIndex = (_carouselIndex - 1).clamp(0, 999)),
            onForward: () => setState(() => _carouselIndex++),
            flagAssetBuilder: () => c.flagAsset,
          ),
          const SizedBox(height: 50),

          // TITLE + META
          Obx(
                () => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: TitleMetaRow(
                countryName: c.countryName.value.isEmpty
                    ? widget.countryCode.toUpperCase()
                    : c.countryName.value,
                continent: c.continent.value.isEmpty ? "—" : c.continent.value,
                // Provide "visited by" avatars for THIS country using Friend → Map adapter
                visitedFriendsProvider: () => c
                    .friendsHaving('visited', c.code.value)
                    .map((f) => {'profile_pic': f.profilePic})
                    .toList(),
              ),
            ),
          ),

          // TABS
          const SizedBox(height: 10),
          TabsBar(
            items: const ["Record", "Country Profile", "Friends", "Posts"],
            index: _tabIndex,
            onChanged: (i) => setState(() => _tabIndex = i),
          ),

          const SizedBox(height: 20),

          // SECTIONS
          if (_tabIndex == 0)
            RecordSection(
              countryCode: widget.countryCode,
              visited: visited,
              bucket: bucket,
              fav: fav,
              lived: lived,
              onToggleVisited: () => setState(() => visited = !visited),
              onToggleBucket: () => setState(() => bucket = !bucket),
              onToggleFav: () => setState(() => fav = !fav),
              onToggleLived: () => setState(() => lived = !lived),
              showOverlay: (overlay) => setState(() => _overlay = overlay),
            ),

          if (_tabIndex == 1) ProfileSection(controller: c),

          if (_tabIndex == 2)
            FriendsSection(
              controller: c,
              countryCode: widget.countryCode,
            ),

          if (_tabIndex == 3)
            PostsSection(
              userController: userController,
              index: _postsIndex,
              onChanged: (i) => setState(() => _postsIndex = i),
            ),
        ],
      ),
    );
  }
}
