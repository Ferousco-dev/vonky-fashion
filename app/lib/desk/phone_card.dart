import 'package:flutter/widgets.dart';

import '../core/app_links.dart';
import '../core/brand/colors.dart';
import 'qr_box.dart';

/// The code to scan to get Vonky on a phone. Sits low in the sidebar.
class PhoneCard extends StatelessWidget {
  const PhoneCard({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: VonkyColors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const QrBox(downloadPage, size: 64),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'On your phone',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: VonkyColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Scan to get it',
                maxLines: 1,
                style: TextStyle(fontSize: 12.5, color: VonkyColors.muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
