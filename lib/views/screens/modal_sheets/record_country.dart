// lib/views/screens/modal_sheets/record_country.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/record_country_controller.dart';
import 'package:wanderlink/utils/custom_image_picker.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/base/simple_switch.dart';
import 'package:wanderlink/views/screens/explore/add_photo.dart';

import '../../../models/photo_model.dart';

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
            onChanged: (v) => controller.visited.value = v,
            activeColor: controller.visited.value == true
                ? const Color(0xff34C759).withAlpha((45 * 2.55).toInt())
                : const Color(0x1f767680),
          ),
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
            value: controller.bucketList.value,
            onChanged: (v) => controller.bucketList.value = v,
            activeColor: controller.bucketList.value == true
                ? const Color(0xff34C759).withAlpha((45 * 2.55).toInt())
                : const Color(0x1f767680),
          ),
          _buildSwitchRow(
            label: "Favourite",
            value: controller.favourite.value,
            onChanged: (v) => controller.favourite.value = v,
            activeColor: controller.favourite.value == true
                ? const Color(0xff34C759).withAlpha((45 * 2.55).toInt())
                : const Color(0x1f767680),
          ),
          _buildImageRow(context),
          CustomButton(
            isLoading: controller.isLoading.value,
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
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 17),
        ],
      ),
    );
  }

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
            Obx(
              () => Container(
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
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Color(0xff007AFF),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 17),
          ],
        ),
      ),
    );
  }

  /// 3 slots: tap → pick image → go to AddPhoto → get title & date → store in controller
  Widget _buildImageRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 16),
      child: Obx(
        () => Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(3, (index) {
            final meta = controller.photos[index];

            if (meta != null) {
              return InkWell(
                onTap: () async {
                  // Edit existing photo meta
                  final result = await Get.to<PhotoMeta>(
                    () => AddPhoto(initial: meta),
                  );
                  if (result != null) controller.setPhoto(index, result);
                },
                child: Stack(
                  children: [
                    CustomNetworkedImage(
                      file: meta.file,
                      width: 82,
                      height: 82,
                      radius: 20,
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => controller.removePhoto(index),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(2),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            // Empty slot → add a new photo with meta
            return InkWell(
              onTap: () async {
                final File? picked = await customImagePicker(
                  isCircular: false,
                  isSquared: false,
                );
                if (picked != null) {
                  final result = await Get.to<PhotoMeta>(
                    () => AddPhoto(initialFile: picked),
                  );
                  if (result != null) controller.setPhoto(index, result);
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
                    const SizedBox(height: 2),
                    CustomSvg(asset: "assets/icons/camera_outlined.svg"),
                    const SizedBox(height: 8),
                    const Text(
                      "Add Photo",
                      style: TextStyle(fontSize: 12, color: Color(0xff273430)),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
