import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/utils/app_constants.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/country_widget.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/custom_search_bar.dart';
import 'package:wanderlink/views/screens/explore/country_details.dart';

class Explore extends StatefulWidget {
  final bool autoFocus;
  const Explore({super.key, this.autoFocus = false});

  @override
  State<Explore> createState() => _ExploreState();
}

class _ExploreState extends State<Explore> {
  final UserController userController = Get.find<UserController>();

  /// COMPLETE LIST OF ALL COUNTRIES (LOADED ONCE)
  List<CountryWidget> allCountries = [];

  /// FILTERED LIST BASED ON SEARCH
  List<CountryWidget> filteredCountries = [];

  /// GROUPED MAP FOR DISPLAY
  Map<String, List<CountryWidget>> groupedCountries = {};

  int sort = 2;
  bool blurEnabled = false;

  @override
  void initState() {
    super.initState();
    loadCountriesOnce(); // Load everything once
  }

  void loadCountriesOnce() {
    allCountries.clear();

    final visitedList = userController.visitedCountries.value!.map((e) => e).toList();

    for (var code in AppConstants.countryNames.keys) {
      allCountries.add(
        CountryWidget(
          countryCode: code,
          isSelected: false,
          isVisited: visitedList.contains(code),
          onClick: () => Get.to(() => CountryDetails(countryCode: code)),
        ),
      );
    }

    // SORT A–Z ONCE
    allCountries.sort(
      (a, b) => a.countryName.toLowerCase().compareTo(b.countryName.toLowerCase()),
    );

    // INITIAL FILTER = ALL
    filteredCountries = List.from(allCountries);

    groupCountries();
  }

  void onSearch(String query) {
    query = query.trim().toLowerCase();

    if (query.isEmpty) {
      filteredCountries = List.from(allCountries);
    } else {
      filteredCountries = allCountries.where(
        (c) => c.countryName.toLowerCase().contains(query),
      ).toList();
    }

    groupCountries();
    setState(() {});
  }

  void groupCountries() {
    groupedCountries.clear();

    for (var country in filteredCountries) {
      String letter = country.countryName.substring(0, 1).toUpperCase();

      if (!groupedCountries.containsKey(letter)) {
        groupedCountries[letter] = [];
      }

      groupedCountries[letter]!.add(country);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      enableBlur: blurEnabled,
      hasLeading: false,
      sidePadding: 0,
      tabIndex: 1,
      title: "Explore",
      trailing: sortButton(),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: CustomSearchBar(
            autoFocus: widget.autoFocus,
            onChanged: onSearch,
          ),
        ),
        showCountries(),
      ],
    );
  }

  PopupMenuButton<dynamic> sortButton() {
    return PopupMenuButton(
      onSelected: (value) {
        setState(() {
          sort = value;
          blurEnabled = false;

          if (value == 2) {
            // A-Z sort
            allCountries.sort((a, b) =>
                a.countryName.toLowerCase().compareTo(b.countryName.toLowerCase()));
          }

          // Future: continent sorting if needed
          filteredCountries = List.from(allCountries);
          groupCountries();
        });
      },
      onOpened: () => setState(() => blurEnabled = true),
      onCanceled: () => setState(() => blurEnabled = false),
      itemBuilder: (context) => <PopupMenuEntry>[
        PopupMenuItem<int>(
          value: 1,
          height: 25,
          enabled: false,
          child: Text(
            "Sort",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Color(0xB80078BC),
            ),
          ),
        ),
        PopupMenuItem<int>(
          value: 2,
          height: 25,
          child: Container(
            width: double.infinity,
            height: 25,
            padding: EdgeInsets.only(left: 6),
            decoration: BoxDecoration(
              color: sort == 2 ? Color(0xff2F80ED).withAlpha(25) : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'A-Z',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 10,
                  color: Color(0xB81B1F26),
                ),
              ),
            ),
          ),
        )
      ],
      child: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Center(child: CustomSvg(asset: "assets/icons/filter.svg")),
      ),
    );
  }

  Widget showCountries() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: groupedCountries.keys.map((letter) {
          final items = groupedCountries[letter]!;
      
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 24, top: 16, bottom: 20),
                  child: Text(
                    "#$letter",
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 18,
                      color: Color(0xff1C75BC),
                    ),
                  ),
                ),
      
              // ROWS OF 3 ITEMS PER ROW
              for (int i = 0; i < (items.length / 3).ceil(); i++)
                Padding(
                  padding: const EdgeInsets.only(left: 20,right: 20,bottom: 22),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      items[(i * 3)],
                      Spacer(),
                      if (items.length > (i * 3) + 1)
                        items[(i * 3) + 1]
                      else
                        SizedBox(width: 90),
                      Spacer(),
                      if (items.length > (i * 3) + 2)
                        items[(i * 3) + 2]
                      else
                        SizedBox(width: 90),
                    ],
                  ),
                )
            ],
          );
        }).toList(),
      ),
    );
  }
}
