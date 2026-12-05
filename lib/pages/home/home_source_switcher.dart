import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../app/services/source/music_source.dart';
import '../../app/services/source/music_source_registry.dart';
import '../../app/state/settings_background_state.dart';
import '../../components/common/content_frame.dart';

/// 首页左上角的音源切换。
///
/// 收起是一枚小按钮，点开是一列窄菜单。外框走 [AppContentFrame]，
/// 和「最新歌曲」同一套加框，改「不加框 / 整块描边 / 逐行卡片」时一起变。
class HomeSourceSwitcher extends StatelessWidget {
  const HomeSourceSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final registry = MusicSourceRegistry.instance;
    return ValueListenableBuilder<MusicSource>(
      valueListenable: registry.current,
      builder: (context, current, _) {
        return Align(
          alignment: Alignment.centerLeft,
          child: AppUnitFrameBuilder(
            builder: (context) {
              final fill = appUnitFill(context);
              final fg = fill == null
                  ? (IconTheme.of(context).color ??
                        Theme.of(context).colorScheme.onSurface)
                  : Theme.of(context).colorScheme.onSurface;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _open(context, current),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(12),
                      border: appUnitBorder(context),
                    ),
                    child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          current.label,
                          style: TextStyle(
                            color: fg,
                            fontSize: 14,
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

class _SourceMenu extends StatelessWidget {
  const _SourceMenu({required this.current, required this.onPick});

  final MusicSource current;
  final ValueChanged<MusicSource> onPick;

  @override
  Widget build(BuildContext context) {
    final sources = MusicSourceRegistry.all;
    final ink = Theme.of(context).colorScheme.onSurface;
    final page = Theme.of(context).scaffoldBackgroundColor;
    return ValueListenableBuilder<AppContentFrameStyle>(
      valueListenable: AppBackgroundSettings.contentFrameStyle,
      builder: (context, style, _) {
        final menu = AppContentFrame(
          wrapsRows: true,
          borderRadius: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < sources.length; i++)
                AppContentRow(
                  isLast: i == sources.length - 1,
                  child: InkWell(
                    onTap: () => onPick(sources[i]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: sources[i].accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            sources[i].label,
                            style: TextStyle(
                              color: ink,
                              fontSize: 14,
                              fontWeight: identical(sources[i], current)
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                            ),
                          ),
                          if (identical(sources[i], current)) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.check, size: 16, color: ink),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
        if (style == AppContentFrameStyle.cards) return menu;
        return ColoredBox(color: page, child: menu);
      },
    );
  }
}
