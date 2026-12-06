import 'package:flutter/material.dart';
import '../../library/models/book_model.dart';
import '../../library/models/hadith_model.dart';
import '../../library/services/library_service.dart';
import '../../../core/widgets/sacred_luxury_ui.dart';

class BookDetailScreen extends StatefulWidget {
  final BookModel book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  List<HadithModel> _items = [];
  bool _isLoading = true;
  String _errorMessage = '';
  double _progress = 0.0;
  final ScrollController _scrollController = ScrollController();

  /// ✅ الكتب التي تحتوي على id يمكن تحميل محتواها
  bool get _hasContent => widget.book.id != null;

  @override
  void initState() {
    super.initState();
    _loadBook();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadBook() async {
    // ✅ إذا لم يكن للكتاب id، لا نحاول تحميل محتوى
    if (!_hasContent) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _items = [];
          _errorMessage = '';
        });
      }
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _progress = 0.0;
    });

    try {
      final items = await LibraryService.loadFullBook(
        bookId: widget.book.id!.toString(),
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );

      if (!mounted) return;
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'فشل التحميل: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SacredBackgroundScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: LuxuryPalette.goldPrimary),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.book.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontFamily: 'Amiri',
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_hasContent && !_isLoading && _items.isNotEmpty)
              Text(
                '${_items.length} عنصر',
                style: const TextStyle(
                  color: LuxuryPalette.textMuted,
                  fontSize: 11,
                ),
              ),
          ],
        ),
      ),
      child: _isLoading
          ? _buildLoading()
          : !_hasContent
              ? _buildBookInfo()
              : _errorMessage.isNotEmpty
                  ? _buildError()
                  : _items.isEmpty
                      ? _buildEmpty()
                      : _buildBookList(),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ✅ عرض معلومات الكتاب (للكتب بدون id)
  // ═══════════════════════════════════════════════════════════
  Widget _buildBookInfo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ─── غلاف الكتاب ───
          Center(
            child: Container(
              width: 140,
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    LuxuryPalette.goldPrimary.withValues(alpha: 0.3),
                    LuxuryPalette.goldSoft.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: LuxuryPalette.goldPrimary.withValues(alpha: 0.6),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: LuxuryPalette.goldPrimary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.book.icon,
                  style: const TextStyle(fontSize: 70),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ─── العنوان ───
          Text(
            widget.book.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              fontFamily: 'Amiri',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),

          // ─── المؤلف ───
          Text(
            '✍️ ${widget.book.author}',
            style: const TextStyle(
              color: LuxuryPalette.goldPrimary,
              fontSize: 16,
              fontFamily: 'Amiri',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // ─── التصنيف ───
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: LuxuryPalette.goldPrimary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: LuxuryPalette.goldPrimary.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                widget.book.category,
                style: const TextStyle(
                  color: LuxuryPalette.goldPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ─── الوصف ───
          LuxuryGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info_outline, color: LuxuryPalette.goldPrimary, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'عن الكتاب',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.book.description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.9,
                    fontFamily: 'Amiri',
                  ),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ─── الإحصائيات ───
          if (widget.book.hadithCount > 0 || widget.book.chapters > 0)
            LuxuryGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.bar_chart, color: LuxuryPalette.goldPrimary, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'إحصائيات',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (widget.book.hadithCount > 0)
                    _buildStatRow(
                      Icons.menu_book,
                      'عدد الأحاديث/الآثار',
                      '${widget.book.hadithCount}',
                    ),
                  if (widget.book.chapters > 0)
                    _buildStatRow(
                      Icons.list,
                      'عدد الأبواب/الفصول',
                      '${widget.book.chapters}',
                    ),
                ],
              ),
            ),
          const SizedBox(height: 20),

          // ─── رسالة "قريباً" ───
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.schedule, color: Colors.orange, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '📖 محتوى هذا الكتاب الكامل قيد الإضافة. سيتم تحميله في تحديث قريب.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: LuxuryPalette.goldPrimary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: LuxuryPalette.textMuted,
                fontSize: 14,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: LuxuryPalette.goldPrimary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: const TextStyle(
                color: LuxuryPalette.goldPrimary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // بناء التحميل (للكتب التي لها id)
  // ═══════════════════════════════════════════════════════════
  Widget _buildLoading() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book, color: LuxuryPalette.goldPrimary, size: 80),
            const SizedBox(height: 24),
            Text(
              '📥 جاري تحميل ${widget.book.title}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Amiri',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              widget.book.category == 'التفسير'
                  ? 'تحميل 114 سورة (قد يستغرق دقيقة)'
                  : 'قد يستغرق 30-60 ثانية لأول مرة',
              style: const TextStyle(color: LuxuryPalette.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: 250,
              child: LinearProgressIndicator(
                value: _progress > 0 ? _progress : null,
                backgroundColor: Colors.white12,
                color: LuxuryPalette.goldPrimary,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${(_progress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                color: LuxuryPalette.goldPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookList() {
    return Scrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        // ignore: deprecated_member_use
        cacheExtent: 5000,
        itemBuilder: (context, index) {
          return _buildItemCard(_items[index], index + 1);
        },
      ),
    );
  }

  Widget _buildItemCard(HadithModel item, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LuxuryGlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: LuxuryPalette.goldPrimary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '#$index',
                    style: const TextStyle(
                      color: LuxuryPalette.goldPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (item.bookName != null && item.bookName!.isNotEmpty)
                  Flexible(
                    child: Text(
                      item.bookName!,
                      style: const TextStyle(
                        color: LuxuryPalette.textMuted,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SelectableText(
              item.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'Amiri',
                height: 1.9,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
            if (item.grade != null && item.grade!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  item.grade!,
                  style: const TextStyle(color: Colors.green, fontSize: 10),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, color: Colors.orange, size: 80),
            const SizedBox(height: 20),
            Text(
              _errorMessage,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadBook,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: LuxuryPalette.goldPrimary,
                foregroundColor: LuxuryPalette.midnightTop,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Text(
        '📭 لا توجد بيانات في هذا الكتاب',
        style: TextStyle(color: Colors.white54, fontSize: 16),
      ),
    );
  }
}
