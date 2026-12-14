
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../data/sample_data.dart';
import '../../models/service_model.dart';
import '../../models/joki_model.dart';
import '../../widgets/service/service_card.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isGridView = false;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  // Filter jasa berdasarkan kategori dan pencarian.
  List<Service> get _filteredServices {
    return SampleData.services.where((service) {
      // Mencari kategori berdasarkan categoryId.
      final category = SampleData.categories.where(
        (item) => item.categoryId == service.categoryId,
      );

      // Mengambil nama kategori jika ditemukan.
      final categoryName = category.isNotEmpty
          ? category.first.name
          : 'Lainnya';

      // Memeriksa kategori yang dipilih.
      final matchesCategory = _selectedCategory == 'Semua' ||
          categoryName == _selectedCategory;

      // Memeriksa kata kunci pencarian.
      final matchesSearch = service.title
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      // Menampilkan jasa yang sesuai.
      return matchesCategory &&
          matchesSearch &&
          service.isActive;
    }).toList();
  }

  // Mengambil daftar kategori aktif.
  List<String> get _categories {
    return [
      'Semua',
      ...SampleData.categories
          .where((category) => category.isActive)
          .map((category) => category.name),
    ];
  }

  // Mengambil informasi penjoki berdasarkan ID.
  Joki _getJoki(String jokiId) {
    return SampleData.jokis.firstWhere(
      (joki) => joki.jokiId == jokiId,
      orElse: () => const Joki(
        jokiId: '',
        fullName: 'Penjoki',
        username: '',
        bio: '',
        photoUrl: '',
        specializationIds: [],
        ratingAverage: 0,
        ratingCount: 0,
        completedOrders: 0,
        isActive: false,
        joinedAt: '',
      ),
    );
  }

  // Mengambil nama kategori berdasarkan ID.
  String _getCategoryName(String categoryId) {
    for (final category in SampleData.categories) {
      if (category.categoryId == categoryId) {
        return category.name;
      }
    }

    return 'Lainnya';
  }

  // Membuka halaman detail jasa.
  void _openDetail(Service service) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPage(
          title: service.title,
          category: _getCategoryName(service.categoryId),
          price: 'Mulai Rp${service.price}',
          rating: service.ratingAverage.toStringAsFixed(1),
        ),
      ),
    );
  }

  // Widget pencarian jasa.
  Widget _buildSearchField() {
    return TextField(
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Cari jasa yang kamu butuhkan...',
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
    );
  }

  // Widget daftar kategori.
  Widget _buildCategories() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, index) =>
            const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final selected = _selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            onSelected: (_) {
              setState(() {
                _selectedCategory = category;
              });
            },
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            labelStyle: TextStyle(
              color: selected
                  ? Colors.white
                  : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
    );
  }

  // Header katalog dan pengaturan tampilan.
  Widget _buildCatalogHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Rekomendasi Jasa',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Tampilan List',
          onPressed: () {
            setState(() => _isGridView = false);
          },
          icon: Icon(
            Icons.view_list_rounded,
            color: !_isGridView
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
        ),
        IconButton(
          tooltip: 'Tampilan Grid',
          onPressed: () {
            setState(() => _isGridView = true);
          },
          icon: Icon(
            Icons.grid_view_rounded,
            color: _isGridView
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // Membuat kartu jasa.
  Widget _buildServiceCard(Service service) {
    final joki = _getJoki(service.jokiId);

    return ServiceCard(
      service: service,
      categoryName: _getCategoryName(service.categoryId),
      seller: joki.fullName,
      isGrid: _isGridView,
      onTap: () => _openDetail(service),
    );
  }

  // Menampilkan katalog jasa.
  Widget _buildCatalog() {
    final services = _filteredServices;

    // Tampilan jika jasa tidak ditemukan.
    if (services.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 12),
            Text('Jasa tidak ditemukan'),
            SizedBox(height: 4),
            Text(
              'Coba kata kunci atau kategori lain.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    // Tampilan GridView.
    if (_isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: services.length,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 280,
        ),
        itemBuilder: (context, index) {
          return _buildServiceCard(services[index]);
        },
      );
    }

    // Tampilan ListView.
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: services.length,
      separatorBuilder: (_, index) =>
          const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _buildServiceCard(services[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tugasin',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Dashboard Penjoki',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.jokiDashboard,
              );
            },
            icon: const Icon(Icons.dashboard_outlined),
          ),
          IconButton(
            tooltip: 'Profil',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.profile,
              );
            },
            icon: const Icon(Icons.person_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchField(),
              const SizedBox(height: 16),
              _buildCategories(),
              const SizedBox(height: 16),
              _buildCatalogHeader(),
              const SizedBox(height: 8),
              Expanded(
                child: _buildCatalog(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
