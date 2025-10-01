import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/widgets/responsive_wrapper.dart';
import '../../../../core/widgets/web_safe_image.dart';
import '../../domain/entities/application_entities.dart';

class ApplicationDetailsPage extends StatelessWidget {
  final Application application;

  const ApplicationDetailsPage({super.key, required this.application});

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrapper(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Center(child: _buildDetailsSection(context)),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          const SizedBox(height: 26),
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 30,
                  height: 31,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.arrow_back_ios,
                    color: Color(0xFF353F49),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Заявка № ${_formatApplicationId(application.id)}',
                  style: const TextStyle(
                    fontFamily: 'Mabry Pro',
                    fontWeight: FontWeight.w700,
                    fontSize: 26,
                    height: 1.149,
                    color: Color(0xFF353F49),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context) {
    return SizedBox(
      width: 354,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(
            'Статус:',
            null,
            statusWidget: _buildStatusChip(application.status),
          ),
          const SizedBox(height: 24),
          _buildDetailRow('Дата:', _formatDate(application.createdAt)),
          const SizedBox(height: 24),
          _buildDetailRow(
            'Адрес:',
            application.addressDisplay.isNotEmpty
                ? application.addressDisplay
                : '${application.address.city}, ${application.address.road}',
          ),
          const SizedBox(height: 24),
          _buildDetailRow('Комментарий:', application.description),
          if (application.imageUrls.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildPhotosSection(context),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String? value, {Widget? statusWidget}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Mabry Pro',
            fontWeight: FontWeight.w400,
            fontSize: 16,
            height: 1.3,
            color: Color(0x52000000), // rgba(0, 0, 0, 0.32)
          ),
        ),
        if (statusWidget != null) ...[
          const SizedBox(height: 8),
          statusWidget,
        ] else if (value != null) ...[
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Mabry Pro',
              fontWeight: FontWeight.w400,
              fontSize: 17,
              height: 1.3,
              color: Color(0xDE000000), // rgba(0, 0, 0, 0.87)
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    String displayText;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = const Color(0xFFD1ECF1);
        textColor = const Color(0xFF0C5460);
        displayText = 'В работе';
        break;
      case 'approved':
        backgroundColor = const Color(0xFFD4EDDA);
        textColor = const Color(0xFF155724);
        displayText = 'Готово';
        break;
      case 'rejected':
        backgroundColor = const Color(0xFFF8D7DA);
        textColor = const Color(0xFF721C24);
        displayText = 'Отклонена';
        break;
      case 'in_progress':
        backgroundColor = const Color(0xFFD1ECF1);
        textColor = const Color(0xFF0C5460);
        displayText = 'В работе';
        break;
      default:
        backgroundColor = const Color(0xFFE2E3F1);
        textColor = const Color(0xFF383D3B);
        displayText = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          fontFamily: 'Mabry Pro',
          fontWeight: FontWeight.w400,
          fontSize: 15,
          height: 1.3,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildPhotosSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Загруженные фотографии:',
          style: TextStyle(
            fontFamily: 'Mabry Pro',
            fontWeight: FontWeight.w400,
            fontSize: 16,
            height: 1.3,
            color: Color(0x52000000), // rgba(0, 0, 0, 0.32)
          ),
        ),
        const SizedBox(height: 8),
        _buildPhotoGrid(context),
      ],
    );
  }

  Widget _buildPhotoGrid(BuildContext context) {
    // Use WebSafeImage for web to avoid CORS issues with canvas rendering
    return Wrap(
      spacing: 12,
      children: application.imageUrls.take(2).map((imageUrl) {
        return _buildPhotoContainer(
          context,
          child: WebSafeImage(
            imageUrl: imageUrl,
            width: 90,
            height: 85,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(8),
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 90,
                height: 85,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.broken_image,
                  color: Colors.grey,
                  size: 40,
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: 90,
                height: 85,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
          ),
          imageUrl: imageUrl,
        );
      }).toList(),
    );
  }

  Widget _buildPhotoContainer(
    BuildContext context, {
    required Widget child,
    String? imageUrl,
    String? assetPath,
  }) {
    return GestureDetector(
      onTap: () => _showFullscreenImage(context, child, imageUrl, assetPath),
      child: Container(
        width: 90,
        height: 85,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xFFF5F5F5),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }

  String _formatApplicationId(String id) {
    // Try to parse the ID as a number and format it, otherwise use the ID as is
    try {
      int numId = int.parse(id);
      return numId.toString().padLeft(7, '0');
    } catch (e) {
      // If parsing fails, try to extract numbers from the ID
      final numericPart = RegExp(r'\d+').firstMatch(id)?.group(0);
      if (numericPart != null) {
        return numericPart.padLeft(7, '0');
      }
      return id; // fallback to original ID
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd.MM.yyyy, HH:mm').format(date);
  }

  void _showFullscreenImage(
    BuildContext context,
    Widget child,
    String? imageUrl,
    String? assetPath,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Center(
                child: imageUrl != null
                    ? _buildFullscreenWebImage(imageUrl)
                    : assetPath != null
                    ? InteractiveViewer(
                        child: Image.asset(
                          assetPath,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Text(
                                'Failed to load image',
                                style: TextStyle(color: Colors.white),
                              ),
                            );
                          },
                        ),
                      )
                    : const Center(
                        child: Text(
                          'No image available',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
              ),
              Positioned(
                top: 40,
                right: 20,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFullscreenWebImage(String imageUrl) {
    return InteractiveViewer(
      panEnabled: true,
      scaleEnabled: true,
      minScale: 0.5,
      maxScale: 4.0,
      child: WebSafeImage(
        imageUrl: imageUrl,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image, color: Colors.white, size: 64),
                SizedBox(height: 16),
                Text(
                  'Failed to load image',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        },
      ),
    );
  }
}
