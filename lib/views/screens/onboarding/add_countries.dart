import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/record_country_controller.dart';
import 'package:wanderlink/utils/app_constants.dart';
import 'package:wanderlink/views/base/country_widget.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_loading.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/custom_search_bar.dart';
import 'package:wanderlink/views/base/guide_widget.dart';
import 'package:wanderlink/views/screens/onboarding/friend_suggestions.dart';

class AddCountries extends StatefulWidget {
  const AddCountries({super.key});

  @override
  State<AddCountries> createState() => _AddCountriesState();
}

class _AddCountriesState extends State<AddCountries> {
  final RecordCountryController recordCountryController =
      Get.put(RecordCountryController());

  Map<String, List<CountryWidget>> countries = {};
  List<String> selected = [];
  bool isLoading = false;
  final double swipeThreshold = 20.0;
  double _initialX = 0;

  @override
  void initState() {
    super.initState();
    loadCountries();
  }

  void onSwipeLeft() {
    Get.to(() => FriendSuggestions(), transition: Transition.rightToLeft);
  }

  void onSwipeRight() {
    Get.back();
  }

  void loadCountries() async {
    setState(() {
      isLoading = true;
    });

    getCountries("");

    setState(() {
      isLoading = false;
    });
  }

  void onSubmit() {
    if (selected.isNotEmpty) {
      recordCountryController.submitCountries(selected);
      onSwipeLeft();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one country")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      hasAppbar: false,
      hasNavbar: false,
      bottomchild: [
        Obx(
              () => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: CustomButton(
                  isLoading: recordCountryController.isLoading.value,
                  text: "Next",
                  onTap: onSubmit,
                ),
              ),
            ),
      ],
      children: [
        Stack(
          children: [
            // Scrollable area
            Padding(
              padding: const EdgeInsets.only(bottom: 90), // space for button
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SafeArea(
                      child: GuideWidget(
                          text: "Click on the Countries to\nadd them!"),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: CustomSearchBar(
                        height: 60,
                        iconSize: 24,
                        onChanged: (val) => setState(() {
                          getCountries(val);
                        }),
                      ),
                    ),
                    const SizedBox(height: 10),
                    isLoading ? CustomLoading() : showCountries(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),

            // Fixed bottom button
            
          ],
        ),
      ],
    );
  }

  void getCountries(String? searchText) {
    List<CountryWidget> temp = [];
    temp.clear();
    temp.addAll([
      for (var i in AppConstants.countryNames.keys)
        if (AppConstants.countryNames[i]!.toLowerCase().contains(
          searchText?.toLowerCase() ?? "",
        ))
          CountryWidget(
            countryCode: i,
            isSelected: selected.contains(i),
            isVisited: selected.contains(i),
            onClick: () {
              setState(() {
                if (selected.contains(i)) {
                  selected.remove(i);
                } else {
                  selected.add(i);
                }
                getCountries(searchText);
              });
            },
          ),
    ]);
    temp.sort((a, b) {
      String first = a.countryName.toLowerCase();
      String second = b.countryName.toLowerCase();
      return first.compareTo(second);
    });

    String? start;
    countries.clear();
    for (int i = 0; i < temp.length; i++) {
      if (temp[i].countryName[0].toLowerCase() != start) {
        start = temp[i].countryName[0].toLowerCase();
        countries[start!] = [temp[i]];
      } else {
        countries[start!]!.add(temp[i]);
      }
    }
  }

  Widget showCountries() {
    return Column(
      children: [
        for (String start in countries.keys)
          Column(
            children: [
              if (countries[start]!.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 24,
                      top: 20,
                      bottom: 10,
                    ),
                    child: Text(
                      "#${start.toUpperCase()}",
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 18,
                        color: Color(0xff1C75BC),
                      ),
                    ),
                  ),
                ),
              for (int i = 0; i < (countries[start]!.length / 3).ceil(); i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 24),
                      countries[start]![(i * 3) + 0],
                      const Spacer(),
                      if (countries[start]!.length > (i * 3) + 1)
                        countries[start]![(i * 3) + 1]
                      else
                        const SizedBox(width: 90),
                      const Spacer(),
                      if (countries[start]!.length > (i * 3) + 2)
                        countries[start]![(i * 3) + 2]
                      else
                        const SizedBox(width: 90),
                      const SizedBox(width: 24),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
