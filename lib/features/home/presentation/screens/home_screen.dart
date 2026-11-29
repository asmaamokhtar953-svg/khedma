import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/theme/app_colors.dart';
import 'package:khedma/features/home/presentation/cubit/home_cubit.dart';
import 'package:khedma/features/home/presentation/cubit/home_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildServicesSection(),
                    const SizedBox(height: 24),
                    _buildWorkersSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // ================= HEADER =================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hi, Haneen 👋',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Find the best professionals for you',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 18),

          // Search Bar
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'What does your home need?',
                hintStyle: const TextStyle(
                  color: AppColors.hintText,
                  fontSize: 12,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.primaryColor,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= SERVICES =================

  Widget _buildServicesSection() {
    final services = [
      ('Plumber', Icons.plumbing),
      ('Electrician', Icons.electrical_services),
      ('Carpenter', Icons.handyman),
      ('Painter', Icons.format_paint),
      ('Maintenance', Icons.settings),
    ];

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Our services',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: services.map((service) {
                  final title = service.$1;
                  final icon = service.$2;

                  return _ServiceItem(
                    title: title,
                    icon: icon,
                    isSelected: cubit.selectedCategory == title,
                    onTap: () {
                      cubit.filterByCategory(title);
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  // ================= WORKERS =================

  Widget _buildWorkersSection() {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top-rated professionals',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            if (state is HomeLoading)
              const Center(
                child: CircularProgressIndicator(),
              )

            else if (state is HomeError)
              Center(
                child: Text(state.message),
              )

            else if (state is HomeLoaded)
              if (state.workers.isEmpty)
                const Center(
                  child: Text('No workers available'),
                )
              else
                ...state.workers.map(
                  (worker) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _WorkerCard(
                      name: worker.name,
                      profession: worker.profession,
                      area: worker.area,
                      rating: worker.rating.toString(),
                      price: worker.price.toString(),
                      icon: _getWorkerIcon(worker.profession),
                      avatar: worker.avatar,
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }

  // ================= WORKER ICON =================

  IconData _getWorkerIcon(String profession) {
    switch (profession.toLowerCase()) {
      case 'plumber':
      case 'plumb':
        return Icons.plumbing;

      case 'electrician':
        return Icons.electrical_services;

      case 'carpenter':
        return Icons.handyman;

      case 'painter':
        return Icons.format_paint;

      case 'maintenance':
        return Icons.settings;

      default:
        return Icons.person;
    }
  }

  // ================= BOTTOM NAVIGATION =================

  Widget _buildBottomNavigation() {
    final items = [
      (Icons.home_outlined, 'Home'),
      (Icons.search, 'Search'),
      (Icons.favorite_border, 'Favorites'),
      (Icons.person_outline, 'Profile'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.border,
            width: 0.8,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 4,
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final isSelected = selectedIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[index].$1,
                          color: isSelected
                              ? AppColors.primaryColor
                              : AppColors.textSecondary,
                          size: 24,
                        ),

                        const SizedBox(height: 5),

                        Text(
                          items[index].$2,
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected
                                ? AppColors.primaryColor
                                : AppColors.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ================= SERVICE ITEM =================

class _ServiceItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isSelected;

  const _ServiceItem({
    required this.title,
    required this.icon,
    required this.onTap,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 75,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryColor
                    : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : AppColors.primaryColor,
                size: 22,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: isSelected
                    ? AppColors.primaryColor
                    : AppColors.textPrimary,
                fontWeight: isSelected
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= WORKER CARD =================

class _WorkerCard extends StatelessWidget {
  final String name;
  final String profession;
  final String area;
  final String rating;
  final String price;
  final IconData icon;
  final String avatar;

  const _WorkerCard({
    required this.name,
    required this.profession,
    required this.area,
    required this.rating,
    required this.price,
    required this.icon,
    required this.avatar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
          width: 0.7,
        ),
      ),
      child: Row(
        children: [
          // Worker Image
          ClipOval(
            child: Container(
              width: 54,
              height: 54,
              color: AppColors.primaryLight,
              child: avatar.trim().isEmpty
                  ? Icon(
                      icon,
                      color: AppColors.primaryColor,
                      size: 26,
                    )
                  : Image.network(
                      avatar,
                      width: 54,
                      height: 54,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          icon,
                          color: AppColors.primaryColor,
                          size: 26,
                        );
                      },
                    ),
            ),
          ),

          const SizedBox(width: 12),

          // Worker Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  profession,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: AppColors.textSecondary,
                    ),

                    const SizedBox(width: 3),

                    Expanded(
                      child: Text(
                        area,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 14,
                    ),

                    const SizedBox(width: 3),

                    Text(
                      rating,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Text(
                      'From $price EGP',
                      style: const TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Favorite Icon
          const Icon(
            Icons.favorite_border,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ],
      ),
    );
  }
}