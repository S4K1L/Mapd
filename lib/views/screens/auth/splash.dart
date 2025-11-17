import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/screens/auth/login.dart';
import 'package:wanderlink/views/screens/home/home.dart';

import '../../../controllers/auth_controller.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final duration = Duration(seconds: 2);
  final AuthController controller = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: duration);

    _animation = Tween<double>(begin: 0, end: 1).animate(_controller)
      ..addListener(() {
        setState(() {});
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          verifyToken();
        }
      });

    _controller.forward();
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void verifyToken() async {
    bool isVerified = await controller.previouslyLoggedIn();
    if (isVerified) {
      Get.offAll(() => Home());
    } else {
      Get.offAll(() => Login());
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            "assets/images/bg2.png",
            height: MediaQuery.of(context).size.height,
            fit: BoxFit.fitHeight,
          ),
          Column(
            children: [
              Spacer(flex: 2),
              Hero(
                tag: "logo",
                child: CustomSvg(asset: "assets/icons/logo.svg"),
              ),
              Spacer(flex: 3),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    height: 15,
                    width: MediaQuery.of(context).size.width / 2,
                    padding: EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: LinearProgressIndicator(
                      value: _animation.value,
                      color: Color(0xffFC9300),
                      backgroundColor: Color(
                        0xffFC9300,
                      ).withAlpha((17 * 2.55).toInt()),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
