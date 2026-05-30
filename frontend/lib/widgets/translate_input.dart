import 'package:flutter/material.dart';

class TranslateInput extends StatefulWidget {
  final String hintText;
  final String currentText;
  final int maxLength;
  final ValueChanged<String> onChanged;

  const TranslateInput({
    super.key,
    required this.hintText,
    required this.currentText,
    required this.maxLength,
    required this.onChanged,
  });

  @override
  State<TranslateInput> createState() => _TranslateInputState();
}

class _TranslateInputState extends State<TranslateInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentText);
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    widget.onChanged(_controller.text);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextField(
          controller: _controller,
          maxLines: null,
          maxLength: widget.maxLength,
          decoration: InputDecoration(
            hintText: widget.hintText,
            counterText: '',
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          style: const TextStyle(
            fontSize: 17,
            height: 1.45,
            color: Colors.black87,
          ),
        ),
        Positioned(
          bottom: 6,
          left: 12,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              size: 17,
              color: Color(0xFF2974FF),
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          right: 72,
          child: Text(
            '${_controller.text.length} / ${widget.maxLength}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
          ),
        ),
        Positioned(
          bottom: 4,
          right: 6,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2974FF), Color(0xFF2CE8DB)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.mic_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
