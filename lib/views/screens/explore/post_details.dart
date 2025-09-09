import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/views/screens/settings/report_form.dart';

class PostDetails extends StatefulWidget {
  final Map<String, dynamic> photo; // full photo object
  const PostDetails({super.key, required this.photo});

  @override
  State<PostDetails> createState() => _PostDetailsState();
}

class _PostDetailsState extends State<PostDetails> {
  bool enableBlur = false;

  @override
  Widget build(BuildContext context) {
    final photo = widget.photo;
    final String url = photo['url'] ?? '';
    final String title = photo['title'] ?? '';
    final int month = photo['month'] ?? 0;
    final int year = photo['year'] ?? 0;

    // Optional formatting
    final String monthName = _monthName(month);

    return CustomScaffold(
      enableBlur: enableBlur,
      tabIndex: 2,
      trailing: actionButton(),
      children: [
        // User row (replace with real user/country data later if available)
        Row(
          spacing: 10,
          children: [
            const SizedBox(width: 10),
            ProfilePicture(
              image: "https://thispersondoesnotexist.com", // placeholder
              borderWidth: 0,
              size: 40,
            ),
            Text(
              "Traveler",
              style: TextStyle(
                fontSize: 11,
                color: Colors.black.withAlpha((65 * 2.55).toInt()),
              ),
            ),
            const Text(
              "|",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w300,
                color: Color(0xffB3B3B3),
              ),
            ),
            Text(
              photo['country']?.toUpperCase() ?? "Unknown",
              style: const TextStyle(fontSize: 11, color: Colors.black),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Actual photo
        CustomNetworkedImage(
          url: url,
          width: MediaQuery.of(context).size.width,
          fit: BoxFit.fitWidth,
          radius: 0,
        ),

        const SizedBox(height: 12),

        // Caption (title)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            title.isNotEmpty ? title : "No caption",
            style: const TextStyle(fontSize: 14, color: Colors.black),
          ),
        ),

        const SizedBox(height: 6),

        // Date
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              "$monthName $year",
              style: const TextStyle(fontSize: 14, color: Color(0xB81B1F26)),
            ),
          ),
        ),
      ],
    );
  }

  PopupMenuButton<dynamic> actionButton() {
    return PopupMenuButton(
      onSelected: (value) {
        setState(() {
          enableBlur = false;
        });
        if (value == 0) {
          Get.to(() => const ReportForm(isPost: true));
        }
      },
      onCanceled: () {
        setState(() {
          enableBlur = false;
        });
      },
      onOpened: () {
        setState(() {
          enableBlur = true;
        });
      },
      color: Colors.white,
      shadowColor: Colors.black,
      borderRadius: BorderRadius.circular(10),
      itemBuilder: (context) => <PopupMenuEntry>[
        PopupMenuItem<int>(
          value: 0,
          height: 25,
          child: Container(
            width: double.infinity,
            height: 25,
            padding: const EdgeInsets.only(left: 6),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Report',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  color: Color(0xB81B1F26),
                ),
              ),
            ),
          ),
        ),
      ],
      child: Container(
        height: 48,
        width: 48,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Center(child: CustomSvg(asset: "assets/icons/three_dot.svg")),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      "", "January", "February", "March", "April", "May", "June",
      "July", "August", "September", "October", "November", "December"
    ];
    return (month > 0 && month <= 12) ? months[month] : "";
  }
}
