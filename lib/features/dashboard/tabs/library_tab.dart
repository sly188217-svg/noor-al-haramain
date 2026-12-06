import 'package:flutter/material.dart';
import 'package:noor_al_haramain_global/features/library/models/book_model.dart';
import 'library_book_detail.dart';

import '../../../core/widgets/sacred_luxury_ui.dart';

class LibraryTab extends StatefulWidget {
  const LibraryTab({super.key});
  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  String _searchQuery = '';
  String _selectedCategory = 'all';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _books = [
    {
      'title': 'مسند الإمام أحمد بن حنبل',
      'author': 'الإمام أحمد بن حنبل',
      'category': 'الحديث',
      'description':
          'أكبر كتب السنة النبوية، جمع فيه الإمام أحمد أكثر من 27000 حديث.',
      'hadithCount': 27000,
      'chapters': 97,
      'icon': '📚'
    },
    {
      'title': 'كتاب الأم',
      'author': 'الإمام الشافعي',
      'category': 'الفقه',
      'description':
          'من أهم كتب الفقه الإسلامي، يوضح أصول مذهب الإمام الشافعي.',
      'hadithCount': 0,
      'chapters': 54,
      'icon': '⚖️'
    },
    {
      'title': 'الرسالة',
      'author': 'الإمام الشافعي',
      'category': 'الفقه',
      'description': 'أول كتاب يؤصل لعلم أصول الفقه في التاريخ الإسلامي.',
      'hadithCount': 0,
      'chapters': 37,
      'icon': '📜'
    },
    {
      'title': 'صحيح البخاري',
      'author': 'الإمام البخاري',
      'category': 'الحديث',
      'description':
          'أصح كتاب بعد كتاب الله، جمع فيه الإمام البخاري الأحاديث الصحيحة.',
      'hadithCount': 7275,
      'chapters': 97,
      'icon': '📖'
    },
    {
      'title': 'صحيح مسلم',
      'author': 'الإمام مسلم',
      'category': 'الحديث',
      'description': 'ثاني أصح كتب الحديث، يتميز بجمع طرق الحديث ورواياته.',
      'hadithCount': 5362,
      'chapters': 54,
      'icon': '📗'
    },
    {
      'title': 'سنن أبي داود',
      'author': 'الإمام أبو داود',
      'category': 'الحديث',
      'description': 'من كتب السنن المعتمدة، يحتوي على أحاديث الأحكام.',
      'hadithCount': 4800,
      'chapters': 37,
      'icon': '📘'
    },
    {
      'title': 'جامع الترمذي',
      'author': 'الإمام الترمذي',
      'category': 'الحديث',
      'description': 'من أهم كتب الحديث، يذكر درجة الحديث (صحيح، حسن، ضعيف).',
      'hadithCount': 3956,
      'chapters': 46,
      'icon': '📙'
    },
    {
      'title': 'سنن ابن ماجه',
      'author': 'الإمام ابن ماجه',
      'category': 'الحديث',
      'description': 'من كتب السنن، يتميز باحتوائه على أحاديث كثيرة.',
      'hadithCount': 4341,
      'chapters': 37,
      'icon': '📕'
    },
    {
      'title': 'الموطأ',
      'author': 'الإمام مالك بن أنس',
      'category': 'الحديث',
      'description':
          'أول كتاب حديثي فقهي، رتبه الإمام مالك على الأبواب الفقهية.',
      'hadithCount': 1720,
      'chapters': 61,
      'icon': '📔'
    },
    {
      'title': 'تفسير ابن كثير',
      'author': 'الحافظ ابن كثير',
      'category': 'التفسير',
      'description': 'من أفضل كتب التفسير، يعتمد على التفسير بالمأثور.',
      'hadithCount': 0,
      'chapters': 114,
      'icon': '🔍'
    },
    {
      'title': 'تفسير الطبري',
      'author': 'الإمام الطبري',
      'category': 'التفسير',
      'description': 'جامع البيان عن تأويل آي القرآن، من أعظم كتب التفسير.',
      'hadithCount': 0,
      'chapters': 114,
      'icon': '🌊'
    },
    {
      'title': 'البداية والنهاية',
      'author': 'الحافظ ابن كثير',
      'category': 'السيرة',
      'description': 'موسوعة تاريخية إسلامية تبدأ من خلق آدم إلى عصر المؤلف.',
      'hadithCount': 0,
      'chapters': 40,
      'icon': '📜'
    },
    {
      'title': 'سير أعلام النبلاء',
      'author': 'الإمام الذهبي',
      'category': 'السيرة',
      'description': 'موسوعة ضخمة في تراجم العلماء والصحابة والتابعين.',
      'hadithCount': 0,
      'chapters': 50,
      'icon': '👤'
    },
    {
      'title': 'رياض الصالحين',
      'author': 'الإمام النووي',
      'category': 'الفقه',
      'description': 'كتاب يجمع أحاديث في الأخلاق والآداب الإسلامية.',
      'hadithCount': 1896,
      'chapters': 372,
      'icon': '🌿'
    },
    {
      'title': 'الأذكار',
      'author': 'الإمام النووي',
      'category': 'الفقه',
      'description': 'كتاب جامع للأذكار النبوية في جميع الأحوال.',
      'hadithCount': 1200,
      'chapters': 100,
      'icon': '📿'
    },
  ];

