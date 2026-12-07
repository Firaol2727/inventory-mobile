import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// The name of the language Koo currently shows, in that language.
String currentLanguageName(BuildContext context, AppState state) {
  final chosen = state.locale.value?.languageCode;
  if (chosen == null) return context.l10n.languageFollowPhone;
  return appLanguages[chosen] ?? chosen;
}

/// Bottom sheet listing "Same as phone" and each language in its own script,
/// so people can find theirs whatever language is on screen.
Future<void> showLanguagePicker(BuildContext context, AppState state) async {
  final chosen = state.locale.value?.languageCode;
  final picked = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 4),
              child: Text(
                sheetContext.l10n.language,
                style: const TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Text(
                sheetContext.l10n.languageSubtitle,
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ),
            _option(
              sheetContext,
              '',
              sheetContext.l10n.languageFollowPhone,
              chosen == null,
            ),
            for (final entry in appLanguages.entries)
              _option(
                sheetContext,
                entry.key,
                entry.value,
                chosen == entry.key,
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
  if (picked == null) return;
  await state.setLanguage(picked.isEmpty ? null : picked);
}

Widget _option(
  BuildContext context,
  String code,
  String label,
  bool selected,
) => ListTile(
  key: ValueKey('language-${code.isEmpty ? 'phone' : code}'),
  contentPadding: const EdgeInsets.symmetric(horizontal: 22),
  title: Text(
    label,
    style: TextStyle(
      color: ink,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    ),
  ),
  trailing: selected
      ? const Icon(Icons.check_circle_rounded, color: green)
      : const Icon(Icons.circle_outlined, color: line),
  onTap: () => Navigator.pop(context, code),
);

/// Small "🌐 English" button for screens shown before signing in.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => showLanguagePicker(context, state),
    icon: const Icon(Icons.translate_rounded, size: 18),
    label: Text(
      currentLanguageName(context, state),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    style: TextButton.styleFrom(foregroundColor: muted),
  );
}
