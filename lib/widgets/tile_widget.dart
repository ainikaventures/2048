import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/tile_model.dart';
import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';

class TileWidget extends StatefulWidget {
  final TileModel tile;
  final double size;

  const TileWidget({super.key, required this.tile, required this.size});

  @override
  State<TileWidget> createState() => _TileWidgetState();
}

class _TileWidgetState extends State<TileWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );

    if (widget.tile.isNew) {
      _scaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
      );
      _controller.forward();
    } else if (widget.tile.isMerged) {
      _scaleAnim = TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.18), weight: 40),
        TweenSequenceItem(tween: Tween(begin: 1.18, end: 1.0), weight: 60),
      ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
      _controller.forward();
    } else {
      _scaleAnim = const AlwaysStoppedAnimation(1.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final imagePath = settings.tileImagePaths[widget.tile.value];
    final bg = AppColors.tileBackground(widget.tile.value);
    final fg = AppColors.tileForeground(widget.tile.value);
    final radius = BorderRadius.circular(widget.size * 0.12);

    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (_, child) => Transform.scale(
        scale: _scaleAnim.value,
        child: child,
      ),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: radius,
        ),
        clipBehavior: Clip.antiAlias,
        child: imagePath != null
            ? Image.file(
                File(imagePath),
                fit: BoxFit.cover,
                errorBuilder: (context, e, s) => _numberContent(fg),
              )
            : _numberContent(fg),
      ),
    );
  }

  Widget _numberContent(Color fg) {
    final v = widget.tile.value;
    final fontSize = v >= 1024
        ? widget.size * 0.28
        : v >= 100
            ? widget.size * 0.33
            : widget.size * 0.40;

    return Center(
      child: Text(
        '$v',
        style: GoogleFonts.spaceGrotesk(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }
}