  List<Map<String, dynamic>> get _filteredBooks {
    return _books.where((book) {
      final matchesQuery = _searchQuery.isEmpty ||
          book['title']!.toString().contains(_searchQuery) ||
          book['author']!.toString().contains(_searchQuery);
      final matchesCategory =
          _selectedCategory == 'all' || book['category'] == _selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  int _countByCategory(String category) {
    if (category == 'all') return _books.length;
    return _books.where((b) => b['category'] == category).length;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SacredBackgroundScaffold(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: LuxuryGlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: '🔍 ابحث عن كتاب، مؤلف، أو موضوع...',
                  hintStyle: TextStyle(color: LuxuryPalette.textMuted),
                  prefixIcon:
                      Icon(Icons.search, color: LuxuryPalette.goldPrimary),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildCategoryChip('📚 الكل', 'all', _countByCategory('all')),
                _buildCategoryChip(
                    '📖 الحديث', 'الحديث', _countByCategory('الحديث')),
                _buildCategoryChip(
                    '📖 التفسير', 'التفسير', _countByCategory('التفسير')),
                _buildCategoryChip(
                    '⚖️ الفقه', 'الفقه', _countByCategory('الفقه')),
                _buildCategoryChip(
                    '🕌 السيرة', 'السيرة', _countByCategory('السيرة')),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _filteredBooks.isEmpty
                ? const Center(
                    child: Text('لا توجد كتب',
                        style: TextStyle(color: Colors.white)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredBooks.length,
                    itemBuilder: (context, index) {
                      final book = _filteredBooks[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: LuxuryGlassCard(
                          padding: const EdgeInsets.all(12),
                          child: Material(color: Colors.transparent, child: ListTile(
                            tileColor: Colors.transparent,
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              width: 50,
                              height: 60,
                              decoration: BoxDecoration(
                                color: LuxuryPalette.goldPrimary
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: LuxuryPalette.goldPrimary
                                        .withValues(alpha: 0.4)),
                              ),
                              child: Center(
                                  child: Text(book['icon']!,
                                      style: const TextStyle(fontSize: 28))),
                            ),
                            title: Text(book['title']!,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Amiri')),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text('✍️ ${book['author']}',
                                    style: const TextStyle(
                                        color: LuxuryPalette.goldPrimary,
                                        fontSize: 12)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: LuxuryPalette.goldPrimary
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6)),
                                  child: Text(book['category']!,
                                      style: const TextStyle(
                                          color: LuxuryPalette.goldPrimary,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios,
                                color: LuxuryPalette.goldPrimary, size: 14),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => BookDetailScreen(
                                        book: BookModel.fromJson(book)))),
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

  Widget _buildCategoryChip(String label, String value, int count) {
    final isSelected = _selectedCategory == value;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: ChoiceChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                    color:
                        isSelected ? LuxuryPalette.midnightTop : Colors.white,
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal)),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.black12
                        : LuxuryPalette.goldPrimary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8)),
                child: Text('$count',
                    style: TextStyle(
                        color: isSelected
                            ? LuxuryPalette.midnightTop
                            : LuxuryPalette.goldPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ],
        ),
        selected: isSelected,
        selectedColor: LuxuryPalette.goldPrimary,
        backgroundColor: LuxuryPalette.midnightBottom,
        side: BorderSide(
            color: isSelected ? LuxuryPalette.goldPrimary : Colors.white12),
        onSelected: (selected) {
          if (selected) setState(() => _selectedCategory = value);
        },
      ),
    );
  }
}
