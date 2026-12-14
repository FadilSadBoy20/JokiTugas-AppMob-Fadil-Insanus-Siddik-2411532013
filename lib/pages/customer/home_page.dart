
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../widgets/service/service_card.dart';
import '../customer/detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isGridView = false;

  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  final List<String> _categories = [
    'Semua',
    'Pemrograman',
    'Desain',
    'Penulisan',
    'Presentasi',
  ];

  final List<Map<String, Object>> _services = [
    {
      'title': 'Jasa Pembuatan Aplikasi Mobile',
      'category': 'Pemrograman',
      'price': 'Mulai Rp50.000',
      'rating': 4.9,
      'seller': 'Andi Developer',
      'imageUrl':
          'https://images.unsplash.com/photo-1519389950473-47ba0277781c?w=800',
    },
    {
      'title': 'Jasa Desain Presentasi PowerPoint',
      'category': 'Presentasi',
      'price': 'Mulai Rp25.000',
      'rating': 4.8,
      'seller': 'Siti Creative',
      'imageUrl':
          'https://images.unsplash.com/photo-1552664730-d307ca884978?w=800',
    },
    {
      'title': 'Jasa Desain UI/UX Aplikasi',
      'category': 'Desain',
      'price': 'Mulai Rp40.000',
      'rating': 4.9,
      'seller': 'Rizky Design',
      'imageUrl':
          'https://images.unsplash.com/photo-1559028006-448665bd7c7f?w=800',
    },
    {
      'title': 'Jasa Pembuatan Artikel Ilmiah',
      'category': 'Penulisan',
      'price': 'Mulai Rp30.000',
      'rating': 4.7,
      'seller': 'Dina Writer',
      'imageUrl':
          'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=800',
    },
  ];

  List<Map<String, Object>> get _filteredServices {
    return _services.where((service) {
      final title = service['title'] as String;
      final category = service['category'] as String;

      final matchesCategory = _selectedCategory == 'Semua' ||
          category == _selectedCategory;

      final matchesSearch =
          title.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _openDetail(Map<String, Object> service) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPage(
          title: service['title'] as String,
          category: service['category'] as String,
          price: service['price'] as String,
          rating: (service['rating'] as double).toString(),
        ),
      ),
    );
  }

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
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
        ),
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
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 8);
        },
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                _selectedCategory = category;
              });
            },
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            labelStyle: TextStyle(
              color: isSelected
                  ? Colors.white
                  : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }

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
            setState(() {
              _isGridView = false;
            });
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
            setState(() {
              _isGridView = true;
            });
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

  Widget _buildCatalog() {
    final services = _filteredServices;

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
            Text(
              'Jasa tidak ditemukan',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Coba gunakan kata kunci atau kategori lain.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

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
          final service = services[index];

          return ServiceCard(
            title: service['title'] as String,
            category: service['category'] as String,
            price: service['price'] as String,
            rating: service['rating'] as double,
            seller: service['seller'] as String,
            imageUrl: service['imageUrl'] as String,
            isGrid: true,
            onTap: () => _openDetail(service),
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: services.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 12);
      },
      itemBuilder: (context, index) {
        final service = services[index];

        return ServiceCard(
          title: service['title'] as String,
          category: service['category'] as String,
          price: service['price'] as String,
          rating: service['rating'] as double,
          seller: service['seller'] as String,
          imageUrl: service['imageUrl'] as String,
          isGrid: false,
          onTap: () => _openDetail(service),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tugasin',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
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
