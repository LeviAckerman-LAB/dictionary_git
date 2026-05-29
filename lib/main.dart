import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MyApp());
}

// ── Theme ─────────────────────────────────────────────────────────
class AppTheme {
  static const navy = Color(0xFF0D1B2A);
  static const ink = Color(0xFF1C2B3A);
  static const slate = Color(0xFF2E4057);
  static const steel = Color(0xFF4A6FA5);
  static const sky = Color(0xFF5B9BD5);
  static const accent = Color(0xFFE8A838);
  static const mint = Color(0xFF2ECC8F);
  static const rose = Color(0xFFE05C6B);
  static const cream = Color(0xFFFAF9F6);
  static const offWhite = Color(0xFFF0EEE9);
  static const muted = Color(0xFF8A9BB0);
  static const divider = Color(0xFFE4E8EF);
  static const ph1 = Color(0xFF0038A8); // PH blue
  static const ph2 = Color(0xFFCE1126); // PH red
  static const phYellow = Color(0xFFFCD116); // PH yellow
}

// ── Language Model ────────────────────────────────────────────────
class AppLanguage {
  final String code, name, flag, nativeName;
  const AppLanguage({
    required this.code,
    required this.name,
    required this.flag,
    required this.nativeName,
  });
}

const kLanguages = [
  AppLanguage(code: 'en', name: 'English', flag: '🇺🇸', nativeName: 'English'),
  AppLanguage(
    code: 'tl',
    name: 'Filipino',
    flag: '🇵🇭',
    nativeName: 'Filipino / Tagalog',
  ),
  AppLanguage(code: 'hi', name: 'Hindi', flag: '🇮🇳', nativeName: 'हिन्दी'),
  AppLanguage(code: 'es', name: 'Spanish', flag: '🇪🇸', nativeName: 'Español'),
  AppLanguage(code: 'fr', name: 'French', flag: '🇫🇷', nativeName: 'Français'),
  AppLanguage(code: 'de', name: 'German', flag: '🇩🇪', nativeName: 'Deutsch'),
  AppLanguage(
    code: 'it',
    name: 'Italian',
    flag: '🇮🇹',
    nativeName: 'Italiano',
  ),
  AppLanguage(code: 'ja', name: 'Japanese', flag: '🇯🇵', nativeName: '日本語'),
  AppLanguage(code: 'ko', name: 'Korean', flag: '🇰🇷', nativeName: '한국어'),
  AppLanguage(code: 'ru', name: 'Russian', flag: '🇷🇺', nativeName: 'Русский'),
  AppLanguage(
    code: 'pt-BR',
    name: 'Portuguese (BR)',
    flag: '🇧🇷',
    nativeName: 'Português',
  ),
  AppLanguage(code: 'ar', name: 'Arabic', flag: '🇸🇦', nativeName: 'العربية'),
  AppLanguage(code: 'tr', name: 'Turkish', flag: '🇹🇷', nativeName: 'Türkçe'),
  AppLanguage(code: 'zh', name: 'Chinese', flag: '🇨🇳', nativeName: '中文'),
];

const kSuggestions = {
  'en': ['Serendipity', 'Ephemeral', 'Resilience', 'Eloquent', 'Luminous'],
  'tl': ['Pagmamahal', 'Kalayaan', 'Pag-asa', 'Katapangan', 'Kagandahan'],
  'hi': ['स्वतंत्रता', 'आशा', 'प्रकाश', 'प्रेम', 'सपना'],
  'es': ['Libertad', 'Esperanza', 'Corazón', 'Mariposa', 'Lluvia'],
  'fr': ['Liberté', 'Amour', 'Lumière', 'Espoir', 'Jardin'],
  'de': ['Freiheit', 'Hoffnung', 'Licht', 'Freude', 'Liebe'],
  'it': ['Bellezza', 'Speranza', 'Libertà', 'Amore', 'Cielo'],
  'ja': ['自由', '希望', '光', '愛', '夢'],
  'ko': ['자유', '희망', '빛', '사랑', '꿈'],
  'ru': ['Свобода', 'Надежда', 'Свет', 'Любовь', 'Мечта'],
  'pt-BR': ['Liberdade', 'Esperança', 'Luz', 'Amor', 'Sonho'],
  'ar': ['حرية', 'أمل', 'نور', 'حب', 'حلم'],
  'tr': ['Özgürlük', 'Umut', 'Işık', 'Sevgi', 'Hayal'],
  'zh': ['自由', '希望', '光明', '爱', '梦想'],
};

