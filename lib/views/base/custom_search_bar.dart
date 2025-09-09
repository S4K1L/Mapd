import 'package:flutter/material.dart';
import 'package:wanderlink/utils/app_icons.dart';
import 'package:wanderlink/utils/custom_svg.dart';

class CustomSearchBar extends StatelessWidget {
  final String? hintText;
  final double height;
  final double iconSize;
  final bool autoFocus;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final VoidCallback? onClear;

  const CustomSearchBar({
    super.key,
    this.hintText,
    this.height = 46,
    this.iconSize = 19,
    this.autoFocus = false,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasText = controller?.text.isNotEmpty ?? false;

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(230),
        borderRadius: BorderRadius.circular(99),
        boxShadow: const [
          BoxShadow(
            blurRadius: 24,
            offset: Offset(0, 4),
            color: Color.fromARGB(59, 0, 0, 0),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              autofocus: autoFocus,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: hintText ?? "Search...",
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: Color(0xffACACAC),
                  fontWeight: FontWeight.w400,
                ),
              ),
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 15,
                color: Colors.black,
              ),
            ),
          ),
          // Clear button if text exists
          if (hasText && onClear != null)
            GestureDetector(
              onTap: onClear,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Icon(Icons.close, size: iconSize, color: Colors.grey),
              ),
            ),
          CustomSvg(
            asset: AppIcons.search,
            size: iconSize,
            color: const Color(0xff1C75BC),
          ),
        ],
      ),
    );
  }
}
