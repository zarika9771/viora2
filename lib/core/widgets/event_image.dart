import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:viora/core/theme/app_colors.dart';

class EventImage extends StatefulWidget {
  const EventImage({super.key, required this.path, this.fit = BoxFit.cover});

  final String path;
  final BoxFit fit;

  @override
  State<EventImage> createState() => _EventImageState();
}

class _EventImageState extends State<EventImage> {
  Uint8List? _bytes;
  String? _decodedForPath;
  bool _decodeError = false;

  @override
  void initState() {
    super.initState();
    _decodeIfNeeded();
  }

  @override
  void didUpdateWidget(covariant EventImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _decodeIfNeeded();
    }
  }

  void _decodeIfNeeded() {
    if (!widget.path.startsWith('base64:')) return;
    if (widget.path == _decodedForPath) return; // уже декодировано — не трогаем

    try {
      _bytes = base64Decode(widget.path.substring(7));
      _decodedForPath = widget.path;
      _decodeError = false;
    } catch (_) {
      _bytes = null;
      _decodeError = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.path;

    if (path.startsWith('base64:')) {
      if (_decodeError || _bytes == null) {
        return _errorPlaceholder();
      }
      return Image.memory(
        _bytes!,
        fit: widget.fit,
        gaplessPlayback: true, // не даёт картинке пропадать при пересборке
      );
    }

    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: widget.fit,
        gaplessPlayback: true,
      );
    }

    if (kIsWeb) {
      return Image.network(
        path,
        fit: widget.fit,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => _errorPlaceholder(),
      );
    }

    return Image.file(
      File(path),
      fit: widget.fit,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => _errorPlaceholder(),
    );
  }

  Widget _errorPlaceholder() {
    return Container(color: AppColors.bgLevel2);
  }
}