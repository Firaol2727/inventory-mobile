import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import '../widgets/koo_logo.dart';
import '../widgets/language_picker.dart';

/// A short swipeable tour of what Koo does. Shown the first time the app is
/// opened, and again from More → How Koo works.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.state,
    required this.onDone,
    this.showLanguage = true,
  });
  final AppState state;
  final VoidCallback onDone;

  /// Offer the language button (on first open, before anything is chosen).
  final bool showLanguage;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _Page {
  const _Page(this.tint, this.art, this.title, this.body, this.points);
  final Color tint;
  final Widget art;
  final String title;
  final String body;
  final List<String> points;
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_Page> _pages(AppLocalizations t) => [
    _Page(
      const Color(0xffe5f2ef),
      const _IntroArt(),
      t.welcomeIntroTitle,
      t.welcomeIntroBody,
      [t.welcomeIntroPoint1, t.welcomeIntroPoint2, t.welcomeIntroPoint3],
    ),
    _Page(
      const Color(0xfffff3e3),
      const _StockArt(),
      t.welcomeStockTitle,
      t.welcomeStockBody,
      [t.welcomeStockPoint1, t.welcomeStockPoint2, t.welcomeStockPoint3],
    ),
    _Page(
      const Color(0xffe8eefb),
      const _SellArt(),
      t.welcomeSellTitle,
      t.welcomeSellBody,
      [t.welcomeSellPoint1, t.welcomeSellPoint2, t.welcomeSellPoint3],
    ),
    _Page(
      const Color(0xffe9f5e9),
      const _ProfitArt(),
      t.welcomeProfitTitle,
      t.welcomeProfitBody,
      [t.welcomeProfitPoint1, t.welcomeProfitPoint2, t.welcomeProfitPoint3],
    ),
    _Page(
      const Color(0xfff2eafa),
      const _TeamArt(),
      t.welcomeTeamTitle,
      t.welcomeTeamBody,
      [t.welcomeTeamPoint1, t.welcomeTeamPoint2, t.welcomeTeamPoint3],
    ),
  ];

  void _next(int count) {
    if (_index >= count - 1) {
      widget.onDone();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final pages = _pages(t);
    final last = _index == pages.length - 1;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  if (widget.showLanguage)
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: LanguageButton(state: widget.state),
                      ),
                    )
                  else
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: widget.onDone,
                      icon: const Icon(Icons.close_rounded),
                    ),
                  if (!widget.showLanguage) const Spacer(),
                  const SizedBox(width: 8),
                  AnimatedOpacity(
                    opacity: last ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: TextButton(
                      onPressed: last ? null : widget.onDone,
                      style: TextButton.styleFrom(foregroundColor: muted),
                      child: Text(t.welcomeSkip),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => Semantics(
                  label: t.welcomePageOf(i + 1, pages.length),
                  child: _PageBody(page: pages[i]),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _index ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index ? kooGreen : line,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('welcome-next'),
                      onPressed: () => _next(pages.length),
                      style: FilledButton.styleFrom(
                        backgroundColor: kooGreen,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      iconAlignment: IconAlignment.end,
                      icon: Icon(
                        last
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        last ? t.welcomeStart : t.next,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});
  final _Page page;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final artHeight = (constraints.maxHeight * .5).clamp(170.0, 380.0);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: artHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                color: page.tint,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Center(
                child: FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: ExcludeSemantics(child: page.art),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 26),
            Text(
              page.title,
              style: const TextStyle(
                fontSize: 27,
                height: 1.2,
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
                color: ink,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              page.body,
              style: const TextStyle(color: muted, fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 18),
            for (final point in page.points)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 1),
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Color(0xffdcefeb),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: kooGreen,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        point,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 14.5,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Illustrations: small app-like mock-ups built from shapes, icons and numbers
// only, so they need no translation.

BoxDecoration _card([double radius = 18]) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: const [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 8)),
  ],
);

Widget _bar(double width, {Color color = const Color(0xffe3e8e6)}) => Container(
  width: width,
  height: 9,
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(9),
  ),
);

Widget _bubble(IconData icon, Color color, Color background) => Container(
  width: 52,
  height: 52,
  decoration: _card(18).copyWith(color: background),
  child: Icon(icon, color: color, size: 26),
);

