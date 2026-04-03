import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _SettingsHeader()),
            SliverToBoxAdapter(child: const SizedBox(height: 8)),
            SliverToBoxAdapter(child: _ThemeSection(settings: settings)),
            SliverToBoxAdapter(child: const SizedBox(height: 8)),
            SliverToBoxAdapter(child: _BackgroundSection(settings: settings)),
            SliverToBoxAdapter(child: const SizedBox(height: 8)),
            SliverToBoxAdapter(child: _TileIconsSection(settings: settings)),
            SliverToBoxAdapter(child: const SizedBox(height: 24)),
            SliverToBoxAdapter(child: _ResetButton(settings: settings)),
            SliverToBoxAdapter(child: const SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _GridIcon(),
          const SizedBox(width: 10),
          Text('SETTINGS', style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          Icon(Icons.settings_outlined,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(100)),
        ],
      ),
    );
  }
}

class _GridIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: GridView.count(
        crossAxisCount: 2,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        children: List.generate(
          4,
          (_) => Container(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final String? trailing;

  const _SectionCard(
      {required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withAlpha(120),
                        letterSpacing: 1.2,
                      ),
                ),
                if (trailing != null) ...[
                  const Spacer(),
                  Text(
                    trailing!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          letterSpacing: 1.0,
                        ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

// ─── Theme ───────────────────────────────────────────────────────────────────

class _ThemeSection extends StatelessWidget {
  final SettingsProvider settings;
  const _ThemeSection({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'THEME',
      child: _SegmentedThemePicker(settings: settings),
    );
  }
}

class _SegmentedThemePicker extends StatelessWidget {
  final SettingsProvider settings;
  const _SegmentedThemePicker({required this.settings});

  @override
  Widget build(BuildContext context) {
    final options = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];
    final labels = ['Light', 'Dark', 'System'];
    final current = settings.themeMode;

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withAlpha(12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: List.generate(options.length, (i) {
          final selected = current == options[i];
          return Expanded(
            child: GestureDetector(
              onTap: () => settings.setThemeMode(options[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: selected
                      ? Theme.of(context).colorScheme.surface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withAlpha(20),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    labels[i],
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─── Background ──────────────────────────────────────────────────────────────

class _BackgroundSection extends StatelessWidget {
  final SettingsProvider settings;
  const _BackgroundSection({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'BACKGROUND',
      child: Column(
        children: [
          _BackgroundSwatches(settings: settings),
          const SizedBox(height: 16),
          _BoardPreview(settings: settings),
        ],
      ),
    );
  }
}

class _BackgroundSwatches extends StatelessWidget {
  final SettingsProvider settings;
  const _BackgroundSwatches({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(AppColors.backgroundOptions.length, (i) {
        final selected = settings.backgroundIndex == i;
        return GestureDetector(
          onTap: () => settings.setBackgroundIndex(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.only(right: 12),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.backgroundOptions[i],
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppColors.primary : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _BoardPreview extends StatelessWidget {
  final SettingsProvider settings;
  const _BoardPreview({required this.settings});

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.backgroundOptions[settings.backgroundIndex];
    final previewSize = MediaQuery.of(context).size.width - 80;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: _MiniBoard(size: previewSize * 0.7),
      ),
    );
  }
}

class _MiniBoard extends StatelessWidget {
  final double size;
  const _MiniBoard({required this.size});

  static const _previewValues = [
    [2, 4, 8, 16],
    [32, 64, 128, 256],
    [512, 1024, 2048, 0],
    [0, 0, 0, 0],
  ];

  @override
  Widget build(BuildContext context) {
    const gap = 5.0;
    final cellSize = (size - gap * 5) / 4;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.boardBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          for (int r = 0; r < 4; r++)
            for (int c = 0; c < 4; c++)
              Positioned(
                left: gap + c * (cellSize + gap),
                top: gap + r * (cellSize + gap),
                child: _previewValues[r][c] == 0
                    ? Container(
                        width: cellSize,
                        height: cellSize,
                        decoration: BoxDecoration(
                          color: AppColors.cellEmpty,
                          borderRadius:
                              BorderRadius.circular(cellSize * 0.12),
                        ),
                      )
                    : _PreviewTile(
                        value: _previewValues[r][c], size: cellSize),
              ),
        ],
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  final int value;
  final double size;
  const _PreviewTile({required this.value, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.tileBackground(value),
        borderRadius: BorderRadius.circular(size * 0.12),
      ),
    );
  }
}

// ─── Tile Icons ──────────────────────────────────────────────────────────────

class _TileIconsSection extends StatelessWidget {
  final SettingsProvider settings;
  const _TileIconsSection({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'TILE ICONS',
      trailing: 'CUSTOM ARTIFACTS',
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        children: SettingsProvider.tileValues
            .map((v) => _TileIconCell(value: v, settings: settings))
            .toList(),
      ),
    );
  }
}

class _TileIconCell extends StatelessWidget {
  final int value;
  final SettingsProvider settings;
  const _TileIconCell({required this.value, required this.settings});

  @override
  Widget build(BuildContext context) {
    final hasImage = settings.tileImagePaths.containsKey(value);
    final imagePath = settings.tileImagePaths[value];

    return GestureDetector(
      onTap: () => _onTap(context),
      onLongPress: hasImage ? () => _onRemove(context) : null,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.onSurface.withAlpha(20),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: imagePath != null
                  ? Image.file(
                      File(imagePath),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    )
                  : Center(
                      child: Text(
                        '$value',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
            ),
          ),
          Positioned(
            bottom: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: hasImage
                    ? AppColors.primary
                    : Theme.of(context).colorScheme.onSurface.withAlpha(40),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasImage ? Icons.check : Icons.edit_outlined,
                size: 10,
                color: hasImage
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface.withAlpha(150),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onTap(BuildContext context) async {
    await settings.pickTileImage(value);
  }

  Future<void> _onRemove(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove image?',
            style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600)),
        content: Text('Remove the custom image for tile $value?',
            style: GoogleFonts.plusJakartaSans()),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Remove',
                style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await settings.removeTileImage(value);
    }
  }
}

// ─── Reset ───────────────────────────────────────────────────────────────────

class _ResetButton extends StatelessWidget {
  final SettingsProvider settings;
  const _ResetButton({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: OutlinedButton(
        onPressed: () => _confirmReset(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent,
          side: const BorderSide(color: Colors.redAccent, width: 1.5),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
        ),
        child: Text(
          'RESET ALL SETTINGS',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reset settings?',
            style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600)),
        content: Text(
            'This will remove all custom tile images and restore default theme and background.',
            style: GoogleFonts.plusJakartaSans()),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Reset',
                style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await settings.resetAll();
    }
  }
}
