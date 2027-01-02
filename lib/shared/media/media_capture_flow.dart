import 'dart:typed_data';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/result.dart';
import '../../core/storage/media_capture_models.dart';
import '../../core/storage/media_capture_service.dart';
import '../../core/sync/sync_metadata.dart';
import '../../l10n/generated/app_localizations.dart';
import 'image_crop_screen.dart';

/// Shared helper executing pick/capture → mandatory crop → compress → persist.
///
/// On Windows/Linux (`supportsCamera == false`), opens the file picker directly.
/// On Android/iOS, prompts the user to choose Camera or Gallery first.
Future<SavedMediaAttachment?> pickCropAndSaveMedia(
  BuildContext context, {
  required MediaCaptureService service,
  required MediaPreset preset,
  required ActingContext actor,
  required String ownerType,
  required String ownerId,
  required String purpose,
  bool branchScoped = true,
  String? cropTitle,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final MediaSourceKind? source;

  if (service.supportsCamera) {
    source = await showModalBottomSheet<MediaSourceKind>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.mediaChooseSourceTitle,
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(LucideIcons.camera),
              title: Text(l10n.mediaCameraOption),
              onTap: () => Navigator.pop(sheetContext, MediaSourceKind.camera),
            ),
            ListTile(
              leading: const Icon(LucideIcons.image),
              title: Text(l10n.mediaGalleryOption),
              onTap: () => Navigator.pop(sheetContext, MediaSourceKind.gallery),
            ),
          ],
        ),
      ),
    );
  } else {
    source = MediaSourceKind.gallery;
  }

  if (source == null || !context.mounted) return null;

  final pickResult = await service.pickImageBytes(source: source);
  if (!context.mounted) return null;

  final rawBytes = switch (pickResult) {
    Success(:final data) => data,
    Failure() => null,
  };
  if (pickResult is Failure) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.mediaPickFailed)),
    );
    return null;
  }
  if (rawBytes == null) return null;

  final Uint8List? croppedBytes = await ImageCropScreen.show(
    context,
    imageBytes: rawBytes,
    preset: preset,
    title: cropTitle,
  );
  if (croppedBytes == null || !context.mounted) return null;

  final saveResult = await service.saveCompressedImage(
    croppedBytes: croppedBytes,
    preset: preset,
    actor: actor,
    ownerType: ownerType,
    ownerId: ownerId,
    purpose: purpose,
    branchScoped: branchScoped,
  );
  if (!context.mounted) return null;

  switch (saveResult) {
    case Success(:final data):
      return data;
    case Failure():
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.mediaPickFailed)),
      );
      return null;
  }
}

