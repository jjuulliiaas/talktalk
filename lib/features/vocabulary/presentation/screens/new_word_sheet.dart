import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_radii.dart';
import 'package:talktalk/core/theme/app_spacing.dart';
import 'package:talktalk/core/theme/app_typography.dart';
import 'package:talktalk/core/widgets/puffy_button.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';
import 'package:talktalk/features/vocabulary/domain/repositories/word_repository.dart';
import 'package:talktalk/features/vocabulary/domain/services/build_cloze.dart';
import 'package:talktalk/features/vocabulary/presentation/providers/magic_fill_provider.dart';
import 'package:talktalk/features/vocabulary/presentation/providers/words_provider.dart';

Future<void> showNewWordSheet(BuildContext context) {
  final repository = context.read<WordRepository>();
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (_) => ChangeNotifierProvider(
      create: (_) => MagicFillProvider(repository),
      child: const NewWordSheet(),
    ),
  );
}

class NewWordSheet extends StatefulWidget {
  const NewWordSheet({super.key});

  @override
  State<NewWordSheet> createState() => _NewWordSheetState();
}

class _NewWordSheetState extends State<NewWordSheet> {
  final _termController = TextEditingController();
  final _definitionController = TextEditingController();
  final _sentenceController = TextEditingController();

  WordCategory _category = WordCategory.general;
  bool _categoryChosenByUser = false;
  bool _filledByAi = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Rebuild the cloze preview and the Save button while typing.
    _termController.addListener(_refresh);
    _sentenceController.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _termController.dispose();
    _definitionController.dispose();
    _sentenceController.dispose();
    super.dispose();
  }

  String get _term => _termController.text.trim();

  String? get _cloze {
    final sentence = _sentenceController.text.trim();
    if (sentence.isEmpty || _term.isEmpty) return null;
    return buildCloze(sentence, _term);
  }

  Future<void> _magicFill() async {
    FocusScope.of(context).unfocus();
    final data = await context.read<MagicFillProvider>().fill(_term);
    if (data == null || !mounted) return;

    // Never overwrite what the user has already typed.
    setState(() {
      if (_definitionController.text.trim().isEmpty) {
        _definitionController.text = data.definition;
      }
      if (_sentenceController.text.trim().isEmpty) {
        _sentenceController.text = data.contextSentence;
      }
      if (!_categoryChosenByUser) _category = data.category;
      _filledByAi = true;
    });
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);

    final now = DateTime.now();
    final definition = _definitionController.text.trim();
    final sentence = _sentenceController.text.trim();

    await context.read<WordsProvider>().addWord(
      WordEntry(
        term: _term,
        definition: definition.isEmpty ? null : definition,
        contextSentence: sentence.isEmpty ? null : sentence,
        clozeSentence: _cloze,
        category: _category,
        nextReviewAt: now,
        createdAt: now,
      ),
    );

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final magicFill = context.watch<MagicFillProvider>();
    final canSave = _term.isNotEmpty && !_isSaving && !magicFill.isLoading;

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.92,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.modal),
        ),
      ),
      // Keeps the fields and the Save button above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const _Handle(),
            _Header(onClose: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                children: [
                  const _Label('WORD OR IDIOM'),
                  _Field(
                    controller: _termController,
                    style: AppTypography.word.copyWith(fontSize: 24),
                    borderColor: AppColors.tiffanyBlue,
                    autofocus: true,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  PuffyButton(
                    color: AppColors.butterYellow,
                    lipColor: AppColors.butterYellowShadow,
                    onPressed: _term.isEmpty || magicFill.isLoading
                        ? null
                        : _magicFill,
                    child: magicFill.isLoading
                        ? const CupertinoActivityIndicator()
                        : const Text(
                            '✨ Magic Fill with AI',
                            style: AppTypography.button,
                          ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _MagicFillStatus(
                    failure: magicFill.failure,
                    filledByAi: _filledByAi,
                  ),
                  const _Label('DEFINITION'),
                  _Field(controller: _definitionController),
                  const _Label('REAL-WORLD SENTENCE'),
                  _Field(
                    controller: _sentenceController,
                    style: AppTypography.contextItalic,
                    fillColor: AppColors.tiffanyBlueSoft,
                    maxLines: 3,
                  ),
                  const _Label('CLOZE SENTENCE FOR QUIZ'),
                  _ClozePreview(_cloze),
                  const _Label('CATEGORY'),
                  _CategoryChips(
                    selected: _category,
                    onSelected: (category) => setState(() {
                      _category = category;
                      _categoryChosenByUser = true;
                    }),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: SizedBox(
                width: double.infinity,
                child: PuffyButton(
                  onPressed: canSave ? _save : null,
                  child: Text(
                    'Save to Library',
                    style: AppTypography.button.copyWith(
                      color: AppColors.tiffanyText,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 5,
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.borderLight,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.m,
        AppSpacing.l,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'New Word',
              style: AppTypography.largeTitle.copyWith(fontSize: 26),
            ),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: onClose,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.xmark,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.l, bottom: AppSpacing.xs),
      child: Text(text, style: AppTypography.sectionLabel),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    this.style = AppTypography.body,
    this.borderColor = AppColors.borderLight,
    this.fillColor = AppColors.surface,
    this.maxLines = 1,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final TextStyle style;
  final Color borderColor;
  final Color fillColor;
  final int maxLines;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      controller: controller,
      style: style,
      autofocus: autofocus,
      minLines: 1,
      maxLines: maxLines,
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(AppRadii.input),
        border: Border.all(color: borderColor, width: 1.5),
      ),
    );
  }
}

class _MagicFillStatus extends StatelessWidget {
  const _MagicFillStatus({required this.failure, required this.filledByAi});

  final AiFailureReason? failure;
  final bool filledByAi;

  @override
  Widget build(BuildContext context) {
    final reason = failure;
    if (reason == null && !filledByAi) return const SizedBox.shrink();

    final isError = reason != null;
    final text = reason == null
        ? 'Filled by Gemini · edit anything below'
        : _failureText(reason);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Icon(
            CupertinoIcons.circle_fill,
            size: 8,
            color: isError ? AppColors.academicBar : AppColors.matchaMint,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: AppTypography.tabLabel.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  static String _failureText(AiFailureReason reason) {
    switch (reason) {
      case AiFailureReason.noKey:
        return 'Add your Gemini API key in Settings, or fill in manually.';
      case AiFailureReason.offline:
        return 'No internet. Fill in manually — your word is saved on this device.';
      case AiFailureReason.timeout:
        return "Gemini isn't responding. Try again or fill in manually.";
      case AiFailureReason.invalidKey:
        return 'Your API key was rejected. Check it in Settings.';
      case AiFailureReason.rateLimit:
        return 'Too many requests. Try again in a minute.';
      case AiFailureReason.serverError:
        return 'Gemini is unavailable right now. Try again later.';
      case AiFailureReason.badResponse:
        return "Gemini's answer wasn't usable. Try again or fill in manually.";
    }
  }
}

class _ClozePreview extends StatelessWidget {
  const _ClozePreview(this.cloze);

  final String? cloze;

  @override
  Widget build(BuildContext context) {
    final text = cloze;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.input),
        border: Border.all(color: AppColors.tiffanyBlue),
      ),
      child: Text(
        text ?? 'Built automatically from the sentence',
        style: text == null
            ? AppTypography.body.copyWith(color: AppColors.textSecondary)
            : AppTypography.body,
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});

  final WordCategory selected;
  final ValueChanged<WordCategory> onSelected;

  static const _choices = [
    WordCategory.techCs,
    WordCategory.academic,
    WordCategory.idioms,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: _choices.map((category) {
        final isSelected = category == selected;
        return GestureDetector(
          onTap: () => onSelected(category),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.l,
              vertical: AppSpacing.s,
            ),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.tiffanyBlue : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.chip),
              border: Border.all(
                color: isSelected
                    ? AppColors.tiffanyBlueShadow
                    : AppColors.borderLight,
              ),
            ),
            child: Text(
              category.label,
              style: AppTypography.tabLabel.copyWith(
                fontSize: 14,
                color: isSelected
                    ? AppColors.tiffanyText
                    : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
