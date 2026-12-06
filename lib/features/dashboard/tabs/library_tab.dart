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

  // ═══════════════════════════════════════════════════════════
  // 📚 مكتبة السلف الصالح (35 كتاباً)
  // ═══════════════════════════════════════════════════════════
  final List<Map<String, dynamic>> _books = [
    // ─────────────── الحديث ───────────────
    {'title': 'صحيح البخاري', 'author': 'الإمام البخاري', 'category': 'الحديث', 'description': 'أصح كتاب بعد كتاب الله، جمع فيه الإمام البخاري الأحاديث الصحيحة.', 'hadithCount': 7275, 'chapters': 97, 'icon': '📖'},
    {'title': 'صحيح مسلم', 'author': 'الإمام مسلم', 'category': 'الحديث', 'description': 'ثاني أصح كتب الحديث، يتميز بجمع طرق الحديث ورواياته.', 'hadithCount': 5362, 'chapters': 54, 'icon': '📗'},
    {'title': 'مسند الإمام أحمد بن حنبل', 'author': 'الإمام أحمد بن حنبل', 'category': 'الحديث', 'description': 'أكبر كتب السنة النبوية، جمع فيه الإمام أحمد أكثر من 27000 حديث.', 'hadithCount': 27000, 'chapters': 97, 'icon': '📚'},
    {'title': 'سنن أبي داود', 'author': 'الإمام أبو داود', 'category': 'الحديث', 'description': 'من كتب السنن المعتمدة، يحتوي على أحاديث الأحكام.', 'hadithCount': 4800, 'chapters': 37, 'icon': '📘'},
    {'title': 'جامع الترمذي', 'author': 'الإمام الترمذي', 'category': 'الحديث', 'description': 'من أهم كتب الحديث، يذكر درجة الحديث (صحيح، حسن، ضعيف).', 'hadithCount': 3956, 'chapters': 46, 'icon': '📙'},
    {'title': 'سنن ابن ماجه', 'author': 'الإمام ابن ماجه', 'category': 'الحديث', 'description': 'من كتب السنن، يتميز باحتوائه على أحاديث كثيرة.', 'hadithCount': 4341, 'chapters': 37, 'icon': '📕'},
    {'title': 'الموطأ', 'author': 'الإمام مالك بن أنس', 'category': 'الحديث', 'description': 'أول كتاب حديثي فقهي، رتبه الإمام مالك على الأبواب الفقهية.', 'hadithCount': 1720, 'chapters': 61, 'icon': '📔'},
    {'title': 'صحيح الترغيب والترهيب', 'author': 'الشيخ الألباني', 'category': 'الحديث', 'description': 'تصحيح أحاديث الترغيب والترهيب للمنذري، من أعظم جهود الألباني.', 'hadithCount': 4000, 'chapters': 100, 'icon': '🌟'},
    {'title': 'سلسلة الأحاديث الصحيحة', 'author': 'الشيخ الألباني', 'category': 'الحديث', 'description': 'أحاديث صحيحة مع تخريجها والكلام على أسانيدها.', 'hadithCount': 7000, 'chapters': 1, 'icon': '✨'},
    {'title': 'شرح السنة', 'author': 'الإمام البغوي', 'category': 'الحديث', 'description': 'من أهم كتب الحديث الشامل، يجمع بين الرواية والدراية.', 'hadithCount': 4435, 'chapters': 100, 'icon': '📜'},
    {'title': 'السنة', 'author': 'الإمام ابن أبي عاصم', 'category': 'الحديث', 'description': 'كتاب في السنة والاعتقاد على منهج السلف الصالح.', 'hadithCount': 1500, 'chapters': 50, 'icon': '📿'},

    // ─────────────── التفسير ───────────────
    {'title': 'تفسير ابن كثير', 'author': 'الحافظ ابن كثير', 'category': 'التفسير', 'description': 'من أفضل كتب التفسير، يعتمد على التفسير بالمأثور.', 'hadithCount': 0, 'chapters': 114, 'icon': '🔍'},
    {'title': 'تفسير الطبري', 'author': 'الإمام الطبري', 'category': 'التفسير', 'description': 'جامع البيان عن تأويل آي القرآن، من أعظم كتب التفسير.', 'hadithCount': 0, 'chapters': 114, 'icon': '🌊'},
    {'title': 'تفسير السعدي', 'author': 'الشيخ السعدي', 'category': 'التفسير', 'description': 'تيسير الكريم الرحمن، تفسير ميسر وسهل بأسلوب علمي.', 'hadithCount': 0, 'chapters': 114, 'icon': '💎'},
    {'title': 'تفسير القرطبي', 'author': 'الإمام القرطبي', 'category': 'التفسير', 'description': 'الجامع لأحكام القرآن، تفسير فقهي شامل.', 'hadithCount': 0, 'chapters': 114, 'icon': '📖'},

    // ─────────────── العقيدة ───────────────
    {'title': 'العقيدة الطحاوية', 'author': 'الإمام الطحاوي', 'category': 'العقيدة', 'description': 'بيان اعتقاد أهل السنة والجماعة بأسلوب سهل مختصر.', 'hadithCount': 0, 'chapters': 1, 'icon': '🕌'},
    {'title': 'كتاب التوحيد', 'author': 'محمد بن عبد الوهاب', 'category': 'العقيدة', 'description': 'كتاب في توحيد العبادة والتحذير من الشرك.', 'hadithCount': 500, 'chapters': 67, 'icon': '☪️'},
    {'title': 'شرح العقيدة الواسطية', 'author': 'الشيخ محمد خليل هراس', 'category': 'العقيدة', 'description': 'شرح للعقيدة الواسطية لشيخ الإسلام ابن تيمية.', 'hadithCount': 0, 'chapters': 1, 'icon': '🏛️'},
    {'title': 'الأصول الثلاثة', 'author': 'محمد بن عبد الوهاب', 'category': 'العقيدة', 'description': 'الأصول التي يجب على كل مسلم معرفتها: معرفة الرب، الدين، النبي.', 'hadithCount': 0, 'chapters': 3, 'icon': '🔑'},
    {'title': 'كشف الشبهات', 'author': 'محمد بن عبد الوهاب', 'category': 'العقيدة', 'description': 'كشف الشبهات التي يوردها المشركون على التوحيد.', 'hadithCount': 0, 'chapters': 1, 'icon': '💡'},
    {'title': 'لمعة الاعتقاد', 'author': 'الإمام ابن قدامة', 'category': 'العقيدة', 'description': 'مختصر في العقيدة على مذهب السلف الصالح.', 'hadithCount': 0, 'chapters': 1, 'icon': '💫'},

    // ─────────────── الفقه ───────────────
    {'title': 'كتاب الأم', 'author': 'الإمام الشافعي', 'category': 'الفقه', 'description': 'من أهم كتب الفقه الإسلامي، يوضح أصول مذهب الإمام الشافعي.', 'hadithCount': 0, 'chapters': 54, 'icon': '⚖️'},
    {'title': 'الرسالة', 'author': 'الإمام الشافعي', 'category': 'الفقه', 'description': 'أول كتاب يؤصل لعلم أصول الفقه في التاريخ الإسلامي.', 'hadithCount': 0, 'chapters': 37, 'icon': '📜'},
    {'title': 'رياض الصالحين', 'author': 'الإمام النووي', 'category': 'الفقه', 'description': 'كتاب يجمع أحاديث في الأخلاق والآداب الإسلامية.', 'hadithCount': 1896, 'chapters': 372, 'icon': '🌿'},
    {'title': 'الأذكار', 'author': 'الإمام النووي', 'category': 'الفقه', 'description': 'كتاب جامع للأذكار النبوية في جميع الأحوال.', 'hadithCount': 1200, 'chapters': 100, 'icon': '📿'},
    {'title': 'الفقه الإسلامي وأدلته', 'author': 'وهبة الزحيلي', 'category': 'الفقه', 'description': 'موسوعة فقهية شاملة تجمع بين المذاهب الأربعة وأدلتها.', 'hadithCount': 0, 'chapters': 100, 'icon': '📚'},
    {'title': 'الملخص الفقهي', 'author': 'الشيخ صالح الفوزان', 'category': 'الفقه', 'description': 'ملخص فقهي مبسط على منهج السلف الصالح.', 'hadithCount': 0, 'chapters': 80, 'icon': '📝'},
    {'title': 'الوجيز في فقه السنة والكتاب العزيز', 'author': 'عبد العظيم بدوي', 'category': 'الفقه', 'description': 'فقه مقارن معتمد على الأدلة من الكتاب والسنة.', 'hadithCount': 0, 'chapters': 70, 'icon': '🎯'},

    // ─────────────── السيرة ───────────────
    {'title': 'البداية والنهاية', 'author': 'الحافظ ابن كثير', 'category': 'السيرة', 'description': 'موسوعة تاريخية إسلامية تبدأ من خلق آدم إلى عصر المؤلف.', 'hadithCount': 0, 'chapters': 40, 'icon': '📜'},
    {'title': 'سير أعلام النبلاء', 'author': 'الإمام الذهبي', 'category': 'السيرة', 'description': 'موسوعة ضخمة في تراجم العلماء والصحابة والتابعين.', 'hadithCount': 0, 'chapters': 50, 'icon': '👤'},
    {'title': 'الرحيق المختوم', 'author': 'الشيخ صفي الرحمن المباركفوري', 'category': 'السيرة', 'description': 'سيرة نبوية شاملة، فازت بجائزة رابطة العالم الإسلامي.', 'hadithCount': 0, 'chapters': 30, 'icon': '🌙'},

    // ─────────────── الفتاوى ───────────────
    {'title': 'مجموع فتاوى ابن باز', 'author': 'الشيخ عبد العزيز بن باز', 'category': 'الفتاوى', 'description': 'مجموعة فتاوى الإمام ابن باز رحمه الله في مختلف الأبواب.', 'hadithCount': 0, 'chapters': 30, 'icon': '📚'},
    {'title': 'مجموع فتاوى ابن عثيمين', 'author': 'الشيخ محمد بن صالح العثيمين', 'category': 'الفتاوى', 'description': 'فتاوى الإمام ابن عثيمين في الفقه والعقيدة والمنهج.', 'hadithCount': 0, 'chapters': 30, 'icon': '📖'},
    {'title': 'فتاوى اللجنة الدائمة', 'author': 'اللجنة الدائمة للإفتاء', 'category': 'الفتاوى', 'description': 'فتاوى رسمية من كبار العلماء في المملكة العربية السعودية.', 'hadithCount': 0, 'chapters': 30, 'icon': '🏛️'},
    {'title': 'فتاوى الشيخ الفوزان', 'author': 'الشيخ صالح الفوزان', 'category': 'الفتاوى', 'description': 'فتاوى معاصرة من عضو هيئة كبار العلماء.', 'hadithCount': 0, 'chapters': 20, 'icon': '💡'},

    // ─────────────── الأخلاق والسلوك ───────────────
    {'title': 'مدارج السالكين', 'author': 'الإمام ابن القيم', 'category': 'الأخلاق', 'description': 'شرح منازل السائرين، من أعظم كتب التزكية والسلوك.', 'hadithCount': 0, 'chapters': 100, 'icon': '🌟'},
    {'title': 'الفوائد', 'author': 'الإمام ابن القيم', 'category': 'الأخلاق', 'description': 'فوائد إيمانية وتربوية مختصرة من كلام ابن القيم.', 'hadithCount': 0, 'chapters': 1, 'icon': '💎'},
    {'title': 'إغاثة اللهفان', 'author': 'الإمام ابن القيم', 'category': 'الأخلاق', 'description': 'في مكايد الشيطان وتسلطه على العبد وكيفية التخلص منها.', 'hadithCount': 0, 'chapters': 50, 'icon': '🛡️'},

    // ─────────────── الردود والمنهج ───────────────
    {'title': 'منهاج السنة النبوية', 'author': 'شيخ الإسلام ابن تيمية', 'category': 'المنهج', 'description': 'رد على الشيعة والقدرية والجهمية، وبيان منهج أهل السنة.', 'hadithCount': 0, 'chapters': 7, 'icon': '⚔️'},
    {'title': 'الاعتصام', 'author': 'الإمام الشاطبي', 'category': 'المنهج', 'description': 'كتاب في التحذير من البدع والتمسك بالسنة.', 'hadithCount': 0, 'chapters': 10, 'icon': '🔒'},
    {'title': 'اقتضاء الصراط المستقيم', 'author': 'شيخ الإسلام ابن تيمية', 'category': 'المنهج', 'description': 'في مخالفة أصحاب الجحيم والنهي عن التشبه بغير المسلمين.', 'hadithCount': 0, 'chapters': 1, 'icon': '🚫'},
  ];

  List<Map<String, dynamic>> get _filteredBooks {
    return _books.where((book) {
      final matchesQuery = _searchQuery.isEmpty ||
          book['title']!.toString().contains(_searchQuery) ||
          book['author']!.toString().contains(_searchQuery);
      final matchesCategory = _selectedCategory == 'all' || book['category'] == _selectedCategory;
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
                  prefixIcon: Icon(Icons.search, color: LuxuryPalette.goldPrimary),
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
                _buildCategoryChip('📖 الحديث', 'الحديث', _countByCategory('الحديث')),
                _buildCategoryChip('🔍 التفسير', 'التفسير', _countByCategory('التفسير')),
                _buildCategoryChip('🕌 العقيدة', 'العقيدة', _countByCategory('العقيدة')),
                _buildCategoryChip('⚖️ الفقه', 'الفقه', _countByCategory('الفقه')),
                _buildCategoryChip('🕌 السيرة', 'السيرة', _countByCategory('السيرة')),
                _buildCategoryChip('📋 الفتاوى', 'الفتاوى', _countByCategory('الفتاوى')),
                _buildCategoryChip('🌟 الأخلاق', 'الأخلاق', _countByCategory('الأخلاق')),
                _buildCategoryChip('⚔️ المنهج', 'المنهج', _countByCategory('المنهج')),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _filteredBooks.isEmpty
                ? const Center(child: Text('لا توجد كتب', style: TextStyle(color: Colors.white)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredBooks.length,
                    itemBuilder: (context, index) {
                      final book = _filteredBooks[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: LuxuryGlassCard(
                          padding: const EdgeInsets.all(12),
                          child: Material(
                            color: Colors.transparent,
                            child: ListTile(
                              tileColor: Colors.transparent,
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                width: 50, height: 60,
                                decoration: BoxDecoration(
                                  color: LuxuryPalette.goldPrimary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: LuxuryPalette.goldPrimary.withValues(alpha: 0.4)),
                                ),
                                child: Center(child: Text(book['icon']!, style: const TextStyle(fontSize: 28))),
                              ),
                              title: Text(book['title']!, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Amiri')),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text('✍️ ${book['author']}', style: const TextStyle(color: LuxuryPalette.goldPrimary, fontSize: 12)),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: LuxuryPalette.goldPrimary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                                    child: Text(book['category']!, style: const TextStyle(color: LuxuryPalette.goldPrimary, fontSize: 9, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios, color: LuxuryPalette.goldPrimary, size: 14),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => BookDetailScreen(book: BookModel.fromJson(book))),
                              ),
                            ),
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
            Text(label, style: TextStyle(color: isSelected ? LuxuryPalette.midnightTop : Colors.white, fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(color: isSelected ? Colors.black12 : LuxuryPalette.goldPrimary.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                child: Text('$count', style: TextStyle(color: isSelected ? LuxuryPalette.midnightTop : LuxuryPalette.goldPrimary, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ],
        ),
        selected: isSelected,
        selectedColor: LuxuryPalette.goldPrimary,
        backgroundColor: LuxuryPalette.midnightBottom,
        side: BorderSide(color: isSelected ? LuxuryPalette.goldPrimary : Colors.white12),
        onSelected: (selected) { if (selected) setState(() => _selectedCategory = value); },
      ),
    );
  }
}
