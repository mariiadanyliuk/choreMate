import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_modal.dart';

/// Ready-to-use HTTPS portraits offered in the profile photo picker.
///
/// They are plain Unsplash links, so nothing has to be uploaded or stored
/// locally — the chosen URL is written straight to Firebase Authentication.
const List<String> presetAvatarUrls = <String>[
  'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=300&q=80',
  'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=300&q=80',
  'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80',
  'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=300&q=80',
  'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=300&q=80',
  'https://images.unsplash.com/photo-1527980965255-d3b416303d12?auto=format&fit=crop&w=300&q=80',
  'https://images.unsplash.com/photo-1544725176-7c40e5a71c5e?auto=format&fit=crop&w=300&q=80',
  'https://images.unsplash.com/photo-1552374196-c4e7ffc6e126?auto=format&fit=crop&w=300&q=80',
];

/// Opens the avatar picker and returns the chosen HTTPS URL, or null when the
/// user closes the dialog without a selection.
Future<String?> showAvatarPicker(BuildContext context, {String? selectedUrl}) {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (BuildContext dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(16),
        child: AppModal(
          title: 'Фото профілю',
          subtitle: 'Оберіть одне з готових фото',
          width: 520,
          bodyPadding: const EdgeInsets.all(24),
          onClose: () => Navigator.of(dialogContext).pop(),
          child: _AvatarGrid(selectedUrl: selectedUrl),
        ),
      );
    },
  );
}

class _AvatarGrid extends StatelessWidget {
  const _AvatarGrid({this.selectedUrl});

  final String? selectedUrl;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final String url in presetAvatarUrls)
          _AvatarOption(
            url: url,
            selected: url == selectedUrl,
            onTap: () => Navigator.of(context).pop(url),
          ),
      ],
    );
  }
}

class _AvatarOption extends StatelessWidget {
  const _AvatarOption({
    required this.url,
    required this.selected,
    required this.onTap,
  });

  static const double _size = 72;

  final String url;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Фото профілю',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: _size,
          height: _size,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.borderSoft,
              width: selected ? 2 : 0.8,
            ),
          ),
          child: ClipOval(
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const ColoredBox(
                color: AppColors.primarySoft,
                child: Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.faint,
                  size: 28,
                ),
              ),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const ColoredBox(color: AppColors.primarySoft);
              },
            ),
          ),
        ),
      ),
    );
  }
}
