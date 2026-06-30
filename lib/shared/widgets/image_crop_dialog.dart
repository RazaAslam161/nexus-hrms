import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/theme/app_colors.dart';
import 'gradient_button.dart';

/// Shows a square crop editor for [bytes] and returns the cropped avatar
/// encoded as a PNG base64 data URL (or `null` if cancelled).
///
/// Pan freely (drag with mouse or finger) on both axes, zoom with a pinch or
/// the slider. The full source image is kept, so you can reposition to reveal
/// any part of it — nothing is pre-cropped.
Future<String?> showImageCropDialog(BuildContext context, Uint8List bytes) {
  return showDialog<String?>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ImageCropDialog(bytes: bytes),
  );
}

class _ImageCropDialog extends StatefulWidget {
  final Uint8List bytes;
  const _ImageCropDialog({required this.bytes});

  @override
  State<_ImageCropDialog> createState() => _ImageCropDialogState();
}

class _ImageCropDialogState extends State<_ImageCropDialog> {
  final _boundaryKey = GlobalKey();

  static const double _cropSize = 280;
  static const double _outputSize = 320;
  static const double _maxScale = 4;

  // Base (cover) size of the image so its smaller side exactly fills the square.
  double _baseW = _cropSize;
  double _baseH = _cropSize;

  double _scale = 1; // 1 == cover
  double _gestureStartScale = 1;
  Offset _offset = Offset.zero; // pan, in viewport pixels (0,0 == centered)

  bool _ready = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  Future<void> _decode() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.bytes);
      final frame = await codec.getNextFrame();
      final w = frame.image.width.toDouble();
      final h = frame.image.height.toDouble();
      frame.image.dispose();
      final aspect = (h == 0) ? 1.0 : w / h;
      if (aspect >= 1) {
        // Landscape: height fills, width overflows.
        _baseH = _cropSize;
        _baseW = _cropSize * aspect;
      } else {
        // Portrait: width fills, height overflows.
        _baseW = _cropSize;
        _baseH = _cropSize / aspect;
      }
    } catch (_) {
      _baseW = _cropSize;
      _baseH = _cropSize;
    }
    if (mounted) setState(() => _ready = true);
  }

  Offset _clamp(Offset o) {
    final maxX = (((_baseW * _scale) - _cropSize) / 2).clamp(
      0.0,
      double.infinity,
    );
    final maxY = (((_baseH * _scale) - _cropSize) / 2).clamp(
      0.0,
      double.infinity,
    );
    return Offset(o.dx.clamp(-maxX, maxX), o.dy.clamp(-maxY, maxY));
  }

  void _onScaleStart(ScaleStartDetails d) {
    _gestureStartScale = _scale;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    setState(() {
      _scale = (_gestureStartScale * d.scale).clamp(1.0, _maxScale);
      _offset = _clamp(_offset + d.focalPointDelta);
    });
  }

  void _setScale(double s) {
    setState(() {
      _scale = s;
      _offset = _clamp(_offset);
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final boundary =
          _boundaryKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: _outputSize / _cropSize);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      final dataUrl =
          'data:image/png;base64,${base64Encode(data.buffer.asUint8List())}';
      if (mounted) Navigator.of(context).pop(dataUrl);
    } catch (_) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Adjust your photo',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Drag to move · pinch or use the slider to zoom',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
            ),
            const SizedBox(height: 18),
            Center(
              child: GestureDetector(
                onScaleStart: _ready && !_saving ? _onScaleStart : null,
                onScaleUpdate: _ready && !_saving ? _onScaleUpdate : null,
                child: ClipOval(
                  child: SizedBox(
                    width: _cropSize,
                    height: _cropSize,
                    child: RepaintBoundary(
                      key: _boundaryKey,
                      child: ClipRect(
                        child: ColoredBox(
                          color: Colors.black,
                          child: _ready
                              ? OverflowBox(
                                  maxWidth: double.infinity,
                                  maxHeight: double.infinity,
                                  child: Transform.translate(
                                    offset: _offset,
                                    child: SizedBox(
                                      width: _baseW * _scale,
                                      height: _baseH * _scale,
                                      child: Image.memory(
                                        widget.bytes,
                                        fit: BoxFit.fill,
                                        gaplessPlayback: true,
                                      ),
                                    ),
                                  ),
                                )
                              : const Center(
                                  child: SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      valueColor: AlwaysStoppedAnimation(
                                        AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.zoom_out_rounded,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primary,
                      thumbColor: AppColors.primary,
                      inactiveTrackColor: AppColors.border,
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 14,
                      ),
                    ),
                    child: Slider(
                      value: _scale.clamp(1.0, _maxScale),
                      min: 1,
                      max: _maxScale,
                      onChanged: (_ready && !_saving) ? _setScale : null,
                    ),
                  ),
                ),
                const Icon(
                  Icons.zoom_in_rounded,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GradientButton(
                    label: _saving ? 'Saving…' : 'Use photo',
                    icon: Icons.check_rounded,
                    isLoading: _saving,
                    onPressed: (_saving || !_ready) ? null : _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
