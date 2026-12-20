import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme_color.dart';

class ThemePageScaleItem extends ConsumerStatefulWidget {
  const ThemePageScaleItem({super.key});

  static const _step = 0.01;

  @override
  ConsumerState<ThemePageScaleItem> createState() => _ThemePageScaleItemState();
}

class _ThemePageScaleItemState extends ConsumerState<ThemePageScaleItem> {
  double? _draft;

  void _update(double scale) {
    final normalized = scale.isFinite
        ? scale.clamp(minPageScale, maxPageScale).toDouble()
        : defaultPageScale;
    setState(() => _draft = null);
    ref
        .read(themeSettingProvider.notifier)
        .update((state) => state.copyWith(pageScale: normalized));
  }

  Future<void> _showCustomInputDialog(
    BuildContext context,
    double currentScale,
  ) async {
    final text = await dialogs.showCommonDialog<String>(
      context: context,
      child: InputDialog(
        title: context.appLocalizations.pageScale,
        value: '${(currentScale * 100).round()}',
        suffixText: '%',
        labelText: '60 - 120',
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        validator: (value) {
          final intVal = int.tryParse(value ?? '');
          if (intVal == null || intVal < 60 || intVal > 120) {
            return '60% - 120%';
          }
          return null;
        },
      ),
    );
    if (text != null && mounted) {
      final intVal = int.tryParse(text);
      if (intVal != null) {
        final clamped = (intVal.clamp(60, 120) / 100).toDouble();
        _update(clamped);
      }
    }
  }

  Widget _buildHeaderRow(
    BuildContext context, {
    required double scale,
    required String percent,
    required SurfaceLevel level,
  }) {
    final colorScheme = context.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            context.appLocalizations.pageScaleDesc,
            style: AppTextStyle.subheadline
                .of(context)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 12),
        ElasticPress(
          child: GestureDetector(
            onTap: () => _showCustomInputDialog(context, scale),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: ShapeDecoration(
                color: level.next.colorOf(colorScheme),
                shape: AppShape.full,
              ),
              child: Text(
                percent,
                style: AppTextStyle.subheadline
                    .of(context, emphasized: true)
                    .copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSliderRow(
    BuildContext context, {
    required double scale,
    required String percent,
    required int divisions,
  }) {
    final colorScheme = context.colorScheme;
    return Row(
      spacing: 12,
      children: [
        ExcludeSemantics(
          child: Text(
            '${(minPageScale * 100).round()}%',
            style: AppTextStyle.footnote
                .of(context)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
        Expanded(
          child: Slider(
            min: minPageScale,
            max: maxPageScale,
            divisions: divisions,
            value: scale,
            label: percent,
            onChanged: (value) => setState(() => _draft = value),
            onChangeEnd: (value) => _update((value * 100).round() / 100),
          ),
        ),
        ExcludeSemantics(
          child: Text(
            '${(maxPageScale * 100).round()}%',
            style: AppTextStyle.footnote
                .of(context)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final pageScale = ref.watch(
      themeSettingProvider.select((state) => state.pageScale),
    );
    final rawScale = _draft ?? pageScale;
    final scale = rawScale.isFinite
        ? rawScale.clamp(minPageScale, maxPageScale).toDouble()
        : defaultPageScale;
    final percent = scale.percentText;
    final level = context.raisedSurfaceLevel;
    final divisions = ((maxPageScale - minPageScale) / ThemePageScaleItem._step)
        .round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(
            label: appLocalizations.pageScale,
            glyph: AppGlyphs.customize,
          ),
          actions: [
            if (pageScale != defaultPageScale)
              themeResetAction(
                context,
                onPressed: () => _update(defaultPageScale),
              ),
          ],
        ),
        Padding(
          padding: context.listInsets.page(top: infoSectionContentGap),
          child: Container(
            padding: EdgeInsets.all(
              context.listInsets.leading,
            ).copyWith(bottom: infoSectionContentGap),
            decoration: ShapeDecoration(
              color: level.colorOf(colorScheme),
              shape: AppShape.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderRow(
                  context,
                  scale: scale,
                  percent: percent,
                  level: level,
                ),
                const SizedBox(height: 8),
                _buildSliderRow(
                  context,
                  scale: scale,
                  percent: percent,
                  divisions: divisions,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
