import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/media_capture_models.dart';
import '../../l10n/generated/app_localizations.dart';

/// Mandatory manual crop screen shared by Windows, Linux, and Android
/// (`docs/architecture/ATTACHMENTS_AND_STORAGE.md`).
///
/// Intentionally exposes only Cancel and Crop & Confirm (no raw-save bypass).
class ImageCropScreen extends StatefulWidget {
  const ImageCropScreen({
    super.key,
    required this.imageBytes,
    required this.preset,
    this.title,
  });

  final Uint8List imageBytes;
  final MediaPreset preset;
  final String? title;

  /// Pushes the crop screen and returns cropped bytes, or `null` if cancelled.
  static Future<Uint8List?> show(
    BuildContext context, {
    required Uint8List imageBytes,
    required MediaPreset preset,
    String? title,
  }) =>
      Navigator.of(context).push<Uint8List>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => ImageCropScreen(
            imageBytes: imageBytes,
            preset: preset,
            title: title,
          ),
        ),
      );

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  final _controller = CropController();
  bool _isCropping = false;

  void _confirmCrop() {
    if (_isCropping) return;
    setState(() => _isCropping = true);
    _controller.crop();
  }

  void _onCropped(CropResult result) {
    if (!mounted) return;
    switch (result) {
      case CropSuccess(:final croppedImage):
        Navigator.of(context).pop(croppedImage);
      case CropFailure():
        setState(() => _isCropping = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.mediaCropFailed)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? l10n.mediaCropTitle),
        leading: IconButton(
          tooltip: l10n.cancel,
          onPressed: _isCropping ? null : () => Navigator.of(context).pop(),
          icon: const BackButtonIcon(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FilledButton(
              onPressed: _isCropping ? null : _confirmCrop,
              child: _isCropping
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(l10n.mediaCropConfirm),
            ),
          ),
        ],
      ),
      body: ColoredBox(
        color: theme.colorScheme.surfaceContainerHighest,
        child: SafeArea(
          child: Crop(
            image: widget.imageBytes,
            controller: _controller,
            aspectRatio: widget.preset.aspectRatio,
            onCropped: _onCropped,
            baseColor: theme.colorScheme.surfaceContainerHighest,
            maskColor: Colors.black.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}

