import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/utils/app_icons.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_modal_sheet.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/custom_search_bar.dart';
import 'package:wanderlink/views/base/world_map.dart';
import 'package:wanderlink/views/screens/explore/explore.dart';
import 'package:wanderlink/views/screens/home/world_summery.dart';
import 'package:wanderlink/controllers/home_controller.dart';
import '../modal_sheets/record_a_country.dart';

class Home extends StatefulWidget {
  final bool demo;
  const Home({super.key, this.demo = false});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final HomeController controller = Get.put(HomeController());
  final UserController userController = Get.put(UserController());
  Widget? overlay;


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    userController.getInfo();
    controller.fetchTravelStats();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => CustomModalSheet(
      overlay: overlay,
      showModal: overlay != null,
      onTapOutside: () {
        setState(() {
          overlay = null;
        });
      },
      child: CustomScaffold(
        isScrollable: false,
        hasLeading: false,
        hasNavbar: !widget.demo,
        showLogo: true,
        leading: GestureDetector(
          onTap: () {
            Get.to(() => WorldSummery());
          },
          child: CustomSvg(asset: "assets/icons/share.svg"),
        ),
        trailing: GestureDetector(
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
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(200),
              border: Border.all(color: Colors.white.withAlpha(50)),
              shape: BoxShape.circle,
            ),
            child: Center(child: CustomSvg(asset: AppIcons.addNew)),
          ),
        ),
        sidePadding: 0,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: GestureDetector(
              onTap: () {
                Get.off(() => Explore(autoFocus: true));
              },
              child: AbsorbPointer(child: CustomSearchBar()),
            ),
          ),
          const SizedBox(height: 35),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: progressBar(
                controller.countriesVisited.value /
                    controller.countriesTotal.value),
          ),
          Expanded(
              child: WorldMap(myCountries: controller.visitedCountries.toList())),
          Column(
            children: [
              SingleChildScrollView(
                clipBehavior: Clip.none,
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 10,
                  children: [
                    progressCard(
                      "Countries",
                      controller.countriesVisited.value,
                      controller.countriesTotal.value,
                    ),
                    progressCard(
                      "Continents",
                      controller.continentsVisited.value,
                      controller.continentsTotal.value,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SingleChildScrollView(
                clipBehavior: Clip.none,
                scrollDirection: Axis.horizontal,
                controller: ScrollController(
                  initialScrollOffset: MediaQuery.of(context).size.width / 5,
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    progressCard(
                      "Asia",
                      controller.perContinent["Asia"]?["visited"] ?? 0,
                      controller.perContinent["Asia"]?["total"] ?? 1,
                    ),
                    progressCard(
                      "Europe",
                      controller.perContinent["Europe"]?["visited"] ?? 0,
                      controller.perContinent["Europe"]?["total"] ?? 1,
                    ),
                    progressCard(
                      "Africa",
                      controller.perContinent["Africa"]?["visited"] ?? 0,
                      controller.perContinent["Africa"]?["total"] ?? 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
          if (widget.demo) const SizedBox(height: 70),
        ],
      ),
    ));
  }

  Container progressCard(String title, int value, int total) {
    // Prevent division by zero and invalid values
    double progress = (total > 0) ? (value / total) * 100 : 0;
    progress = progress.isFinite ? progress : 0;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 15),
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


  Stack progressBar(double progress) {
    // Ensure progress is valid: clamp between 0.0 and 1.0
    progress = (progress.isNaN || progress.isInfinite) ? 0.0 : progress.clamp(0.0, 1.0);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.centerLeft,
      children: [
        // Background bar
        Container(
          height: 22,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Color(0xffFFE4D4),
            border: Border.all(color: Colors.white, width: 4),
            borderRadius: BorderRadius.circular(99),
          ),
        ),

        // Filled progress
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress,
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: Color(0xffFC9300),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),

        // Earth icon at the end
        Positioned(
          right: 0,
          child: Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Center(child: CustomSvg(asset: AppIcons.earth)),
          ),
        ),

        // Progress circle indicator
        Padding(
          padding: const EdgeInsets.only(left: 21),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Center(
                  child: Container(
                    height: 26,
                    width: 26,
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(width: 2, color: Color(0xffFC9300)),
                    ),
                    child: FittedBox(
                      child: Text(
                        "${(progress * 100).toInt()}%",
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w900,
                          fontSize: 8,
                          color: Colors.black
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

}



