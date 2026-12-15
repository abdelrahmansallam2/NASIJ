import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/widgets/nasij_back_button.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';
import '../models/choose_role_option.dart';
import '../models/registration_draft.dart';

class ChooseRoleScreen extends StatefulWidget {
  const ChooseRoleScreen({
    super.key,
    this.onBack,
    this.onContinue,
    this.onCustomerTypeChanged,
    this.initialSelection = ChooseRoleOption.customer,
    this.initialCustomerType,
  });

  final VoidCallback? onBack;
  final ValueChanged<ChooseRoleOption>? onContinue;
  final ValueChanged<CustomerType?>? onCustomerTypeChanged;
  final ChooseRoleOption initialSelection;
  final CustomerType? initialCustomerType;

  static const Key backKey = Key('choose-role-back');
  static const Key continueKey = Key('choose-role-continue');
  static const Key customerKey = Key('choose-role-customer');
  static const Key designerKey = Key('choose-role-designer');
  static const Key factoryKey = Key('choose-role-factory');
  static const Key individualCustomerTypeKey = Key(
    'choose-role-customer-type-individual',
  );
  static const Key businessCustomerTypeKey = Key(
    'choose-role-customer-type-business',
  );

  @override
  State<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends State<ChooseRoleScreen> {
  static const double _dw = 390;
  static const double _dh = 844;
  static const Color _bg = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _desc = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _primaryFg = Color(0xFFF7F5F0);

  late ChooseRoleOption _selected;
  CustomerType? _customerType;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelection;
    _customerType = widget.initialCustomerType;
  }

  @override
  void didUpdateWidget(covariant ChooseRoleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSelection != widget.initialSelection) {
      _selected = widget.initialSelection;
    }
    if (oldWidget.initialCustomerType != widget.initialCustomerType) {
      _customerType = widget.initialCustomerType;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final h = mq.size.height;
    final s = w / _dw;
    final topInset = mq.padding.top;
    final topAdjust = topInset > 44 * s ? topInset - 44 * s : 0.0;
    final contentH = _dh * s + topAdjust + mq.padding.bottom;

    Widget pos(double x, double y, double ww, double hh, Widget child) {
      return Positioned(
        left: x * s,
        top: topAdjust + y * s,
        width: ww * s,
        height: hh * s,
        child: child,
      );
    }

    final canvas = SizedBox(
      width: w,
      height: contentH > h ? contentH : h,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: 0,
            top: topAdjust + 44 * s,
            width: w,
            height: 56 * s,
            child: Stack(
              children: [
                Positioned(
                  left: 16 * s,
                  bottom: 0,
                  width: 48 * s,
                  height: 48 * s,
                  child: NasijBackButton(
                    key: ChooseRoleScreen.backKey,
                    onPressed:
                        widget.onBack ?? () => Navigator.of(context).maybePop(),
                    scale: s,
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: ExcludeSemantics(
                    child: NasijHeaderLogo(
                      width: 86 * s,
                      darkColor: const Color(0xFF000000),
                      greenColor: _green,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pos(
            24,
            128,
            342,
            68,
            Text(
              '${l10n.chooseRoleTitleLine1}\n${l10n.chooseRoleTitleLine2}',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 28 * s,
                fontWeight: FontWeight.w600,
                height: 34 / 28,
                color: _title,
              ),
            ),
          ),
          pos(
            24,
            212,
            342,
            24,
            Text(
              l10n.chooseRoleSubtitle,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16 * s,
                fontWeight: FontWeight.w400,
                height: 24 / 16,
                color: _desc,
              ),
            ),
          ),
          pos(
            24,
            268,
            342,
            108,
            _roleCard(
              s,
              option: ChooseRoleOption.customer,
              key: ChooseRoleScreen.customerKey,
              title: l10n.roleCardCustomerTitle,
              description: l10n.roleCardCustomerDescription,
              asset: 'assets/images/role_customer_export_dress_form.png',
              imageTop: 17,
            ),
          ),
          pos(
            24,
            388,
            342,
            108,
            _roleCard(
              s,
              option: ChooseRoleOption.designer,
              key: ChooseRoleScreen.designerKey,
              title: l10n.roleCardDesignerTitle,
              description: l10n.roleCardDesignerDescription,
              asset: 'assets/images/role_designer_pattern.png',
              imageTop: 17,
            ),
          ),
          pos(
            24,
            508,
            342,
            108,
            _roleCard(
              s,
              option: ChooseRoleOption.factoryTailor,
              key: ChooseRoleScreen.factoryKey,
              title: l10n.roleCardFactoryTitle,
              description: l10n.roleCardFactoryDescription,
              asset: 'assets/images/role_factory_tailor_dress_form.png',
              imageTop: 18,
            ),
          ),
          pos(
            24,
            700,
            342,
            56,
            NasijPressScale(
              enabled:
                  widget.onContinue != null &&
                  !(_selected == ChooseRoleOption.customer &&
                      _customerType == null),
              child: FilledButton(
                key: ChooseRoleScreen.continueKey,
                onPressed:
                    widget.onContinue == null ||
                        (_selected == ChooseRoleOption.customer &&
                            _customerType == null)
                    ? null
                    : () => widget.onContinue!(_selected),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (_) => _green,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (_) => _primaryFg,
                  ),
                  overlayColor: WidgetStatePropertyAll(
                    Colors.white.withValues(alpha: 0.08),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14 * s),
                    ),
                  ),
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                  textStyle: WidgetStatePropertyAll(
                    TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16 * s,
                      fontWeight: FontWeight.w600,
                      height: 24 / 16,
                    ),
                  ),
                  elevation: const WidgetStatePropertyAll(0),
                ),
                child: Text(l10n.continueAction),
              ),
            ),
          ),
          if (_selected == ChooseRoleOption.customer) ...[
            pos(
              24,
              622,
              342,
              18,
              Text(
                l10n.customerTypeLabel,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13 * s,
                  fontWeight: FontWeight.w600,
                  height: 18 / 13,
                  color: _green,
                ),
              ),
            ),
            pos(
              24,
              644,
              342,
              42,
              Row(
                textDirection: Directionality.of(context),
                children: [
                  Expanded(
                    child: _customerTypeOption(
                      key: ChooseRoleScreen.individualCustomerTypeKey,
                      type: CustomerType.individual,
                      label: l10n.customerTypeIndividual,
                      scale: s,
                    ),
                  ),
                  SizedBox(width: 10 * s),
                  Expanded(
                    child: _customerTypeOption(
                      key: ChooseRoleScreen.businessCustomerTypeKey,
                      type: CustomerType.business,
                      label: l10n.customerTypeBusiness,
                      scale: s,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
    return Scaffold(
      backgroundColor: _bg,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: _bg)),
            const Positioned.fill(child: NasijBackgroundGlows()),
            if (contentH > h) SingleChildScrollView(child: canvas) else canvas,
          ],
        ),
      ),
    );
  }

