import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/utils/custom_image_picker.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/base/simple_switch.dart';
import 'package:wanderlink/views/screens/explore/add_photo.dart';
import '../../../controllers/record_country_controller.dart';

class RecordCountry extends StatelessWidget {
  final void Function() onSubmit;
  final String? selectedCountry;

  RecordCountry({super.key, required this.onSubmit, this.selectedCountry});

  final RecordCountryController controller = Get.put(RecordCountryController());

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Column(
        spacing: 10,
        children: [
          _buildSwitchRow(
            label: "Visited",
            value: controller.visited.value,
            onChanged: (val) => controller.visited.value = val,
            activeColor: const Color(0xff34C759).withAlpha((45 * 2.55).toInt()),
          ),
          Padding(
            padding:
            const EdgeInsets.only(left: 7, right: 7, top: 2, bottom: 4),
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
            value: controller.bucketList.value,
            onChanged: (val) => controller.bucketList.value = val,
          ),
          _buildSwitchRow(
            label: "Favourite",
            value: controller.favourite.value,
            onChanged: (val) => controller.favourite.value = val,
          ),
          _buildImagePickerRow(),
          CustomButton(
            text: "Update",
            onTap: () async {
              await controller.submitCountry(selectedCountry!);
              onSubmit();
            },
          ),
        ],
      ),
    );
  }

  /// Reusable Switch Row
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
          Text(label, style: const TextStyle(color: Colors.black, fontSize: 13)),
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

  /// Times Visited input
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
            width: 22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: const Color(0x4a3C3C43)),
            ),
            child: Center(
              child: TextField(
                controller: controller.visitedCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  isDense: true,
                  isCollapsed: true,
                  border: InputBorder.none,
                ),
                cursorColor: const Color(0xff007AFF),
                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                cursorHeight: 16,
              ),
            ),
          ),
          const SizedBox(width: 17),
        ],
      ),
    );
  }

  /// Lived Here Checkbox-style toggle
  Widget _buildLivedHereToggle() {
    return GestureDetector(
      onTap: () => controller.livedHere.value = !controller.livedHere.value,
      child: Container(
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
                border: Border.all(
                  color: controller.livedHere.value
                      ? const Color(0xff007AFF)
                      : const Color(0x4a3C3C43),
                ),
              ),
              child: controller.livedHere.value
                  ? const Icon(Icons.check_rounded,
                  size: 16, color: Color(0xff007AFF))
                  : null,
            ),
            const SizedBox(width: 17),
          ],
        ),
      ),
    );
  }

  /// Images + Add Photo buttons
  Widget _buildImagePickerRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (int i = 0; i < controller.images.length; i++)
            InkWell(
              onTap: () async {
                File? temp =
                await customImagePicker(isCircular: false, isSquared: false);
                if (temp != null) {
                  Get.to(() => AddPhoto(image: temp));
                  controller.images[i] = temp;
                }
              },
              child: CustomNetworkedImage(
                file: controller.images[i],
                width: 80,
                height: 50,
              ),
            ),
          for (int i = 0; i < 3 - controller.images.length; i++)
            InkWell(
              onTap: () async {
                File? temp =
                await customImagePicker(isCircular: false, isSquared: false);
                if (temp != null) {
                  Get.to(() => AddPhoto(image: temp));
                  controller.images.add(temp);
                }
              },
              child: Container(
                height: 82,
                width: 82,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0x4a3C3C43)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomSvg(asset: "assets/icons/camera_outlined.svg"),
                    const SizedBox(height: 8),
                    const Text(
                      "Add Photo",
                      style: TextStyle(fontSize: 12, color: Color(0xff273430)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
