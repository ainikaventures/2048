import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/game_board.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key});

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  void _handlePan(GameProvider game, DragEndDetails details) {
    final vx = details.velocity.pixelsPerSecond.dx;
    final vy = details.velocity.pixelsPerSecond.dy;
    // Low threshold so simulator mouse drags register
    if (vx.abs() < 40 && vy.abs() < 40) return;
    if (vx.abs() > vy.abs()) {
      game.move(vx < 0 ? SwipeDirection.left : SwipeDirection.right);
    } else {
      game.move(vy < 0 ? SwipeDirection.up : SwipeDirection.down);
    }
  }

  KeyEventResult _handleKey(GameProvider game, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        game.move(SwipeDirection.left);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowRight:
        game.move(SwipeDirection.right);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        game.move(SwipeDirection.up);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowDown:
        game.move(SwipeDirection.down);
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final settings = context.watch<SettingsProvider>();
    final bg = AppColors.backgroundOptions[settings.backgroundIndex];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? null : bg,
      body: SafeArea(
        child: Focus(
          autofocus: true,
          onKeyEvent: (_, event) => _handleKey(game, event),
          child: GestureDetector(
            onPanEnd: (d) => _handlePan(game, d),
            child: Column(
              children: [
                _Header(game: game),
                const SizedBox(height: 8),
                _ScoreRow(game: game),
                const SizedBox(height: 20),
                _Board(game: game),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final GameProvider game;
  const _Header({required this.game});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _GridIcon(),
          const SizedBox(width: 10),
          Text('2048', style: Theme.of(context).textTheme.displayMedium),
          const Spacer(),
          Icon(
            Icons.settings_outlined,
            color: Theme.of(context).colorScheme.onSurface.withAlpha(100),
          ),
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

// ─── Score row ───────────────────────────────────────────────────────────────

class _ScoreRow extends StatelessWidget {
  final GameProvider game;
  const _ScoreRow({required this.game});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GAME STATUS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withAlpha(120),
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  game.gameOver
                      ? 'Game over'
                      : game.gameWon
                          ? 'You won!'
                          : 'Join the\nnumbers',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppColors.primary,
                        height: 1.1,
                      ),
                ),
              ],
            ),
          ),
          _ScoreCard(label: 'SCORE', value: game.score),
          const SizedBox(width: 12),
          _ScoreCard(label: 'BEST', value: game.bestScore),
        ],
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String label;
  final int value;
  const _ScoreCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withAlpha(120),
              ),
        ),
        const SizedBox(height: 2),
        Text(
          _formatScore(value),
          style: Theme.of(context).textTheme.displaySmall,
        ),
      ],
    );
  }

  String _formatScore(int v) {
    if (v >= 10000) return '${(v / 1000).toStringAsFixed(1)}k';
    final s = v.toString();
    if (s.length <= 3) return s;
    return s.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

// ─── Board ───────────────────────────────────────────────────────────────────

class _Board extends StatelessWidget {
  final GameProvider game;
  const _Board({required this.game});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width - 32;
    return Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GameBoard(boardSize: size),
        ),
        if (game.gameOver)
          _Overlay(
            message: 'Game Over',
            onAction: game.newGame,
            actionLabel: 'New Game',
          ),
        if (game.gameWon)
          _Overlay(
            message: 'You reached 2048!',
            onAction: game.continueGame,
            actionLabel: 'Keep Going',
            secondaryAction: game.newGame,
            secondaryLabel: 'New Game',
          ),
      ],
    );
  }
}

class _Overlay extends StatelessWidget {
  final String message;
  final VoidCallback onAction;
  final String actionLabel;
  final VoidCallback? secondaryAction;
  final String? secondaryLabel;

  const _Overlay({
    required this.message,
    required this.onAction,
    required this.actionLabel,
    this.secondaryAction,
    this.secondaryLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(160),
        borderRadius: BorderRadius.circular(16),
      ),
      child: SizedBox(
        width: double.infinity,
        height: MediaQuery.of(context).size.width - 32,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            _OverlayButton(
                label: actionLabel, onTap: onAction, primary: true),
            if (secondaryAction != null) ...[
              const SizedBox(height: 12),
              _OverlayButton(
                label: secondaryLabel!,
                onTap: secondaryAction!,
                primary: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool primary;
  const _OverlayButton(
      {required this.label, required this.onTap, required this.primary});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        decoration: BoxDecoration(
          color: primary ? AppColors.primary : Colors.white.withAlpha(40),
          borderRadius: BorderRadius.circular(50),
          border: primary ? null : Border.all(color: Colors.white54),
        ),
        child: Text(
          label,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
