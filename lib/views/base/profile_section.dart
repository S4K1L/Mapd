import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/country_details_controller.dart';

class ProfileSection extends StatelessWidget {
  const ProfileSection({super.key, required this.controller});
  final CountryDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final info = {
        "Constituent Of": controller.constituentOf.value.isEmpty
            ? "—"
            : controller.constituentOf.value,
        "Region / Territory Of": controller.region.value.isEmpty
            ? "—"
            : controller.region.value,
        "Capital City": controller.capital.value.isEmpty
            ? "—"
            : controller.capital.value,
        "Continent": controller.continent.value.isEmpty
            ? "—"
            : controller.continent.value,
        "Neighbouring Countries": controller.neighboursText,
        "Official Language": controller.officialLanguage.value.isEmpty
            ? "—"
            : controller.officialLanguage.value,
        "Population": controller.populationText,
        "Status": controller.status.value.isEmpty
            ? "—"
            : controller.status.value,
      };

      if (controller.isLoading.value && controller.countryName.value.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(24.0),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      return Column(
        children: [
          for (var e in info.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    e.key,
                    style: const TextStyle(
                      color: Color(0xff0078BC),
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      e.value,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xff273430),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            height: 1,
            color: const Color(0xffC4C4C4),
          ),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 27),
            child: Text(
              "Nestled in the Pyrenees between France and Spain, Andorra is one of Europe's smallest countries. Known for its ski resorts, tax-free shopping, and Romanesque churches, it’s a blend of Catalan culture and mountain charm. The official language is Catalan. Despite its size, Andorra maintains a high quality of life and robust tourism.",
            ),
          ),
          const SizedBox(height: 30),
        ],
      );
    });
  }
}
