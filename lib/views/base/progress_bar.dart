import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/app_icons.dart';
import '../../utils/custom_svg.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.progress, // 0.0 → 1.0
    this.height = 22,
  });

  final double progress;
  final double? height;

  static const _peach  = Color(0xFFFFE4D4);
  static const _orange = Color(0xFFFC9300);

  @override
  Widget build(BuildContext context) {
    // sanitize + clamp
    double p = (progress.isNaN || !progress.isFinite) ? 0.0 : progress.clamp(0.0, 1.0);

    // visual constants from the screenshot
    const barHeight     = 22.0;
    const barBorder     = 4.0;   // white border around the bar
    const fillHeight    = 12.0;  // orange fill height
    const knobSize      = 34.0;  // % pill + earth size
    const pillRing      = 2.0;   // orange ring width
    const rightCapOver  = -2.0;  // tiny overhang to match mock

    // insets so orange fill doesn't kiss the white border,
    // tuned to the mock
    const insetLeft  = 6.0;
    const insetRight = 10.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalW   = constraints.maxWidth;
        final totalH   = math.max(height ?? barHeight, knobSize);
        final usableW  = math.max(0.0, totalW - insetLeft - insetRight);
        final fillW    = usableW * p;

        // place the % pill CENTERED on the end of the fill, clamped inside track
        final pillLeft = (insetLeft + fillW) - (knobSize / 2);
        final clampedPillLeft = pillLeft.clamp(
          -2.0,                      // slight negative like the mock at tiny progress
          totalW - knobSize + 2.0,   // small slack on the right
        );

        // integer like the image (no decimals, never > 100)
        final percentText = "${(p * 100).floor().clamp(0, 100)}%";

        return SizedBox(
          height: totalH,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              // background track
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  height: barHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _peach,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: barBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

              // orange fill (exact pixel width)
              Positioned(
                left: insetLeft,
                right: insetRight + (usableW - fillW),
                // vertically center inside the track
                top: (totalH - fillHeight) / 2,
                height: fillHeight,
                child: Container(
                  decoration: BoxDecoration(
                    color: _orange,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),

              // right earth cap (peach with white border)
              Positioned(
                right: rightCapOver,
                top: (totalH - knobSize) / 2,
                child: Container(
                  height: knobSize,
                  width: knobSize,
                  decoration: BoxDecoration(
                    color: _peach,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: barBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(child: CustomSvg(asset: AppIcons.earth)),
                ),
              ),

              // % pill (white with orange outer ring)
              Positioned(
                left: clampedPillLeft,
                top: (totalH - knobSize) / 2,
                child: Container(
                  height: knobSize,
                  width: knobSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: _orange, width: pillRing),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: SizedBox(
                      height: knobSize - 8, // breathing room inside the ring
                      width: knobSize - 8,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          percentText, // exact 10% for 0.10
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w900,
                            fontSize: 12, // wrapped by FittedBox for safety
                            color: Colors.black,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
