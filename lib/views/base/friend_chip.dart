import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FriendChip extends StatelessWidget {
  const FriendChip({
    super.key,
    required this.data,
    required this.displayName,
    required this.resolveMedia,
    required this.initials,
  });

  final Map<String, dynamic> data;
  final String displayName;
  final String? Function(dynamic path) resolveMedia;
  final String Function(String name) initials;

  @override
  Widget build(BuildContext context) {
    final name = displayName;
    final pic = resolveMedia(data['profile_pic']);

    return Column(
      children: [
        Container(
          height: 54,
          width: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFFE4D4),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: pic == null
                ? Center(
                    child: Text(
                      initials(name),
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  )
                : Image.network(
                    pic,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(
                        initials(name),
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 70,
          child: Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}