class _IntroArt extends StatelessWidget {
  const _IntroArt();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    height: 200,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 150,
          height: 150,
          decoration: const BoxDecoration(
            color: Color(0x33177e73),
            shape: BoxShape.circle,
          ),
        ),
        const KooMark(size: 96),
        Positioned(
          left: 6,
          top: 18,
          child: _bubble(
            Icons.inventory_2_rounded,
            kooAmberDark,
            const Color(0xfffff3e3),
          ),
        ),
        Positioned(
          right: 4,
          top: 34,
          child: _bubble(
            Icons.receipt_long_rounded,
            const Color(0xff3b63b8),
            const Color(0xffe8eefb),
          ),
        ),
        Positioned(
          right: 34,
          bottom: 6,
          child: _bubble(
            Icons.trending_up_rounded,
            kooGreen,
            const Color(0xffe5f2ef),
          ),
        ),
      ],
    ),
  );
}

class _StockArt extends StatelessWidget {
  const _StockArt();

  Widget _row(IconData icon, Color tint, double name, String qty, bool low) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: ink),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(name, color: const Color(0xffcfd7d4)),
                const SizedBox(height: 7),
                _bar(name * .55),
              ],
            ),
            const SizedBox(width: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: low ? const Color(0xfffff0dc) : const Color(0xffe5f2ef),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  if (low) ...[
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 14,
                      color: kooAmberDark,
                    ),
                    const SizedBox(width: 3),
                  ],
                  Text(
                    qty,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: low ? kooAmberDark : kooGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Container(
    width: 260,
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    decoration: _card(),
    child: Column(
      children: [
        _row(
          Icons.local_drink_rounded,
          const Color(0xffe8eefb),
          92,
          '48',
          false,
        ),
        _row(
          Icons.bakery_dining_rounded,
          const Color(0xfffff3e3),
          76,
          '3',
          true,
        ),
        _row(Icons.soap_rounded, const Color(0xfff2eafa), 84, '21', false),
      ],
    ),
  );
}

class _SellArt extends StatelessWidget {
  const _SellArt();

  Widget _line(String qty, double name, String amount) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Text(
          qty,
          style: const TextStyle(color: muted, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 10),
        _bar(name),
        const Spacer(),
        Text(
          amount,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    height: 236,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 230,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: _card(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.receipt_long_rounded, color: kooGreen),
                  const SizedBox(width: 8),
                  _bar(70, color: const Color(0xffcfd7d4)),
                ],
              ),
              const SizedBox(height: 8),
              _line('2×', 70, '60'),
              _line('1×', 54, '450'),
              _line('3×', 82, '90'),
              const Divider(height: 18),
              const Row(
                children: [
                  Spacer(),
                  Text(
                    '600',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: kooGreen,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x40177e73),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ProfitArt extends StatelessWidget {
  const _ProfitArt();
  @override
  Widget build(BuildContext context) {
    const heights = [46.0, 70, 58, 92, 78, 110, 128];
    return Container(
      width: 260,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _bar(64, color: const Color(0xffcfd7d4)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xffe5f2ef),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.trending_up_rounded, size: 16, color: kooGreen),
                    SizedBox(width: 3),
                    Text(
                      '+18%',
                      style: TextStyle(
                        color: kooGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < heights.length; i++)
                  Container(
                    width: 22,
                    height: heights[i].toDouble(),
                    decoration: BoxDecoration(
                      color: i == heights.length - 1
                          ? kooGreen
                          : const Color(0xffbfe0da),
                      borderRadius: BorderRadius.circular(7),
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

class _TeamArt extends StatelessWidget {
  const _TeamArt();

  Widget _person(Color color, {bool owner = false}) => Column(
    children: [
      Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: owner ? 32 : 26,
            backgroundColor: color,
            child: Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: owner ? 34 : 28,
            ),
          ),
          if (owner)
            const Positioned(
              right: -4,
              top: -6,
              child: CircleAvatar(
                radius: 13,
                backgroundColor: kooAmber,
                child: Icon(Icons.star_rounded, size: 17, color: Colors.white),
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      _bar(owner ? 54 : 40),
    ],
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 270,
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          decoration: _card(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _person(const Color(0xff8e6cc4)),
              const SizedBox(width: 16),
              _person(kooGreen, owner: true),
              const SizedBox(width: 16),
              _person(const Color(0xff3b63b8)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _chip(Icons.storefront_rounded, '2'),
            const SizedBox(width: 10),
            _chip(Icons.lock_rounded, 'PIN'),
          ],
        ),
      ],
    ),
  );

  Widget _chip(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: _card(20),
    child: Row(
      children: [
        Icon(icon, size: 18, color: kooGreen),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.w800, color: ink),
        ),
      ],
    ),
  );
}
