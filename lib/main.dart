import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MiniKitapKatalogu());
}

const Color terracotta = Color(0xFFC98270);
const Color cream = Color(0xFFFFFAF3);
const Color ink = Color(0xFF453B37);

class MiniKitapKatalogu extends StatelessWidget {
  const MiniKitapKatalogu({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Kitap Kataloğu',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: terracotta,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: terracotta,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const BookHomePage(),
    );
  }
}

// KİTAP MODELİ

class Book {
  final int id;
  final String title;
  final String author;
  final String category;
  final String description;
  final String imageAsset;
  final double price;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.imageAsset,
    required this.price,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageAsset: json['imageAsset']?.toString() ?? '',
      price: double.tryParse(
            json['price']?.toString() ?? '',
          ) ??
          0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'imageAsset': imageAsset,
      'price': price,
    };
  }
}

// ANA SAYFA

class BookHomePage extends StatefulWidget {
  const BookHomePage({super.key});

  @override
  State<BookHomePage> createState() => _BookHomePageState();
}

class _BookHomePageState extends State<BookHomePage> {
  final TextEditingController searchController =
      TextEditingController();

  List<Book> books = [];

  Map<int, int> cart = {};

  Set<int> favorites = {};

  String selectedCategory = 'Tümü';

  int nextId = 1;

  bool isLoading = true;

  String? loadingError;

  @override
  void initState() {
    super.initState();
    loadBooks();
  }

  // JSON DOSYASINDAN KİTAPLARI OKU

