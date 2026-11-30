import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/load_error_view.dart';
import '../providers/create_report_controller.dart';
import 'report_category_icons.dart';

class CategoryStep extends StatelessWidget {
  const CategoryStep({super.key, required this.controller});

  final CreateReportController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Apa yang rusak?',
          style: WargaTextStyles.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 4),
        Text(
          'Pilih satu kategori',
          style: WargaTextStyles.body.copyWith(
            color: WargaColors.textDark.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 20),
        if (controller.categoriesStatus == CategoriesStatus.loading)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
            ),
            itemCount: 6,
            itemBuilder: (_, _) => Container(
              decoration: BoxDecoration(
                color: WargaColors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          )
        else if (controller.categoriesStatus == CategoriesStatus.error)
          SizedBox(
            height: 300,
            child: LoadErrorView(
              message:
                  controller.categoriesError ??
                  'Gagal memuat laporan. Periksa koneksi internetmu.',
              onRetry: controller.loadCategories,
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
            ),
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              final selected = controller.selectedCategory?.id == category.id;
              return Semantics(
                button: true,
                selected: selected,
                label: category.name,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => controller.selectCategory(category),
                  child: Stack(
                    children: [
                      Container(
                        constraints: const BoxConstraints(minHeight: 100),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFEAF1FF)
                              : WargaColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? WargaColors.primary
                                : WargaColors.divider,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 64,
                              height: 64,
                              child: Builder(
                                builder: (_) {
                                  final asset = categoryAssetForCategory(
                                    category.name,
                                  );
                                  if (asset != null) {
                                    return Image.asset(
                                      asset,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => Icon(
                                        iconForCategory(category.name),
                                        size: 40,
                                        color: WargaColors.primaryDark,
                                      ),
                                    );
                                  }
                                  return Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: WargaColors.primary.withValues(
                                        alpha: 0.08,
                                      ),
                                    ),
                                    child: Icon(
                                      iconForCategory(category.name),
                                      size: 40,
                                      color: WargaColors.primaryDark,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(
                                category.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: WargaTextStyles.body.copyWith(
                                  fontSize: 14,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  color: WargaColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: WargaColors.primary,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
