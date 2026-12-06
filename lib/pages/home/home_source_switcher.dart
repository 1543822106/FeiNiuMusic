import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../app/services/source/music_source.dart';
import '../../app/services/source/music_source_registry.dart';

/// 首页左上角的音源切换。
///
/// 菜单自己用一块不透明的底加描边，不跟「最新歌曲」的加框走。
/// 那套默认可以是全透明，套过来菜单会看不见。
class HomeSourceSwitcher extends StatelessWidget {
  const HomeSourceSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final registry = MusicSourceRegistry.instance;
    return ValueListenableBuilder<MusicSource>(
      valueListenable: registry.current,
      builder: (context, current, _) {
        final scheme = Theme.of(context).colorScheme;
        return Align(
          alignment: Alignment.centerLeft,
          child: Material(
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _open(context, current),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 5, 6, 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SourceIcon(source: current, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      current.label,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Icon(Icons.expand_more, size: 18, color: scheme.onSurface),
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
      barrierColor: Colors.transparent,
      pageBuilder: (dialogContext, _, _) {
        return SizedBox.expand(
          child: Stack(
            children: [
              Positioned(
                left: origin.dx,
                top: origin.dy + box.size.height + 6,
                child: _SourceMenu(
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

class _SourceIcon extends StatelessWidget {
  const _SourceIcon({required this.source, required this.size});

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
        errorBuilder: (_, _, _) =>
            Icon(source.icon, size: size, color: source.accent),
      ),
    );
  }
}

class _SourceMenu extends StatelessWidget {
  const _SourceMenu({required this.current, required this.onPick});

  final MusicSource current;
  final ValueChanged<MusicSource> onPick;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sources = MusicSourceRegistry.all;
    final selectedFill = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: 0.08),
      scheme.surface,
    );
    return Material(
      color: scheme.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final source in sources)
            InkWell(
              onTap: () => onPick(source),
              child: ColoredBox(
                color: identical(source, current)
                    ? selectedFill
                    : Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 14, 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SourceIcon(source: source, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        source.label,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 14,
                          fontWeight: identical(source, current)
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
