import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nasij/core/motion/nasij_motion.dart';

import '../controllers/otp_code_controller.dart';

class OtpCodeInput extends StatefulWidget {
  const OtpCodeInput({
    super.key,
    required this.controller,
    required this.scale,
    required this.fieldKey,
    this.rowKey,
    this.activeColor = const Color(0xFF164B3F),
    this.inactiveColor = const Color(0xFF164B3F),
    this.textColor = const Color(0xFF202020),
    this.fillColor = const Color(0xFFF7F5F0),
    this.onCodeChanged,
    this.height = 56,
    this.gap = 8,
    this.borderRadius = 10,
  });

  final OtpCodeController controller;
  final double scale;
  final Key Function(int index) fieldKey;
  final Key? rowKey;
  final Color activeColor;
  final Color inactiveColor;
  final Color textColor;
  final Color fillColor;
  final ValueChanged<String>? onCodeChanged;
  final double height;
  final double gap;
  final double borderRadius;

  @override
  State<OtpCodeInput> createState() => _OtpCodeInputState();
}

class _OtpCodeInputState extends State<OtpCodeInput> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  int _activeIndex = 0;
  int? _entryFeedbackIndex;
  Timer? _entryFeedbackTimer;

  @override
  void initState() {
    super.initState();
    _buildFields();
    widget.controller.addListener(_syncFields);
    _syncFields();
  }

  @override
  void didUpdateWidget(covariant OtpCodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncFields);
      widget.controller.addListener(_syncFields);
      _syncFields();
    }
  }

  @override
  void dispose() {
    _entryFeedbackTimer?.cancel();
    widget.controller.removeListener(_syncFields);
    _disposeFields();
    super.dispose();
  }

  void _buildFields() {
    _controllers = List.generate(
      OtpCodeController.codeLength,
      (_) => TextEditingController(),
    );
    _focusNodes = List.generate(OtpCodeController.codeLength, (index) {
      return FocusNode(
        onKeyEvent: (node, event) => _handleKeyEvent(index, event),
      );
    });
    for (var i = 0; i < _focusNodes.length; i++) {
      _focusNodes[i].addListener(() {
        if (_focusNodes[i].hasFocus && mounted) {
          setState(() => _activeIndex = i);
        }
      });
    }
  }

  void _disposeFields() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      final target = widget.controller.deleteBackward(index);
      widget.onCodeChanged?.call(widget.controller.code);
      _focus(target);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _syncFields() {
    for (var i = 0; i < _controllers.length; i++) {
      final value = widget.controller.digitAt(i);
      if (_controllers[i].text != value) {
        _controllers[i].text = value;
        _controllers[i].selection = TextSelection.collapsed(
          offset: value.length,
        );
      }
    }
  }

  void _focus(int index) {
    final clamped = index < 0
        ? 0
        : index >= OtpCodeController.codeLength
        ? OtpCodeController.codeLength - 1
        : index;
    _focusNodes[clamped].requestFocus();
    if (_activeIndex != clamped) {
      setState(() => _activeIndex = clamped);
    }
  }

  void _handleChanged(int index, String value) {
    _entryFeedbackTimer?.cancel();
    setState(() => _entryFeedbackIndex = index);
    _entryFeedbackTimer = Timer(NasijMotion.micro, () {
      if (mounted) setState(() => _entryFeedbackIndex = null);
    });
    final target = widget.controller.setDigit(index, value);
    widget.onCodeChanged?.call(widget.controller.code);
    _focus(target);
  }

  OutlineInputBorder _border(int index) {
    final active = index == _activeIndex;
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius * widget.scale),
      borderSide: BorderSide(
        color: active
            ? widget.activeColor
            : widget.inactiveColor.withValues(alpha: 0.4),
        width: (active ? 2 : 1) * widget.scale,
      ),
    );
  }

  Widget _field(int index, double width) {
    final border = _border(index);
    return AnimatedScale(
      scale: _entryFeedbackIndex == index && !NasijMotion.reduced(context)
          ? 1.015
          : 1,
      duration: NasijMotion.reduced(context)
          ? Duration.zero
          : NasijMotion.micro,
      curve: NasijMotion.enter,
      child: SizedBox(
        width: width,
        height: widget.height,
        child: TextField(
          key: widget.fieldKey(index),
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textInputAction: index == OtpCodeController.codeLength - 1
              ? TextInputAction.done
              : TextInputAction.next,
          autofillHints: index == 0 ? const [AutofillHints.oneTimeCode] : null,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autocorrect: false,
          enableSuggestions: false,
          expands: true,
          minLines: null,
          maxLines: null,
          textAlign: TextAlign.center,
          textAlignVertical: TextAlignVertical.center,
          showCursor: true,
          cursorColor: widget.activeColor,
          cursorWidth: 2 * widget.scale,
          cursorHeight: 24 * widget.scale,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16 * widget.scale,
            fontWeight: FontWeight.w600,
            height: 24 / 16,
            color: widget.textColor,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: widget.fillColor,
            counterText: '',
            isDense: false,
            contentPadding: EdgeInsets.zero,
            constraints: BoxConstraints.tightFor(height: widget.height),
            border: border,
            enabledBorder: border,
            focusedBorder: border,
          ),
          onChanged: (value) => _handleChanged(index, value),
          onSubmitted: (_) => _focus(
            index + 1 < OtpCodeController.codeLength ? index + 1 : index,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      key: widget.rowKey,
      builder: (context, constraints) {
        final available = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 0.0;
        final boxWidth =
            (available - widget.gap * (OtpCodeController.codeLength - 1)) /
            OtpCodeController.codeLength;
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              for (var i = 0; i < OtpCodeController.codeLength; i++) ...[
                _field(i, boxWidth),
                if (i < OtpCodeController.codeLength - 1)
                  SizedBox(width: widget.gap),
              ],
            ],
          ),
        );
      },
    );
  }
}
