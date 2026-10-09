import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';

/// Opens a share sheet. Since no share/url-launcher package is installed,
/// "sharing" copies a link to the clipboard and shows a confirmation —
/// this is a safe placeholder to swap for share_plus later.
Future<void> showShareSheet(BuildContext context, {required String title}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => _ShareSheet(title: title),
  );
}

class _ShareSheet extends StatelessWidget {
  final String title;
  const _ShareSheet({required this.title});

  static const _options = [
    (icon: Icons.link_rounded, label: 'Copy link', color: AppColors.primary),
    (icon: Icons.chat_bubble_rounded, label: 'WhatsApp', color: Color(0xFF25D366)),
    (icon: Icons.facebook_rounded, label: 'Facebook', color: Color(0xFF1877F2)),
    (icon: Icons.email_rounded, label: 'Email', color: AppColors.info),
    (icon: Icons.more_horiz_rounded, label: 'More', color: AppColors.lightTextSecondary),
  ];

  void _handleTap(BuildContext context, String label) {
    Navigator.pop(context);

    if (label == 'Copy link') {
      final fakeLink = 'https://reviewbox.app/r/${title.hashCode.abs()}';
      Clipboard.setData(ClipboardData(text: fakeLink));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link copied to clipboard')),
      );
      return;
    }

    // TODO: wire real sharing via share_plus / url_launcher once added.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing via $label is not wired up yet.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.fromLTRB(
              20, 14, 20, 20 + MediaQuery.of(context).padding.bottom),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withValues(alpha: 0.88),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 18),
              Text('Share "$title"',
                  style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _options.map((o) {
                  return GestureDetector(
                    onTap: () => _handleTap(context, o.label),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: o.color.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(o.icon, color: o.color, size: 26),
                        ),
                        const SizedBox(height: 8),
                        Text(o.label, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
