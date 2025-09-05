import 'package:flutter/material.dart';

class CustomBoolSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChange; // ← takes bool
  final Color color;
  final bool isOval;

  const CustomBoolSwitch({
    super.key,
    required this.value,
    required this.onChange,
    this.color = const Color(0xff5CF198),
    this.isOval = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChange(!value), // ← send next state
      borderRadius: BorderRadius.circular(99),
      child: SizedBox( // give Stack explicit size
        width: 33,
        height: 18,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 11,
              width: 33,
              decoration: BoxDecoration(
                color: value ? color : const Color(0xff777777),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              right: value ? 0 : null,
              left: value ? null : 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 18,
                width: isOval ? 22 : 18,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: isOval
                      ? const BorderRadius.horizontal(
                    left: Radius.elliptical(11, 9),
                    right: Radius.elliptical(11, 9),
                  )
                      : BorderRadius.circular(99),
                  border: Border.all(
                    width: 2,
                    color: value ? color : const Color(0xff777777),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
