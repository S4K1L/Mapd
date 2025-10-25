import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/utils/app_icons.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_modal_sheet.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/custom_search_bar.dart';
import 'package:wanderlink/views/base/progress_bar.dart';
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
    super.initState();
    userController.getInfo();
    controller.fetchTravelStats();
    controller.fetchContinents();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => CustomModalSheet(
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
              child: ProgressBar(
                progress:
                    controller.countriesVisited.value /
                    controller.countriesTotal.value,
              ),
            ),
            Expanded(
              child: WorldMap(
                myCountries: controller.visitedCountries.toList(),
              ),
            ),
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
                Obx(() {
                  final continents = controller.continents;

                  if (continents.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      controller: ScrollController(initialScrollOffset: 1000),
                      itemBuilder: (context, index) {
                        final continent = continents[index % continents.length];
                        final name = continent["name"];
                        final population = continent["population"];
                        final area = continent["area_sq_km"];

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: progressCard(
                            name,
                            population, // just example values — you can replace
                            area,
                          ),
                        );
                      },
                    ),
                  );

                  // return SingleChildScrollView(
                  //   clipBehavior: Clip.none,
                  //   scrollDirection: Axis.horizontal,
                  //   child: Row(
                  //     spacing: 10,
                  //     children: continents.map((continent) {
                  //       final name = continent["name"];
                  //       final population = continent["population"];
                  //       final area = continent["area_sq_km"];

                  //       return progressCard(
                  //         name,
                  //         population, // just example values — you can replace
                  //         area,
                  //       );
                  //     }).toList(),
                  //   ),
                  // );
                }),
                const SizedBox(height: 20),
              ],
            ),
            if (widget.demo) const SizedBox(height: 70),
          ],
        ),
      ),
    );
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
}
