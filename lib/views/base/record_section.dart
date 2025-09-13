import 'package:flutter/material.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/base/simple_switch.dart';
import 'package:wanderlink/views/screens/modal_sheets/record_country.dart';

class RecordSection extends StatelessWidget {
  const RecordSection({
    super.key,
    required this.countryCode,
    required this.visited,
    required this.bucket,
    required this.fav,
    required this.lived,
    required this.onToggleVisited,
    required this.onToggleBucket,
    required this.onToggleFav,
    required this.onToggleLived,
    required this.showOverlay,
  });

  final String countryCode;
  final bool visited, bucket, fav, lived;
  final VoidCallback onToggleVisited, onToggleBucket, onToggleFav, onToggleLived;
  final void Function(Widget overlay) showOverlay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        spacing: 18,
        children: [
          GestureDetector(
            onTap: () => showOverlay(
              Padding(
                padding: const EdgeInsets.only(top: 33, left: 40, right: 40),
                child: RecordCountry(
                  selectedCountry: countryCode,
                  onSubmit: () => showOverlay.call(SizedBox()),
                ),
              ),
            ),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  CustomSvg(asset: "assets/icons/edit_blue.svg"),
                  Text("Edit", style: TextStyle(color: Color(0xb81B1F26), fontSize: 11)),
                ],
              ),
            ),
          ),

          // read-only preview
          IgnorePointer(
            child: Column(
              spacing: 10,
              children: [
                _pill("Visited", visited, onToggleVisited, accent: const Color(0xff34C759)),
                // mini row (times visited + lived here)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: _timesVisitedField()),
                      const SizedBox(width: 10),
                      Expanded(child: _livedHere(lived, onToggleLived)),
                    ],
                  ),
                ),
                _pill("Bucket List", bucket, onToggleBucket),
                _pill("Favourite", fav, onToggleFav),

                // preview images row
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Row(
                    spacing: 20,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomNetworkedImage(randomSeed: "country1", height: 50, width: 80),
                      CustomNetworkedImage(randomSeed: "country2", height: 50, width: 80),
                      CustomNetworkedImage(randomSeed: "country3", height: 50, width: 80),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String text, bool value, VoidCallback onChanged, {Color accent = const Color(0xff767680)}) {
    return Container(
      height: 35,
      width: double.infinity,
      decoration: BoxDecoration(color: accent.withAlpha((45 * 2.55).toInt()), borderRadius: BorderRadius.circular(99)),
      child: Row(
        children: [
          const SizedBox(width: 28),
          Text(text, style: const TextStyle(color: Colors.black, fontSize: 13)),
          const Spacer(),
          SimpleSwitch(value: value, onChanged: onChanged),
          const SizedBox(width: 28),
        ],
      ),
    );
  }

  Widget _timesVisitedField() {
    return Container(
      height: 25,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((90 * 2.55).toInt()),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 17),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Times Visited", style: TextStyle(color: Color(0xff273430), fontSize: 10)),
            Container(
              height: 16,
              width: 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: const Color(0x4a3C3C43)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _livedHere(bool lived, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 25,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha((90 * 2.55).toInt()),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            const Text("Lived here", style: TextStyle(color: Color(0xff273430), fontSize: 10)),
            const Spacer(),
            Container(
              height: 16,
              width: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: lived ? const Color(0xff007AFF) : const Color(0x4a3C3C43)),
              ),
              child: Center(
                child: lived
                    ? const Icon(Icons.check_rounded, size: 16, color: Color(0xff007AFF))
                    : const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 17),
          ],
        ),
      ),
    );
  }
}
