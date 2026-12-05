import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../app/services/source/music_source.dart';
import '../../app/services/source/music_source_registry.dart';

/// 首页左上角的音源切换。收起是一枚小圆角按钮，点开是六个源。
class HomeSourceSwitcher extends StatelessWidget {
  const HomeSourceSwitcher({super.key});

  static String shortName(String label) {
    const suffix = '音乐';
    if (label.endsWith(suffix) && label.length > suffix.length) {
      return label.substring(0, label.length - suffix.length);
    }
    return label;
  }

  @override
  Widget build(BuildContext context) {
    final registry = MusicSourceRegistry.instance;
    return ValueListenableBuilder<MusicSource>(
      valueListenable: registry.current,
      builder: (context, current, _) {
        final fg =
            IconTheme.of(context).color ??
            Theme.of(context).colorScheme.onSurface;
        return Align(
          alignment: Alignment.centerLeft,
          child: Material(
            color: fg.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _open(context, current),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SourceMark(source: current, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      shortName(current.label),
                      style: TextStyle(
                        color: fg,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Icon(Icons.expand_more, size: 18, color: fg),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _open(BuildContext context, MusicSource current) async {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final origin = box.localToGlobal(Offset.zero);
    final selected = await showGeneralDialog<MusicSource>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭音源列表',
      barrierColor: Colors.black38,
      pageBuilder: (dialogContext, _, _) {
        final width = math.min(MediaQuery.sizeOf(dialogContext).width - 24, 336);
        return SizedBox.expand(
          child: Stack(
            children: [
              Positioned(
              left: 12,
              top: origin.dy + box.size.height + 8,
              width: width.toDouble(),
              child: _SourceGrid(
                current: current,
                onPick: (source) => Navigator.of(dialogContext).pop(source),
              ),
            ),
            ],
          ),
        );
      },
    );
    if (selected == null || !context.mounted) return;
    if (identical(selected, current)) return;
    if (selected.id == 'feiniu' && !selected.isAvailable) {
      await Navigator.pushNamed(context, AppRoutes.accounts);
      return;
    }
    await MusicSourceRegistry.instance.setCurrent(selected);
  }
}

class _SourceMark extends StatelessWidget {
  const _SourceMark({required this.source, required this.size});

  final MusicSource source;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Image.asset(
        source.assetIcon,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(source.icon, size: size, color: source.accent),
      ),
    );
  }
}

class _SourceGrid extends StatelessWidget {
  const _SourceGrid({required this.current, required this.onPick});

  final MusicSource current;
  final ValueChanged<MusicSource> onPick;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 1.15,
          children: [
            for (final source in MusicSourceRegistry.all)
              _SourceCell(
                source: source,
                selected: identical(source, current),
                onTap: () => onPick(source),
              ),
          ],
        ),
      ),
    );
  }
}

class _SourceCell extends StatelessWidget {
  const _SourceCell({
    required this.source,
    required this.selected,
    required this.onTap,
  });

  final MusicSource source;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = source.accent;
    return Material(
      color: accent.withValues(alpha: selected ? 0.22 : 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SourceMark(source: source, size: 28),
              const SizedBox(height: 6),
              Text(
                HomeSourceSwitcher.shortName(source.label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
