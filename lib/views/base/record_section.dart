import 'package:flutter/material.dart';
import 'package:wanderlink/utils/custom_svg.dart';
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
  final VoidCallback onToggleVisited,
      onToggleBucket,
      onToggleFav,
      onToggleLived;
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  CustomSvg(asset: "assets/icons/edit_blue.svg"),
                  Text(
                    "Edit",
                    style: TextStyle(color: Color(0xb81B1F26), fontSize: 11),
                  ),
                ],
              ),
            ),
          ),

          // read-only preview
          IgnorePointer(
            child: Column(
              spacing: 10,
              children: [
                // _pill("Visited", visited, onToggleVisited),
                _buildSwitchRow(
                  label: "Visited",
                  value: false,
                  onChanged: (v) {},
                  activeColor: const Color(0x1f767680),
                ),
                // mini row (times visited + lived here)
                Padding(
                  padding: const EdgeInsets.only(
                    left: 7,
                    right: 7,
                    top: 2,
                    bottom: 4,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _buildTimesVisitedField()),
                      const SizedBox(width: 9),
                      Expanded(child: _buildLivedHereToggle()),
                    ],
                  ),
                ),
                _buildSwitchRow(
                  label: "Bucket List",
                  value: false,
                  onChanged: (v) {},
                  activeColor: const Color(0x1f767680),
                ),
                _buildSwitchRow(
                  label: "Favourite",
                  value: false,
                  onChanged: (v) {},
                  activeColor: const Color(0x1f767680),
                ),
                // _pill("Bucket List", bucket, onToggleBucket),
                // _pill("Favourite", fav, onToggleFav),

                // preview images row
                _buildImageRow(context),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchRow({
    required String label,
    required bool value,
    required Function(bool) onChanged,
    Color activeColor = const Color(0x1f767680),
  }) {
    return Container(
      height: 45,
      width: double.infinity,
      decoration: BoxDecoration(
        color: activeColor,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: [
          const SizedBox(width: 28),
          Text(
            label,
            style: const TextStyle(color: Colors.black, fontSize: 13),
          ),
          const Spacer(),
          SimpleSwitch(
            height: 19,
            width: 32,
            value: value,
            onChanged: () => onChanged(!value),
          ),
          const SizedBox(width: 28),
        ],
      ),
    );
  }

  Widget _buildImageRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(3, (index) {
          // Empty slot → add a new photo with meta
          return Container(
            height: 82,
            width: 82,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x4a3C3C43)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 2),
                CustomSvg(asset: "assets/icons/camera_outlined.svg"),
                const SizedBox(height: 8),
                const Text(
                  "Add Photo",
                  style: TextStyle(fontSize: 12, color: Color(0xff273430)),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }


  Widget _buildTimesVisitedField() {
    return Container(
      height: 35,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((90 * 2.55).toInt()),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Text(
            "Times Visited",
            style: TextStyle(color: Color(0xff273430), fontSize: 10),
          ),
          const Spacer(),
          Container(
            height: 22,
            width: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: const Color(0x4a3C3C43)),
            ),
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                isDense: true,
                isCollapsed: true,
                border: InputBorder.none,
              ),
              cursorColor: const Color(0xff007AFF),
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
              cursorHeight: 16,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 17),
        ],
      ),
    );
  }

  Widget _buildLivedHereToggle() {
    return Container(
      height: 35,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((90 * 2.55).toInt()),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Text(
            "Lived here",
            style: TextStyle(color: Color(0xff273430), fontSize: 10),
          ),
          const Spacer(),
          Container(
            height: 22,
            width: 22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: const Color(0x4a3C3C43)),
            ),
          ),
          const SizedBox(width: 17),
        ],
      ),
    );
  }
}
