import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/irdb/domain/ir_database.dart';
import 'package:remotify_ir/features/irdb/presentation/ir_device_search.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';

/// Picks a device from the IR database by search, and pops with it; pops with
/// nothing when left.
///
/// Given [onPicked], hands the device to it instead of popping, for a caller
/// that goes on from here to another screen: popping first would play the
/// picker's closing and the next screen's opening at once.
class DevicePickerScreen extends StatelessWidget {
  const DevicePickerScreen({super.key, this.fit, this.onPicked});

  /// See [IrDeviceSearch.fit].
  final IrDeviceFit? fit;

  /// What to do with the picked device, in place of popping with it.
  final ValueChanged<IrDevice>? onPicked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(
              title: l10n.devicePickerTitle,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: context.pop,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.devicePickerHeading,
                    style: theme.textTheme.titleMedium!.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.devicePickerHint,
                    style: theme.textTheme.bodySmall!.copyWith(
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IrDeviceSearch(
                fit: fit,
                onPicked: onPicked ?? (device) => context.pop<IrDevice>(device),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
