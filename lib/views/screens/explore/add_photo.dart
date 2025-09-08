import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:flutter/cupertino.dart'; // Import Cupertino widgets
import 'package:intl/intl.dart'; // Import intl package

class AddPhoto extends StatefulWidget {
  final File image;
  const AddPhoto({super.key, required this.image});

  @override
  _AddPhotoState createState() => _AddPhotoState();
}

class _AddPhotoState extends State<AddPhoto> {
  DateTime _selectedDate = DateTime.now();  // Store the selected date
  String _selectedMonth = '';  // Store the selected month (formatted)
  String _selectedYear = '';   // Store the selected year

  @override
  void initState() {
    super.initState();
    // Initialize the selected month and year
    _selectedMonth = DateFormat('MMM').format(_selectedDate); // Format as 3-letter month
    _selectedYear = _selectedDate.year.toString();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      hasNavbar: false,
      appbarPadding: false,
      children: [
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 42),
          child: Text(
            "To make this photo even more of a memory, you can add a caption and even a date and/ year",
            textAlign: TextAlign.center,
            style: TextStyle(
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
          child: CustomNetworkedImage(file: widget.image, radius: 0),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 42),
          child: Container(
            constraints: BoxConstraints(minHeight: 70),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha((70 * 2.55).toInt()),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Add a caption...",
                  hintStyle: TextStyle(fontSize: 10, color: Color(0xb81B1F26)),
                  border: InputBorder.none,
                ),
                maxLines: 3,
                style: TextStyle(fontSize: 14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 78),
          child: GestureDetector(
            onTap: () {
              // Show CupertinoDatePicker
              showCupertinoModalPopup(
                context: context,
                builder: (BuildContext context) {
                  return CupertinoActionSheet(
                    title: const Text('Select Date'),
                    actions: <Widget>[
                      SizedBox(
                        height: 200,
                        child: CupertinoDatePicker(
                          mode: CupertinoDatePickerMode.date,
                          initialDateTime: _selectedDate,
                          onDateTimeChanged: (DateTime newDate) {
                            setState(() {
                              _selectedDate = newDate;
                              // Update the selected month and year
                              _selectedMonth = DateFormat('MMM').format(newDate); // Format as 3-letter month
                              _selectedYear = newDate.year.toString();
                            });
                          },
                        ),
                      ),
                    ],
                    cancelButton: CupertinoActionSheetAction(
                      child: const Text('Done'),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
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
                    _selectedMonth,  // Display selected month (3-letter abbreviation)
                    style: TextStyle(fontSize: 10, color: Color(0x4a3C3C43)),
                  ),
                  CustomSvg(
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
                    _selectedYear,  // Display selected year
                    style: TextStyle(fontSize: 10, color: Color(0x4a3C3C43)),
                  ),
                  CustomSvg(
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
                Get.back();
              },
            ),
          ),
        ),
      ],
    );
  }
}
