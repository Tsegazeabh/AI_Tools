import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/category_model.dart';

class CategoryCard extends StatelessWidget {
  final CategoryModel category;

  const CategoryCard({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          GoRouter.of(context).push('/tools?categoryId=${category.id}');
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getIcon(category.iconName),
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (category.description != null) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  category.description!,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getIcon(String? iconName) {
    if (iconName == null) return Icons.category;
    
    switch (iconName.toLowerCase()) {
      case 'text':
      case 'text_generation':
        return Icons.text_fields;
      case 'image':
      case 'image_generation':
        return Icons.image;
      case 'code':
      case 'code_assistance':
        return Icons.code;
      case 'video':
      case 'video_generation':
        return Icons.video_library;
      case 'audio':
      case 'speech':
        return Icons.audiotrack;
      case 'research':
      case 'analysis':
        return Icons.analytics;
      case 'productivity':
        return Icons.work;
      case 'design':
        return Icons.design_services;
      default:
        return Icons.category;
    }
  }
}