  Future<void> loadBooks() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/data/book.json',
      );

      final decoded = jsonDecode(jsonString) as List<dynamic>;

      final loadedBooks = decoded
          .map(
            (item) => Book.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        books = loadedBooks;

        nextId = books.isEmpty
            ? 1
            : books
                    .map((book) => book.id)
                    .reduce((a, b) => a > b ? a : b) +
                1;

        isLoading = false;
        loadingError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadingError = 'Kitaplar yüklenemedi: $error';
      });
    }
  }

  // KATEGORİLER

  List<String> get categories {
    final values = books
        .map((book) => book.category)
        .where((category) => category != 'Tümü')
        .toSet()
        .toList()
      ..sort();

    return ['Tümü', ...values];
  }

  // ARAMA VE FİLTRELEME

  List<Book> get filteredBooks {
    final query = searchController.text.trim().toLowerCase();

    return books.where((book) {
      final matchesQuery =
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);

      final matchesCategory =
          selectedCategory == 'Tümü' ||
          book.category == selectedCategory;

      return matchesQuery && matchesCategory;
    }).toList();
  }

  // SEPETTEKİ TOPLAM KİTAP SAYISI

  int get cartCount {
    return cart.values.fold(
      0,
      (sum, count) => sum + count,
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // SEPETE EKLE

  void addToCart(Book book) {
    setState(() {
      cart.update(
        book.id,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${book.title}" sepete eklendi.',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // SEPET ADEDİNİ DEĞİŞTİR

  void changeCartQuantity(int bookId, int change) {
    setState(() {
      final newCount = (cart[bookId] ?? 0) + change;

      if (newCount <= 0) {
        cart.remove(bookId);
      } else {
        cart[bookId] = newCount;
      }
    });
  }

  // SEPETTEN ÇIKAR

  void removeFromCart(int bookId) {
    setState(() {
      cart.remove(bookId);
    });
  }

  // FAVORİ EKLE / ÇIKAR

  void toggleFavorite(Book book) {
    setState(() {
      if (favorites.contains(book.id)) {
        favorites.remove(book.id);
      } else {
        favorites.add(book.id);
      }
    });
  }

  // KİTAP EKLEME VE DÜZENLEME

  Future<void> openBookForm({Book? book}) async {
    final result = await showDialog<Book>(
      context: context,
      builder: (_) => BookFormDialog(
        book: book,
        newId: nextId,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (book == null) {
        books.add(result);
        nextId++;
      } else {
        final index = books.indexWhere(
          (item) => item.id == book.id,
        );

        if (index != -1) {
          books[index] = result;
        }
      }

      if (!categories.contains(selectedCategory)) {
        selectedCategory = 'Tümü';
      }
    });
  }

  // KİTAP SİLME

  Future<void> deleteBook(Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kitabı sil'),
        content: Text(
          '"${book.title}" katalogdan kaldırılsın mı?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        books.removeWhere(
          (item) => item.id == book.id,
        );

        cart.remove(book.id);
        favorites.remove(book.id);

        if (!categories.contains(selectedCategory)) {
          selectedCategory = 'Tümü';
        }
      });
    }
  }

  // KİTAP DETAY SAYFASI

  Future<void> openDetails(Book book) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailPage(
          book: book,
          isFavorite: favorites.contains(book.id),
          onFavorite: () => toggleFavorite(book),
          onAddToCart: () => addToCart(book),
        ),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  // SEPET SAYFASI

  Future<void> openCart() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => CartPage(
          books: books,
          cart: cart,
          onQuantityChanged: changeCartQuantity,
          onRemove: removeFromCart,
        ),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  // FAVORİLER SAYFASI

  Future<void> openFavorites() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => FavoritesPage(
          books: books,
          favorites: favorites,
          onFavorite: toggleFavorite,
          onAddToCart: addToCart,
          onDetails: openDetails,
        ),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  // KİTAP KARTI

  Widget buildBookCard(Book book) {
    final isFavorite = favorites.contains(book.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: () => openDetails(book),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    book.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return const ColoredBox(
                        color: Color(0xFFF1E4DA),
                        child: Icon(
                          Icons.menu_book,
                          size: 60,
                          color: terracotta,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 5,
                    right: 5,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          toggleFavorite(book);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                10, 9, 10, 2,
              ),
              child: Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
              ),
              child: Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                10, 5, 8, 8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${book.price.toStringAsFixed(2)} ₺',
                      style: const TextStyle(
                        color: terracotta,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sepete ekle',
                    onPressed: () => addToCart(book),
                    icon: const Icon(
                      Icons.add_shopping_cart,
                      color: terracotta,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        openBookForm(book: book);
                      }

                      if (value == 'delete') {
                        deleteBook(book);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Düzenle'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Sil'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (loadingError != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mini Kitap Kataloğu'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              loadingError!,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final shown = filteredBooks;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mini Kitap Kataloğu',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Favorilerim',
            onPressed: openFavorites,
            icon: const Icon(
              Icons.favorite_border,
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Sepetim',
                onPressed: openCart,
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                ),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(
                        color: terracotta,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(
              16, 16, 16, 10,
            ),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E4DA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kitap dünyana hoş geldin!',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Yeni hikâyeler keşfet, favorilerini sepetine ekle.',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: TextField(
              controller: searchController,
              onChanged: (_) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Kitap veya yazar ara...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16, 10, 16, 4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Kitaplar (${shown.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                ),
                DropdownButton<String>(
                  value: selectedCategory,
                  underline: const SizedBox.shrink(),
                  items: categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedCategory = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(
                    child: Text(
                      'Aradığın kitap bulunamadı.',
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      14, 4, 14, 90,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: shown.length,
                    itemBuilder: (_, index) {
                      return buildBookCard(shown[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openBookForm(),
        backgroundColor: terracotta,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Kitap ekle'),
      ),
    );
  }
}

// KİTAP EKLEME VE DÜZENLEME FORMU

class BookFormDialog extends StatefulWidget {
  final Book? book;
  final int newId;

  const BookFormDialog({
    super.key,
    this.book,
    required this.newId,
  });

  @override
  State<BookFormDialog> createState() =>
      _BookFormDialogState();
}

class _BookFormDialogState extends State<BookFormDialog> {
  late final TextEditingController titleController;
  late final TextEditingController authorController;
  late final TextEditingController categoryController;
  late final TextEditingController descriptionController;
  late final TextEditingController priceController;

  String selectedImage = 'assets/images/book1.png';

  String? errorMessage;

  @override
  void initState() {
    super.initState();

    final book = widget.book;

    titleController = TextEditingController(
      text: book?.title ?? '',
    );

    authorController = TextEditingController(
      text: book?.author ?? '',
    );

    categoryController = TextEditingController(
      text: book?.category ?? 'Roman',
    );

    descriptionController = TextEditingController(
      text: book?.description ?? '',
    );

    priceController = TextEditingController(
      text: book?.price.toStringAsFixed(2) ?? '100',
    );

    final savedImage = book?.imageAsset;

    const images = [
      'assets/images/book1.png',
      'assets/images/book2.png',
      'assets/images/book3.png',
      'assets/images/book4.png',
    ];

    selectedImage = images.contains(savedImage)
        ? savedImage!
        : images.first;
  }

  @override
  void dispose() {
    titleController.dispose();
    authorController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    priceController.dispose();

    super.dispose();
  }

  Widget input(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.book == null
            ? 'Yeni kitap ekle'
            : 'Kitabı düzenle',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            input(titleController, 'Kitap adı'),
            const SizedBox(height: 10),
            input(authorController, 'Yazar'),
            const SizedBox(height: 10),
            input(categoryController, 'Kategori'),
            const SizedBox(height: 10),
            input(
              descriptionController,
              'Açıklama',
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            input(
              priceController,
              'Fiyat (₺)',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedImage,
              decoration: const InputDecoration(
                labelText: 'Kapak görseli',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'assets/images/book1.png',
                  child: Text('Kapak 1'),
                ),
                DropdownMenuItem(
                  value: 'assets/images/book2.png',
                  child: Text('Kapak 2'),
                ),
                DropdownMenuItem(
                  value: 'assets/images/book3.png',
                  child: Text('Kapak 3'),
                ),
                DropdownMenuItem(
                  value: 'assets/images/book4.png',
                  child: Text('Kapak 4'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedImage = value;
                  });
                }
              },
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: terracotta,
          ),
          onPressed: () {
            final price = double.tryParse(
              priceController.text.replaceAll(',', '.'),
            );

            if (titleController.text.trim().isEmpty ||
                authorController.text.trim().isEmpty ||
                price == null ||
                !price.isFinite ||
                price < 0) {
              setState(() {
                errorMessage =
                    'Kitap adı, yazar ve geçerli bir fiyat gir.';
              });

              return;
            }

            final old = widget.book;

            Navigator.pop(
              context,
              Book(
                id: old?.id ?? widget.newId,
                title: titleController.text.trim(),
                author: authorController.text.trim(),
                category:
                    categoryController.text.trim().isEmpty
                        ? 'Diğer'
                        : categoryController.text.trim(),
                description:
                    descriptionController.text.trim(),
                imageAsset: selectedImage,
                price: price,
              ),
            );
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}

// KİTAP DETAY SAYFASI

class BookDetailPage extends StatefulWidget {
  final Book book;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAddToCart;

  const BookDetailPage({
    super.key,
    required this.book,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAddToCart,
  });

  @override
  State<BookDetailPage> createState() =>
      _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  late bool isFavorite;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.isFavorite;
  }

  void toggleFavorite() {
    widget.onFavorite();

    setState(() {
      isFavorite = !isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitap detayı'),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(
              isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                book.imageAsset,
                height: 300,
                width: 220,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return const SizedBox(
                    height: 300,
                    child: Icon(
                      Icons.menu_book,
                      size: 100,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            book.title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            book.author,
            style: TextStyle(
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 14),
          Chip(
            label: Text(book.category),
            backgroundColor: const Color(0xFFF3E4DA),
          ),
          const SizedBox(height: 12),
          Text(
            book.description,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${book.price.toStringAsFixed(2)} ₺',
            style: const TextStyle(
              fontSize: 22,
              color: terracotta,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: terracotta,
              padding: const EdgeInsets.all(15),
            ),
            onPressed: widget.onAddToCart,
            icon: const Icon(
              Icons.add_shopping_cart,
            ),
            label: const Text('Sepete ekle'),
          ),
        ],
      ),
    );
  }
}

// FAVORİLER SAYFASI

class FavoritesPage extends StatefulWidget {
  final List<Book> books;
  final Set<int> favorites;
  final void Function(Book) onFavorite;
  final void Function(Book) onAddToCart;
  final Future<void> Function(Book) onDetails;

  const FavoritesPage({
    super.key,
    required this.books,
    required this.favorites,
    required this.onFavorite,
    required this.onAddToCart,
    required this.onDetails,
  });

  @override
  State<FavoritesPage> createState() =>
      _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  Widget build(BuildContext context) {
    final favoriteBooks = widget.books
        .where(
          (book) => widget.favorites.contains(book.id),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorilerim'),
      ),
      body: favoriteBooks.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 65,
                    color: terracotta,
                  ),
                  SizedBox(height: 12),
                  Text('Henüz favori kitabın yok.'),
                ],
              ),
            )
          : ListView.builder(
              itemCount: favoriteBooks.length,
              itemBuilder: (_, index) {
                final book = favoriteBooks[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    onTap: () async {
                      await widget.onDetails(book);
                      if (mounted) setState(() {});
                    },
                    leading: Image.asset(
                      book.imageAsset,
                      width: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const Icon(
                          Icons.menu_book,
                        );
                      },
                    ),
                    title: Text(book.title),
                    subtitle: Text(book.author),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () {
                            widget.onAddToCart(book);
                          },
                          icon: const Icon(
                            Icons.add_shopping_cart,
                            color: terracotta,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            widget.onFavorite(book);
                            setState(() {});
                          },
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// SEPET SAYFASI

class CartPage extends StatefulWidget {
  final List<Book> books;
  final Map<int, int> cart;
  final void Function(int, int) onQuantityChanged;
  final void Function(int) onRemove;

  const CartPage({
    super.key,
    required this.books,
    required this.cart,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  double get total {
    double result = 0;

    for (final entry in widget.cart.entries) {
      final matching = widget.books.where(
        (book) => book.id == entry.key,
      );

      if (matching.isNotEmpty) {
        result += matching.first.price * entry.value;
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.cart.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sepetim'),
      ),
      body: entries.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 70,
                    color: terracotta,
                  ),
                  SizedBox(height: 12),
                  Text('Sepetin şu an boş.'),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (_, index) {
                      final entry = entries[index];

                      final matching = widget.books.where(
                        (book) => book.id == entry.key,
                      );

                      if (matching.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      final book = matching.first;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: Image.asset(
                            book.imageAsset,
                            width: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return const Icon(
                                Icons.menu_book,
                              );
                            },
                          ),
                          title: Text(book.title),
                          subtitle: Text(
                            '${book.price.toStringAsFixed(2)} ₺'
                            '  •  Adet: ${entry.value}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Azalt',
                                onPressed: () {
                                  widget.onQuantityChanged(
                                    book.id,
                                    -1,
                                  );

                                  setState(() {});
                                },
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Artır',
                                onPressed: () {
                                  widget.onQuantityChanged(
                                    book.id,
                                    1,
                                  );

                                  setState(() {});
                                },
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Sepetten çıkar',
                                onPressed: () {
                                  widget.onRemove(book.id);
                                  setState(() {});
                                },
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    color: const Color(0xFFF3E4DA),
                    child: Column(
                      children: [
                        Text(
                          'Toplam: ${total.toStringAsFixed(2)} ₺',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: terracotta,
                            minimumSize: const Size(
                              double.infinity,
                              48,
                            ),
                          ),
                          onPressed: () {
                            showDialog<void>(
                              context: context,
                              builder: (dialogContext) =>
                                  AlertDialog(
                                title: const Text(
                                  'Demo tamamlandı',
                                ),
                                content: const Text(
                                  'Bu eğitim projesinde gerçek ödeme yapılmaz. '
                                  'Sepet işlemi başarıyla simüle edildi.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(
                                        dialogContext,
                                      );
                                    },
                                    child: const Text('Tamam'),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: const Text(
                            'Alışverişi tamamla (simülasyon)',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}