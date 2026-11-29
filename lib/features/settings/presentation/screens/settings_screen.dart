import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:talktalk/core/storage/api_key_storage.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_radii.dart';
import 'package:talktalk/core/theme/app_spacing.dart';
import 'package:talktalk/core/theme/app_typography.dart';
import 'package:talktalk/core/widgets/app_page_scaffold.dart';
import 'package:talktalk/core/widgets/puffy_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _keyController = TextEditingController();
  bool _hasKey = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _loadKey();
  }

  Future<void> _loadKey() async {
    final key = await context.read<ApiKeyStorage>().read();
    if (!mounted) return;
    setState(() {
      _keyController.text = key ?? '';
      _hasKey = key != null && key.isNotEmpty;
    });
  }

  Future<void> _saveKey() async {
    final storage = context.read<ApiKeyStorage>();
    final key = _keyController.text.trim();
    if (key.isEmpty) {
      await storage.delete();
    } else {
      await storage.write(key);
    }
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => _hasKey = key.isNotEmpty);
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          const Text('Settings', style: AppTypography.largeTitle),
          const SizedBox(height: AppSpacing.xxl),
          const Text('AI CONFIGURATION', style: AppTypography.sectionLabel),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.all(AppSpacing.l),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Gemini API Key',
                        style: AppTypography.button,
                      ),
                    ),
                    _StatusChip(hasKey: _hasKey),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                CupertinoTextField(
                  controller: _keyController,
                  obscureText: _obscure,
                  autocorrect: false,
                  enableSuggestions: false,
                  placeholder: 'Paste your key from aistudio.google.com',
                  style: AppTypography.body,
                  padding: const EdgeInsets.all(AppSpacing.m),
                  suffix: CupertinoButton(
                    padding: const EdgeInsets.only(right: AppSpacing.s),
                    onPressed: () => setState(() => _obscure = !_obscure),
                    child: Icon(
                      _obscure ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppRadii.input),
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                SizedBox(
                  width: double.infinity,
                  child: PuffyButton(
                    onPressed: _saveKey,
                    child: Text(
                      'Save key',
                      style: AppTypography.button.copyWith(
                        color: AppColors.tiffanyText,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                Text(
                  'The key is stored only on this device, in the system '
                  'Keychain / Keystore. Only the word you type is sent to Gemini.',
                  style: AppTypography.tabLabel.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.hasKey});

  final bool hasKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: hasKey ? AppColors.matchaMintSoft : AppColors.amberSoft,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Text(
        hasKey ? '● Key saved' : '● No key',
        style: AppTypography.tabLabel.copyWith(
          color: hasKey ? AppColors.matchaMintShadow : AppColors.amberText,
        ),
      ),
    );
  }
}
