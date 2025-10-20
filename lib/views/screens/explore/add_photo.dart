import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../models/photo_model.dart';

class AddPhoto extends StatefulWidget {
  final File? initialFile;
  final PhotoMeta? initial;

  const AddPhoto({super.key, this.initialFile, this.initial})
    : assert(initialFile != null || initial != null);

  @override
  State<AddPhoto> createState() => _AddPhotoState();
}

class _AddPhotoState extends State<AddPhoto> {
  late File image;
  final captionCtrl = TextEditingController();
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      image = widget.initial!.file;
      captionCtrl.text = widget.initial!.title;
      selectedDate =
          _parseYearMonth(widget.initial!.yearMonth) ?? DateTime.now();
    } else {
      image = widget.initialFile!;
    }
  }

  DateTime? _parseYearMonth(String ym) {
    try {
      final parts = ym.split('-');
      return DateTime(int.parse(parts[0]), int.parse(parts[1]), 1);
    } catch (_) {
      return null;
    }
  }

  String get monthLabel => DateFormat('MMM').format(selectedDate);
  String get yearLabel => DateFormat('yyyy').format(selectedDate);
  String get yearMonthApi =>
      DateFormat('yyyy-MM').format(selectedDate); // <-- matches Postman

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      hasNavbar: false,
      hasAppbar: true,
      trailing: IconButton(
        onPressed: () {
          Get.back();
        },
        icon: CircleAvatar(
          radius: 25,
          backgroundColor: Colors.white,
          child: Icon(Icons.delete, color: Colors.red),
        ),
      ),
      appbarPadding: false,
      children: [
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 42),
          child: Text(
            "Add a caption and month/year for this memory.",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xff65758C),
              height: 26 / 13,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.width,
          ),
          child: CustomNetworkedImage(file: image, radius: 0),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 42),
          child: Container(
            constraints: const BoxConstraints(minHeight: 70),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha((70 * 2.55).toInt()),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: TextField(
                controller: captionCtrl,
                decoration: const InputDecoration(
                  hintText: "Add a caption...",
                  hintStyle: TextStyle(fontSize: 10, color: Color(0xb81B1F26)),
                  border: InputBorder.none,
                ),
                maxLines: 3,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 78),
          child: GestureDetector(
            onTap: () {
              showCupertinoModalPopup(
                context: context,
                builder: (_) => CupertinoActionSheet(
                  title: const Text('Select Date'),
                  actions: [
                    SizedBox(
                      height: 200,
                      child: CupertinoDatePicker(
                        mode: CupertinoDatePickerMode.monthYear,
                        initialDateTime: selectedDate,
                        onDateTimeChanged: (d) =>
                            setState(() => selectedDate = d),
                      ),
                    ),
                  ],
                  cancelButton: CupertinoActionSheetAction(
                    child: const Text('Done'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              );
            },
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha((70 * 2.55).toInt()),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    monthLabel,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0x4a3C3C43),
                    ),
                  ),
                  const CustomSvg(
                    asset: "assets/icons/arrow_down.svg",
                    color: Color(0xB2AEAEAE),
                  ),
                  Text(
                    "|",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black.withAlpha((8 * 2.55).toInt()),
                    ),
                  ),
                  Text(
                    yearLabel,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0x4a3C3C43),
                    ),
                  ),
                  const CustomSvg(
                    asset: "assets/icons/arrow_down.svg",
                    color: Color(0xB2AEAEAE),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60),
            child: CustomButton(
              text: "Save",
              onTap: () {
                final meta = PhotoMeta(
                  file: image,
                  title: captionCtrl.text.trim(),
                  yearMonth: yearMonthApi,
                );
                Get.back(result: meta);
              },
            ),
          ),
        ),
      ],
    );
  }
}
