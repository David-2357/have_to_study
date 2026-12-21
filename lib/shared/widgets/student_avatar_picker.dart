import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/errors/app_error_models.dart';
import '../../core/theme/app_color_theme.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import 'app_error_modal.dart';
import 'student_avatar.dart';

/// Shared bottom sheet for choosing initials, an academic preset avatar, or a custom image.
Future<void> showStudentAvatarPickerSheet({
  required BuildContext context,
  required String initials,
  required String? currentAvatarPath,
  required Future<void> Function(String? avatarPath) onSelected,
}) {
  final colors = context.colors;
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (sheetContext, scrollController) {
          final isInitialsSelected =
              currentAvatarPath == null || currentAvatarPath.isEmpty;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: ListView(
              controller: scrollController,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        sheetContext.l10n.profileAvatarPickerTitle,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: sheetContext.l10n.commonClose,
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color:
                          isInitialsSelected ? AppColors.primary : colors.border,
                      width: isInitialsSelected ? 2 : 1,
                    ),
                  ),
                  tileColor: isInitialsSelected
                      ? (colors.isDark
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.primaryLight.withValues(alpha: 0.4))
                      : colors.surface,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  title: Text(
                    sheetContext.l10n.profileUseInitialsTitle,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: colors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    sheetContext.l10n.profileUseInitialsSub(initials),
                    style: TextStyle(fontSize: 11, color: colors.textSecondary),
                  ),
                  trailing: isInitialsSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                          size: 22,
                        )
                      : null,
                  onTap: () async {
                    await onSelected(null);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  sheetContext.l10n.profileAcademicAvatarsHeader,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: colors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: kAvatarPresets.length,
                  itemBuilder: (gridCtx, index) {
                    final preset = kAvatarPresets[index];
                    final isSelected = currentAvatarPath == preset.key;

                    return GestureDetector(
                      onTap: () async {
                        await onSelected(preset.key);
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: preset.backgroundColor,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: AppColors.primary,
                                      width: 3,
                                    )
                                  : null,
                              boxShadow: [
                                if (isSelected)
                                  BoxShadow(
                                    color:
                                        AppColors.primary.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(
                                  preset.icon,
                                  color: preset.iconColor,
                                  size: 26,
                                ),
                                if (isSelected)
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 10,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            preset.localizedName(sheetContext.l10n),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.primary
                                  : colors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  sheetContext.l10n.profileCustomImageHeader,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: colors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      final List<PlatformFile> files;
                      try {
                        files = await FilePicker.pickFiles(
                          type: FileType.image,
                        );
                      } catch (e) {
                        throw AppException(
                          AppErrorCode.fil301,
                          origin: AppErrorOrigin.profile,
                          cause: e,
                        );
                      }
                      if (files.isEmpty) return;
                      final selectedPath = files.first.path;
                      if (selectedPath == null || selectedPath.isEmpty) {
                        throw const AppException(
                          AppErrorCode.fil302,
                          origin: AppErrorOrigin.profile,
                        );
                      }

                      final appDir = await getApplicationDocumentsDirectory();
                      final avatarsDir =
                          Directory(p.join(appDir.path, 'avatars'));
                      if (!await avatarsDir.exists()) {
                        await avatarsDir.create(recursive: true);
                      }
                      final ext = p.extension(selectedPath).isNotEmpty
                          ? p.extension(selectedPath)
                          : '.jpg';
                      final targetFile = File(
                        p.join(avatarsDir.path, 'profile_avatar$ext'),
                      );
                      await File(selectedPath).copy(targetFile.path);

                      await onSelected(targetFile.path);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    } catch (e, st) {
                      if (!sheetContext.mounted) return;
                      await AppErrorModal.showFromException(
                        sheetContext,
                        e,
                        st,
                        origin: AppErrorOrigin.profile,
                        fallbackCode: AppErrorCode.fil303,
                      );
                    }
                  },
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: Text(
                    sheetContext.l10n.profilePickDeviceImage,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.textPrimary,
                    side: BorderSide(color: colors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      );
    },
  );
}