  Widget _customerTypeOption({
    required Key key,
    required CustomerType type,
    required String label,
    required double scale,
  }) {
    final selected = _customerType == type;
    return Semantics(
      key: key,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() => _customerType = type);
            widget.onCustomerTypeChanged?.call(type);
          },
          borderRadius: BorderRadius.circular(12 * scale),
          child: Ink(
            decoration: BoxDecoration(
              color: selected ? _green : _bg,
              borderRadius: BorderRadius.circular(12 * scale),
              border: Border.all(color: _green, width: 1.5 * scale),
            ),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.w600,
                  height: 20 / 14,
                  color: selected ? _primaryFg : _green,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleCard(
    double s, {
    required ChooseRoleOption option,
    required Key key,
    required String title,
    required String description,
    required String asset,
    required double imageTop,
  }) {
    final selected = _selected == option;
    return Semantics(
      key: key,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$title. $description',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selected = option;
              if (option != ChooseRoleOption.customer) {
                _customerType = null;
              }
            });
            if (option != ChooseRoleOption.customer) {
              widget.onCustomerTypeChanged?.call(null);
            }
          },
          borderRadius: BorderRadius.circular(16 * s),
          child: Ink(
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(16 * s),
              border: Border.all(color: _green, width: 2 * s),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 14 * s,
                  top: 25 * s,
                  width: 20 * s,
                  height: 20 * s,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _green, width: 2 * s),
                    ),
                    alignment: Alignment.center,
                    child: selected
                        ? Container(
                            width: 10 * s,
                            height: 10 * s,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: _green,
                            ),
                          )
                        : null,
                  ),
                ),
                Positioned(
                  left: 52 * s,
                  top: 15 * s,
                  width: 212 * s,
                  bottom: 15 * s,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18 * s,
                          fontWeight: FontWeight.w600,
                          height: 24 / 18,
                          color: _green,
                        ),
                      ),
                      SizedBox(height: 4 * s),
                      Expanded(
                        child: Text(
                          description,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16 * s,
                            fontWeight: FontWeight.w400,
                            height: 22 / 16,
                            color: _desc,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 19 * s,
                  top: imageTop * s,
                  width: 73 * s,
                  height: 73 * s,
                  child: IgnorePointer(
                    child: Image.asset(
                      asset,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