// ── App Root ──────────────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sharil Ackerman Dictionary',
      theme: ThemeData(
        scaffoldBackgroundColor: AppTheme.cream,
        colorScheme: ColorScheme.light(
          primary: AppTheme.navy,
          secondary: AppTheme.steel,
        ),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

// ── Main Shell ────────────────────────────────────────────────────
class MainShell extends StatefulWidget {
  const MainShell({Key? key}) : super(key: key);
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  AppLanguage _lang = kLanguages[0];
  final List<String> _bookmarks = [];
  final List<Map<String, String>> _history = [];

  void _setLang(AppLanguage l) => setState(() => _lang = l);
  void _addBookmark(String w) => setState(() {
    if (!_bookmarks.contains(w)) _bookmarks.insert(0, w);
  });
  void _removeBookmark(String w) => setState(() => _bookmarks.remove(w));
  void _addHistory(String w, String l) => setState(() {
    _history.removeWhere((h) => h['word'] == w && h['lang'] == l);
    _history.insert(0, {'word': w, 'lang': l});
    if (_history.length > 30) _history.removeLast();
  });

  @override
  Widget build(BuildContext context) {
    final pages = [
      SearchPage(
        lang: _lang,
        bookmarks: _bookmarks,
        onBookmark: _addBookmark,
        onUnbookmark: _removeBookmark,
        onSearch: _addHistory,
        onLanguageChange: _setLang,
      ),
      HistoryPage(history: _history),
      BookmarksPage(bookmarks: _bookmarks, onRemove: _removeBookmark),
    ];
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
        child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
      ),
      bottomNavigationBar: _BottomNav(
        current: _tab,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

// ── Bottom Nav ────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.current, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.search_rounded,
                label: 'Search',
                active: current == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.history_rounded,
                label: 'History',
                active: current == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.bookmark_rounded,
                label: 'Saved',
                active: current == 2,
                onTap: () => onTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.navy.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? AppTheme.navy : AppTheme.muted,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                color: active ? AppTheme.navy : AppTheme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Language Picker ───────────────────────────────────────────────
void showLanguagePicker(
  BuildContext ctx,
  AppLanguage current,
  ValueChanged<AppLanguage> onSelect,
) {
  showModalBottomSheet(
    context: ctx,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _LanguagePicker(current: current, onSelect: onSelect),
  );
}

class _LanguagePicker extends StatefulWidget {
  final AppLanguage current;
  final ValueChanged<AppLanguage> onSelect;
  const _LanguagePicker({required this.current, required this.onSelect});
  @override
  State<_LanguagePicker> createState() => _LanguagePickerState();
}

class _LanguagePickerState extends State<_LanguagePicker> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final filtered = kLanguages
        .where(
          (l) =>
              l.name.toLowerCase().contains(_q.toLowerCase()) ||
              l.nativeName.toLowerCase().contains(_q.toLowerCase()),
        )
        .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.ph1, AppTheme.ph2],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.language_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Language',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                    Text(
                      '14 languages available',
                      style: TextStyle(fontSize: 12, color: AppTheme.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.offWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: const InputDecoration(
                  hintText: 'Search language...',
                  hintStyle: TextStyle(color: AppTheme.muted, fontSize: 14),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppTheme.muted,
                    size: 18,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final lang = filtered[i];
                final selected = lang.code == widget.current.code;
                final isFilipino = lang.code == 'tl';
                return GestureDetector(
                  onTap: () {
                    widget.onSelect(lang);
                    Navigator.pop(context);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.navy : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? AppTheme.navy
                            : isFilipino
                            ? AppTheme.ph1.withOpacity(0.35)
                            : AppTheme.divider,
                        width: isFilipino && !selected ? 1.5 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Text(lang.flag, style: const TextStyle(fontSize: 26)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    lang.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? Colors.white
                                          : AppTheme.navy,
                                    ),
                                  ),
                                  if (isFilipino) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppTheme.phYellow
                                            : AppTheme.phYellow.withOpacity(
                                                0.25,
                                              ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        'Pinoy 🌟',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: selected
                                              ? AppTheme.navy
                                              : const Color(0xFF8B6914),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                lang.nativeName,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: selected
                                      ? Colors.white60
                                      : AppTheme.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.accent,
                            size: 22,
                          )
                        else
                          Icon(
                            Icons.chevron_right_rounded,
                            color: AppTheme.muted.withOpacity(0.5),
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Search Page ───────────────────────────────────────────────────
class SearchPage extends StatefulWidget {
  final AppLanguage lang;
  final List<String> bookmarks;
  final ValueChanged<String> onBookmark, onUnbookmark;
  final void Function(String, String) onSearch;
  final ValueChanged<AppLanguage> onLanguageChange;
  const SearchPage({
    Key? key,
    required this.lang,
    required this.bookmarks,
    required this.onBookmark,
    required this.onUnbookmark,
    required this.onSearch,
    required this.onLanguageChange,
  }) : super(key: key);
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  bool _loading = false, _searched = false;
  String _error = '';
  Map<String, dynamic>? _result;

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _search(String word) async {
    if (word.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _searched = true;
      _error = '';
      _result = null;
    });
    _focus.unfocus();
    widget.onSearch(word.trim(), widget.lang.name);
    try {
      final url = Uri.parse(
        'https://api.dictionaryapi.dev/api/v2/entries/${widget.lang.code}/${word.trim()}',
      );
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as List;
        setState(() {
          _result = data[0];
          _loading = false;
        });
      } else {
        setState(() {
          _error = widget.lang.code == 'tl'
              ? 'Walang kahulugan na nahanap para sa "${word.trim()}".\nSubukan ang ibang salita.'
              : 'No definition found for "${word.trim()}" in ${widget.lang.name}.';
          _loading = false;
        });
      }
    } catch (_) {
      setState(() {
        _error = widget.lang.code == 'tl'
            ? 'Walang koneksyon. Subukan ulit.'
            : 'Connection failed. Check your internet.';
        _loading = false;
      });
    }
  }

  void _clear() => setState(() {
    _ctrl.clear();
    _searched = false;
    _result = null;
    _error = '';
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SearchHeader(
          ctrl: _ctrl,
          focus: _focus,
          lang: widget.lang,
          onSearch: _search,
          onClear: _clear,
          onLangTap: () =>
              showLanguagePicker(context, widget.lang, widget.onLanguageChange),
        ),
        Expanded(
          child: _loading
              ? _LoadingView(lang: widget.lang)
              : !_searched
              ? _LandingView(
                  lang: widget.lang,
                  onTap: (w) {
                    _ctrl.text = w;
                    _search(w);
                  },
                  onLangTap: () => showLanguagePicker(
                    context,
                    widget.lang,
                    widget.onLanguageChange,
                  ),
                )
              : _error.isNotEmpty
              ? _ErrorView(message: _error)
              : _result != null
              ? _ResultView(
                  data: _result!,
                  lang: widget.lang,
                  isBookmarked: widget.bookmarks.contains(_result!['word']),
                  onBookmark: () => widget.onBookmark(_result!['word']),
                  onUnbookmark: () => widget.onUnbookmark(_result!['word']),
                  onSynonymTap: (s) {
                    _ctrl.text = s;
                    _search(s);
                  },
                )
              : const SizedBox(),
        ),
      ],
    );
  }
}

// ── Search Header ─────────────────────────────────────────────────
class _SearchHeader extends StatefulWidget {
  final TextEditingController ctrl;
  final FocusNode focus;
  final AppLanguage lang;
  final ValueChanged<String> onSearch;
  final VoidCallback onClear, onLangTap;
  const _SearchHeader({
    required this.ctrl,
    required this.focus,
    required this.lang,
    required this.onSearch,
    required this.onClear,
    required this.onLangTap,
  });
  @override
  State<_SearchHeader> createState() => _SearchHeaderState();
}

class _SearchHeaderState extends State<_SearchHeader> {
  bool _hasText = false;
  @override
  void initState() {
    super.initState();
    widget.ctrl.addListener(
      () => setState(() => _hasText = widget.ctrl.text.isNotEmpty),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFilipino = widget.lang.code == 'tl';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App name row
              Row(
                children: [
                  // Logo with PH flag colors if Filipino
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isFilipino
                            ? [AppTheme.ph1, AppTheme.ph2]
                            : [AppTheme.navy, AppTheme.slate],
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sharil Ackerman',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.navy,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'Dictionary • ${widget.lang.flag} ${widget.lang.name}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Language button
                  GestureDetector(
                    onTap: widget.onLangTap,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isFilipino
                            ? AppTheme.ph1.withOpacity(0.08)
                            : AppTheme.navy.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isFilipino
                              ? AppTheme.ph1.withOpacity(0.3)
                              : AppTheme.navy.withOpacity(0.15),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.lang.flag,
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.lang.code.toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: isFilipino ? AppTheme.ph1 : AppTheme.navy,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.expand_more_rounded,
                            size: 16,
                            color: isFilipino ? AppTheme.ph1 : AppTheme.navy,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Search bar
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.offWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 14),
                      child: Icon(
                        Icons.search_rounded,
                        color: AppTheme.muted,
                        size: 20,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: widget.ctrl,
                        focusNode: widget.focus,
                        textInputAction: TextInputAction.search,
                        onSubmitted: widget.onSearch,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.navy,
                        ),
                        decoration: InputDecoration(
                          hintText: isFilipino
                              ? 'Maghanap ng salita...'
                              : 'Search a word...',
                          hintStyle: const TextStyle(
                            color: AppTheme.muted,
                            fontWeight: FontWeight.w400,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                    if (_hasText)
                      GestureDetector(
                        onTap: widget.onClear,
                        child: const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(
                            Icons.cancel_rounded,
                            color: AppTheme.muted,
                            size: 20,
                          ),
                        ),
                      ),
                    GestureDetector(
                      onTap: () => widget.onSearch(widget.ctrl.text),
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isFilipino
                                ? [AppTheme.ph1, AppTheme.ph2]
                                : [AppTheme.navy, AppTheme.slate],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isFilipino ? 'Hanapin' : 'Search',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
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
      ),
    );
  }
}

// ── Landing View ──────────────────────────────────────────────────
class _LandingView extends StatelessWidget {
  final AppLanguage lang;
  final ValueChanged<String> onTap;
  final VoidCallback onLangTap;
  const _LandingView({
    required this.lang,
    required this.onTap,
    required this.onLangTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFilipino = lang.code == 'tl';
    final suggestions = kSuggestions[lang.code] ?? kSuggestions['en']!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isFilipino
                    ? [AppTheme.ph1, const Color(0xFF002080)]
                    : [AppTheme.navy, AppTheme.slate],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isFilipino
                            ? AppTheme.phYellow.withOpacity(0.25)
                            : AppTheme.accent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        isFilipino
                            ? '🇵🇭 SHARIL ACKERMAN DIKSYUNARYO'
                            : '📖 SHARIL ACKERMAN DICTIONARY',
                        style: TextStyle(
                          color: isFilipino
                              ? AppTheme.phYellow
                              : AppTheme.accent,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  isFilipino
                      ? 'Maghanap ng\nAnumang Salita'
                      : 'Search Any\nWord in the World',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isFilipino
                      ? '${kLanguages.length} wika • libreng gamitin'
                      : '${kLanguages.length} languages • free to use',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.55),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                if (isFilipino)
                  // Philippine flag strip
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      gradient: const LinearGradient(
                        colors: [
                          AppTheme.ph1,
                          AppTheme.ph1,
                          AppTheme.ph2,
                          AppTheme.ph2,
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                // Language chips
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kLanguages
                      .take(7)
                      .map(
                        (l) => GestureDetector(
                          onTap: onLangTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: l.code == lang.code
                                  ? (isFilipino
                                        ? AppTheme.phYellow
                                        : AppTheme.accent)
                                  : Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${l.flag} ${l.code.toUpperCase()}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: l.code == lang.code
                                    ? AppTheme.navy
                                    : Colors.white70,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Filipino special section
          if (isFilipino) ...[
            Row(
              children: [
                const Text('🇵🇭', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                const Text(
                  'Mga Salitang Subukan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
              ],
            ),
          ] else ...[
            Text(
              'Try in ${lang.name}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.navy,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions
                .map(
                  (w) => GestureDetector(
                    onTap: () => onTap(w),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isFilipino
                              ? AppTheme.ph1.withOpacity(0.2)
                              : AppTheme.divider,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        w,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isFilipino ? AppTheme.ph1 : AppTheme.ink,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          const Text(
            'All Languages',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.navy,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.5,
            children: kLanguages.map((l) {
              final isActive = l.code == lang.code;
              final isPh = l.code == 'tl';
              return GestureDetector(
                onTap: onLangTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isActive
                        ? (isPh ? AppTheme.ph1 : AppTheme.navy)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: isPh && !isActive
                          ? AppTheme.ph1.withOpacity(0.3)
                          : AppTheme.divider,
                      width: isPh && !isActive ? 1.5 : 1,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: (isPh ? AppTheme.ph1 : AppTheme.navy)
                                  .withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l.flag, style: const TextStyle(fontSize: 22)),
                      const SizedBox(height: 3),
                      Text(
                        l.name.split(' ').first,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isActive ? Colors.white : AppTheme.ink,
                        ),
                      ),
                      if (isPh && !isActive)
                        const Text('⭐', style: TextStyle(fontSize: 8)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          // Footer credit
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Sharil Ackerman Dictionary • ${kLanguages.length} Languages',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Loading View ──────────────────────────────────────────────────
class _LoadingView extends StatelessWidget {
  final AppLanguage lang;
  const _LoadingView({required this.lang});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation(
              lang.code == 'tl' ? AppTheme.ph1 : AppTheme.navy,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          lang.code == 'tl' ? 'Naghahanap...' : 'Looking it up...',
          style: const TextStyle(color: AppTheme.muted, fontSize: 14),
        ),
      ],
    ),
  );
}

// ── Error View ────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 56,
            color: AppTheme.muted.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.muted,
              height: 1.6,
            ),
          ),
        ],
      ),
    ),
  );
}

// ── Result View ───────────────────────────────────────────────────
class _ResultView extends StatefulWidget {
  final Map<String, dynamic> data;
  final AppLanguage lang;
  final bool isBookmarked;
  final VoidCallback onBookmark, onUnbookmark;
  final ValueChanged<String> onSynonymTap;
  const _ResultView({
    required this.data,
    required this.lang,
    required this.isBookmarked,
    required this.onBookmark,
    required this.onUnbookmark,
    required this.onSynonymTap,
  });
  @override
  State<_ResultView> createState() => _ResultViewState();
}

class _ResultViewState extends State<_ResultView>
    with TickerProviderStateMixin {
  late AnimationController _entry;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late TabController _tabs;
  late List<Map<String, dynamic>> _meanings;

  @override
  void initState() {
    super.initState();
    _entry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fade = CurvedAnimation(parent: _entry, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entry, curve: Curves.easeOutCubic));
    _parseMeanings();
    _tabs = TabController(
      length: _meanings.isEmpty ? 1 : _meanings.length,
      vsync: this,
    );
    _entry.forward();
  }

  void _parseMeanings() {
    _meanings = [];
    for (var m in (widget.data['meanings'] as List? ?? [])) {
      List<String> defs = [], exs = [], syns = [];
      for (var d in (m['definitions'] as List? ?? []).take(4)) {
        defs.add(d['definition'] ?? '');
        if (d['example'] != null) exs.add(d['example']);
      }
      for (var s in (m['synonyms'] as List? ?? []).take(8))
        syns.add(s.toString());
      _meanings.add({
        'partOfSpeech': m['partOfSpeech'] ?? '',
        'definitions': defs,
        'examples': exs,
        'synonyms': syns,
      });
    }
  }

  @override
  void dispose() {
    _entry.dispose();
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.data['word'] ?? '';
    final phonetic = widget.data['phonetic'] ?? '';
    final isFilipino = widget.lang.code == 'tl';

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  widget.lang.flag,
                                  style: const TextStyle(fontSize: 16),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  widget.lang.name,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.muted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              word,
                              style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.navy,
                                letterSpacing: -0.8,
                              ),
                            ),
                            if (phonetic.isNotEmpty)
                              Text(
                                phonetic,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.isBookmarked
                            ? widget.onUnbookmark
                            : widget.onBookmark,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: widget.isBookmarked
                                ? AppTheme.accent.withOpacity(0.1)
                                : AppTheme.offWhite,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: widget.isBookmarked
                                  ? AppTheme.accent
                                  : AppTheme.divider,
                            ),
                          ),
                          child: Icon(
                            widget.isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: widget.isBookmarked
                                ? AppTheme.accent
                                : AppTheme.muted,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_meanings.isNotEmpty)
                    TabBar(
                      controller: _tabs,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      labelColor: isFilipino ? AppTheme.ph1 : AppTheme.navy,
                      unselectedLabelColor: AppTheme.muted,
                      labelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                      indicatorColor: isFilipino ? AppTheme.ph1 : AppTheme.navy,
                      indicatorWeight: 2.5,
                      dividerColor: AppTheme.divider,
                      padding: EdgeInsets.zero,
                      tabs: _meanings
                          .map(
                            (m) => Tab(
                              text: (m['partOfSpeech'] as String).toUpperCase(),
                            ),
                          )
                          .toList(),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _meanings.isEmpty
                  ? const _ErrorView(message: 'No definitions available.')
                  : TabBarView(
                      controller: _tabs,
                      children: _meanings
                          .map(
                            (m) => _MeaningTab(
                              meaning: m,
                              lang: widget.lang,
                              onSynonymTap: widget.onSynonymTap,
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Meaning Tab ───────────────────────────────────────────────────
class _MeaningTab extends StatelessWidget {
  final Map<String, dynamic> meaning;
  final AppLanguage lang;
  final ValueChanged<String> onSynonymTap;
  const _MeaningTab({
    required this.meaning,
    required this.lang,
    required this.onSynonymTap,
  });

  @override
  Widget build(BuildContext context) {
    final defs = meaning['definitions'] as List<String>;
    final exs = meaning['examples'] as List<String>;
    final syns = meaning['synonyms'] as List<String>;
    final isFilipino = lang.code == 'tl';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ...defs.asMap().entries.map(
          (e) => _DefCard(
            number: e.key + 1,
            definition: e.value,
            isFilipino: isFilipino,
          ),
        ),
        if (exs.isNotEmpty) ...[
          const SizedBox(height: 4),
          _SectionLabel(
            label: isFilipino ? 'Mga Halimbawa' : 'Examples',
            icon: Icons.format_quote_rounded,
            color: AppTheme.sky,
          ),
          ...exs.map((ex) => _ExampleCard(text: ex)),
        ],
        if (syns.isNotEmpty) ...[
          const SizedBox(height: 4),
          _SectionLabel(
            label: isFilipino ? 'Mga Katulad na Salita' : 'Synonyms',
            icon: Icons.link_rounded,
            color: AppTheme.mint,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: syns
                .map(
                  (s) => GestureDetector(
                    onTap: () => onSynonymTap(s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.mint.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.mint.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.mint,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 12,
                            color: AppTheme.mint,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 20),
        Center(
          child: Text(
            'Sharil Ackerman Dictionary',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.muted.withOpacity(0.5),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ── History Page ──────────────────────────────────────────────────
class HistoryPage extends StatelessWidget {
  final List<Map<String, String>> history;
  const HistoryPage({Key? key, required this.history}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PageHeader(
              title: 'History',
              subtitle: '${history.length} searches',
            ),
            Expanded(
              child: history.isEmpty
                  ? const _EmptyState(
                      icon: Icons.history_rounded,
                      message: 'Your search history\nwill appear here',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: history.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final h = history[i];
                        final langObj = kLanguages.firstWhere(
                          (l) => l.name == h['lang'],
                          orElse: () => kLanguages[0],
                        );
                        return _WordListTile(
                          word: h['word'] ?? '',
                          subtitle: '${langObj.flag} ${h['lang']}',
                          icon: Icons.history_rounded,
                          iconColor: AppTheme.steel,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bookmarks Page ────────────────────────────────────────────────
class BookmarksPage extends StatelessWidget {
  final List<String> bookmarks;
  final ValueChanged<String> onRemove;
  const BookmarksPage({
    Key? key,
    required this.bookmarks,
    required this.onRemove,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PageHeader(
              title: 'Saved Words',
              subtitle: '${bookmarks.length} saved',
            ),
            Expanded(
              child: bookmarks.isEmpty
                  ? const _EmptyState(
                      icon: Icons.bookmark_border_rounded,
                      message: 'Words you bookmark\nwill appear here',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: bookmarks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => Dismissible(
                        key: ValueKey(bookmarks[i]),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppTheme.rose.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppTheme.rose,
                          ),
                        ),
                        onDismissed: (_) => onRemove(bookmarks[i]),
                        child: _WordListTile(
                          word: bookmarks[i],
                          subtitle: 'Swipe to remove',
                          icon: Icons.bookmark_rounded,
                          iconColor: AppTheme.accent,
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

// ── Shared Widgets ────────────────────────────────────────────────
class _PageHeader extends StatelessWidget {
  final String title, subtitle;
  const _PageHeader({required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: AppTheme.navy,
            letterSpacing: -0.5,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppTheme.muted),
        ),
      ],
    ),
  );
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _SectionLabel({
    required this.label,
    required this.icon,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    ),
  );
}

class _DefCard extends StatelessWidget {
  final int number;
  final String definition;
  final bool isFilipino;
  const _DefCard({
    required this.number,
    required this.definition,
    required this.isFilipino,
  });
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: isFilipino ? AppTheme.ph1 : AppTheme.navy,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Center(
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            definition,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.ink,
              height: 1.6,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ExampleCard extends StatelessWidget {
  final String text;
  const _ExampleCard({required this.text});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppTheme.sky.withOpacity(0.06),
      borderRadius: BorderRadius.circular(12),
      border: Border(left: BorderSide(color: AppTheme.sky, width: 3)),
    ),
    child: Text(
      '"$text"',
      style: TextStyle(
        fontSize: 13,
        color: AppTheme.ink.withOpacity(0.8),
        fontStyle: FontStyle.italic,
        height: 1.5,
      ),
    ),
  );
}

class _WordListTile extends StatelessWidget {
  final String word, subtitle;
  final IconData icon;
  final Color iconColor;
  const _WordListTile({
    required this.word,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                word,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.navy,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: AppTheme.muted),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.chevron_right_rounded,
          color: AppTheme.muted,
          size: 20,
        ),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 56, color: AppTheme.muted.withOpacity(0.3)),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            color: AppTheme.muted,
            height: 1.6,
          ),
        ),
      ],
    ),
  );
}
