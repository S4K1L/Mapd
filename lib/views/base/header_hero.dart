import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:wanderlink/utils/custom_svg.dart';

class CountryHeaderHero extends StatelessWidget {
  const CountryHeaderHero({
    super.key,
    required this.carouselIndex,
    required this.onBack,
    required this.onForward,
    required this.flagAssetBuilder,
  });

  final int carouselIndex;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final String Function() flagAssetBuilder;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height / 3.75,
          width: MediaQuery.of(context).size.width,
          child: CachedNetworkImage(
            imageUrl:
                "https://picsum.photos/seed/country$carouselIndex/800/600",
            fit: BoxFit.cover,
            progressIndicatorBuilder: (_, __, ___) => const Center(
              child: CircularProgressIndicator(color: Color(0xff007AFF)),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).viewPadding.top + 44,
          bottom: 0,
          left: 26,
          right: 26,
          child: Row(
            children: [
              _ArrowBtn(onTap: onBack),
              const Spacer(),
              _ArrowBtn(isForward: true, onTap: onForward),
            ],
          ),
        ),
        // FLAG BUBBLE
        Positioned(
          bottom: -40,
          left: 0,
          right: 0,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF6DC3F2), Color(0xFF0289F2)],
                  ),
                ),
              ),
              Container(
                height: 70,
                width: 70,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4), // fixed type
                    child: CustomSvg(
                      asset: flagAssetBuilder(), // dynamic (Obx in parent)
                      width: 52,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArrowBtn extends StatelessWidget {
  const _ArrowBtn({this.isForward = false, required this.onTap});
  final bool isForward;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: 0.50,
        child: Container(
          height: 24,
          width: 24,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: Center(
            child: Icon(
              isForward
                  ? Icons.arrow_forward_ios_rounded
                  : Icons.arrow_back_ios_new_rounded,
              color: const Color(0xff130F26),
              size: 16,
            ),
          ),
        ),
      ),
    );
  }
}
