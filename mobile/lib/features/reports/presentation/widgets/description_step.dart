import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../providers/create_report_controller.dart';

class DescriptionStep extends StatefulWidget {
  const DescriptionStep({super.key, required this.controller});

  final CreateReportController controller;

  @override
  State<DescriptionStep> createState() => _DescriptionStepState();
}

class _DescriptionStepState extends State<DescriptionStep> {
  late final TextEditingController _textController = TextEditingController(
    text: widget.controller.description,
  );

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final error = widget.controller.descriptionError;
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Ceritakan kerusakannya',
                style: WargaTextStyles.screenTitle.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 4),
              Text(
                'Jelaskan kondisi dan dampaknya (10 sampai 500 karakter)',
                style: WargaTextStyles.body.copyWith(
                  color: WargaColors.textDark.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _textController,
                onChanged: widget.controller.setDescription,
                enabled: !widget.controller.isSubmitting,
                minLines: 6,
                maxLines: 10,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                buildCounter: (
                  context, {
                  required currentLength,
                  required isFocused,
                  required maxLength,
                }) => null,
                style: WargaTextStyles.body,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: WargaColors.surface,
                  hintText: 'Lubang sedalam sekitar 20 cm di depan sekolah, berbahaya bagi pengendara motor',
                  hintStyle: WargaTextStyles.body.copyWith(
                    color: WargaColors.textDark.withValues(alpha: 0.5),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: error == null
                          ? WargaColors.primary
                          : WargaColors.error,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: error == null
                          ? WargaColors.primary
                          : WargaColors.error,
                      width: error == null ? 1 : 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: error == null
                          ? WargaColors.primary
                          : WargaColors.error,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      error ?? 'Minimal 10 karakter',
                      style: WargaTextStyles.caption.copyWith(
                        color: error == null
                            ? WargaColors.textDark.withValues(alpha: 0.7)
                            : WargaColors.error,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.controller.descriptionLength}/500',
                    style: WargaTextStyles.caption,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
