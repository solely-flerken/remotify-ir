import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/presentation/remote_outline.dart';
import 'package:remotify_ir/l10n/l10n.dart';

class RemoteTile extends StatelessWidget {
  const RemoteTile({
    super.key,
    required this.remote,
    this.onTap,
    this.onLongPress,
  });

  final Remote remote;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final count = context.l10n.homeButtonCount(remote.buttonCount);
    return Semantics(
      button: onTap != null,
      label: context.l10n.homeTileLabel(remote.name, count),
      excludeSemantics: true,
      child: Material(
        color: cs.inverseSurface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Center(child: RemoteOutline(remote: remote)),
                ),
                const SizedBox(height: 12),
                Text(
                  remote.name,
                  style: Theme.of(context).textTheme.titleSmall!
                      .copyWith(color: cs.onInverseSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  count,
                  style: MonoTextTheme.of(context).small
                      .copyWith(color: cs.outline),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
