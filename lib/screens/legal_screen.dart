import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';

enum LegalDocument {
  terms('terms-of-use'),
  privacy('privacy-policy');

  const LegalDocument(this.fileName);
  final String fileName;
}

/// The Terms of Use and the Privacy Policy, one tab each, in the app's language.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, this.initial = LegalDocument.terms});
  final LegalDocument initial;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: LegalDocument.values.length,
    initialIndex: initial.index,
    child: Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.legalTitle),
        bottom: TabBar(
          labelColor: green,
          indicatorColor: green,
          unselectedLabelColor: muted,
          tabs: [
            Tab(text: context.l10n.legalTermsTab),
            Tab(text: context.l10n.legalPrivacyTab),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          children: [
            for (final document in LegalDocument.values)
              _LegalText(document: document),
          ],
        ),
      ),
    ),
  );
}

/// Reads `assets/legal/<document>.<language>.md`, falling back to English.
Future<String> loadLegalText(
  LegalDocument document,
  String languageCode, {
  AssetBundle? bundle,
}) async {
  final assets = bundle ?? rootBundle;
  final language = appLanguages.containsKey(languageCode) ? languageCode : 'en';
  try {
    return await assets.loadString(
      'assets/legal/${document.fileName}.$language.md',
    );
  } catch (_) {
    return assets.loadString('assets/legal/${document.fileName}.en.md');
  }
}

class _LegalText extends StatefulWidget {
  const _LegalText({required this.document});
  final LegalDocument document;
  @override
  State<_LegalText> createState() => _LegalTextState();
}

class _LegalTextState extends State<_LegalText>
    with AutomaticKeepAliveClientMixin {
  Future<String>? _text;
  String? _language;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language != _language) {
      _language = language;
      _text = loadLegalText(widget.document, language);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<String>(
      future: _text,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(context.l10n.errorBadResponse));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return SelectionArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
            children: legalBlocks(snapshot.data!),
          ),
        );
      },
    );
  }
}

/// Turns the small Markdown subset used in ../legal into widgets:
/// `# title`, `## heading`, `- bullet`, paragraphs, and **bold** text.
/// Lines of one paragraph keep their line breaks (used for addresses).
List<Widget> legalBlocks(String markdown) {
  final widgets = <Widget>[];
  final paragraph = <String>[];

  void flush() {
    if (paragraph.isEmpty) return;
    widgets.add(
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text.rich(
          _inline(paragraph.join('\n')),
          style: const TextStyle(color: ink, fontSize: 14.5, height: 1.55),
        ),
      ),
    );
    paragraph.clear();
  }

  for (final raw in markdown.split(RegExp(r'\r?\n'))) {
    final text = raw.trimRight();
    if (text.trim().isEmpty) {
      flush();
    } else if (text.startsWith('# ')) {
      flush();
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            text.substring(2).trim(),
            style: const TextStyle(
              color: ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
        ),
      );
    } else if (text.startsWith('## ')) {
      flush();
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Text(
            text.substring(3).trim(),
            style: const TextStyle(
              color: ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
        ),
      );
    } else if (text.startsWith('- ')) {
      flush();
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Text(
                  '•  ',
                  style: TextStyle(color: green, fontSize: 14.5, height: 1.55),
                ),
              ),
              Expanded(
                child: Text.rich(
                  _inline(text.substring(2).trim()),
                  style: const TextStyle(
                    color: ink,
                    fontSize: 14.5,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      paragraph.add(text.trim());
    }
  }
  flush();
  return widgets;
}

/// Splits on `**` so every other piece is bold.
TextSpan _inline(String text) {
  final pieces = text.split('**');
  return TextSpan(
    children: [
      for (var i = 0; i < pieces.length; i++)
        if (pieces[i].isNotEmpty)
          TextSpan(
            text: pieces[i],
            style: i.isOdd
                ? const TextStyle(fontWeight: FontWeight.w700)
                : null,
          ),
    ],
  );
}
