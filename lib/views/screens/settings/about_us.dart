import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';

class AboutUs extends StatefulWidget {
  const AboutUs({super.key});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  final UserController controller = Get.put(UserController());

  String des = "";
  String story = "";

  @override
  void initState() {
    super.initState();
    _loadAboutUs();
  }

  Future<void> _loadAboutUs() async {
    final result = await controller.getAllData("about-us/");
    final data = await controller.getAllData("our-story/");
    setState(() {
      des = result;
      story = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: "About Us",
      hasNavbar: false,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  offset: Offset(0, 4),
                  blurRadius: 10,
                  color: Colors.black.withAlpha((12 * 2.55).toInt()),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "About Us",
                  style: TextStyle(
                    fontFamily: "Roboto",
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Color(0xff1C75BC),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  des.isNotEmpty ? des : "Loading...",
                  style: TextStyle(fontSize: 13, color: Color(0xff929292)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  offset: Offset(0, 4),
                  blurRadius: 10,
                  color: Colors.black.withAlpha((12 * 2.55).toInt()),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Our story",
                  style: TextStyle(
                    fontFamily: "Roboto",
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Color(0xff1C75BC),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                    story.isNotEmpty ? story : "Loading...",
                  style: TextStyle(fontSize: 13, color: Color(0xff929292)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
