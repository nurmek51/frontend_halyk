import 'dart:io' show File;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/widgets/responsive_wrapper.dart';
import '../../../../core/widgets/web_safe_image.dart';
import '../bloc/application_bloc.dart';
import '../bloc/application_event.dart';
import '../bloc/application_state.dart';
import '../widgets/geocode_suggestions_widget.dart';
import 'application_confirm_page.dart';

class CreateApplicationPage extends StatefulWidget {
  final String? initialCity;

  const CreateApplicationPage({super.key, this.initialCity});

  @override
  State<CreateApplicationPage> createState() => _CreateApplicationPageState();
}

class _CreateApplicationPageState extends State<CreateApplicationPage> {
  final _commentController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _commentFocusNode = FocusNode();
  final _addressFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    // Initialize the form via ApplicationBloc. No profile-based city logic here.
    context.read<ApplicationBloc>().add(InitializeFormEvent());
  }

  @override
  void dispose() {
    _commentController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _commentFocusNode.dispose();
    _addressFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Update controllers from ApplicationBloc state, fallback to widget.initialCity if needed
    final applicationState = context.watch<ApplicationBloc>().state;

    if (applicationState is ApplicationFormState) {
      if (applicationState.addressQuery != _addressController.text) {
        _addressController.text = applicationState.addressQuery;
      }

      if ((applicationState.selectedCity ?? '').isNotEmpty &&
          applicationState.selectedCity != _cityController.text) {
        _cityController.text = applicationState.selectedCity!;
      } else if ((applicationState.selectedCity ?? '').isEmpty &&
          (widget.initialCity ?? '').isNotEmpty &&
          widget.initialCity != _cityController.text) {
        // Use passed initialCity as a one-time fallback when ApplicationBloc has no city
        _cityController.text = widget.initialCity!;
      }

      if (applicationState.description != _commentController.text) {
        _commentController.text = applicationState.description;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrapper(
      backgroundColor: const Color(0xFFF1F2F1),
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: BlocListener<ApplicationBloc, ApplicationState>(
                  listener: (context, state) {
                    debugPrint(
                      '🎯 ApplicationBloc state changed: ${state.runtimeType}',
                    );
                    if (state is ApplicationFormState) {
                      debugPrint('📋 ApplicationFormState details:');
                      debugPrint(
                        '   - imageUrls: ${state.imageUrls.length} items',
                      );
                      debugPrint(
                        '   - uploading: ${state.uploadingImages.length} items',
                      );
                      debugPrint('   - isLoading: ${state.isLoading}');
                      debugPrint('   - error: ${state.error ?? 'none'}');
                    }

                    if (state is ApplicationCreated) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const ApplicationConfirmPage(),
                        ),
                      );
                    } else if (state is GeolocationSuccess) {
                      _addressController.text = state.result.displayName;
                    } else if (state is ApplicationFormState &&
                        state.error != null) {
                      debugPrint(
                        '❌ ApplicationFormState error: ${state.error}',
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.error!),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 6),
                          _buildGeneralInfoSection(),
                          const SizedBox(height: 40),
                          _buildPhotosSection(),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 30,
              height: 31,
              alignment: Alignment.center,
              child: SvgPicture.asset(
                'assets/icons/back_arrow.svg',
                width: 24,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF353F49),
                  BlendMode.srcIn,
                ),
                semanticsLabel: 'back',
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Создать заявку',
            style: TextStyle(
              fontFamily: 'Mabry Pro',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Color(0xFF353F49),
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        const Text(
          'Общие сведения',
          style: TextStyle(
            fontFamily: 'Mabry Pro',
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: Color(0xDE000000),
            height: 1.10,
          ),
        ),
        const SizedBox(height: 12),
        _buildCityField(),
        const SizedBox(height: 14),
        _buildAddressField(),
        const SizedBox(height: 6),
        _buildUseLocationButton(),
        const SizedBox(height: 24),
        _buildCommentField(),
      ],
    );
  }

  Widget _buildCityField() {
    return BlocBuilder<ApplicationBloc, ApplicationState>(
      builder: (context, state) {
        // city is controlled by _cityController and updated from ApplicationBloc state

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF1F2F1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: TextField(
              controller: _cityController,
              readOnly:
                  true, // City is populated automatically by ApplicationBloc
              decoration: const InputDecoration(
                hintText: 'Город',
                hintStyle: TextStyle(
                  fontFamily: 'Mabry Pro',
                  fontSize: 17,
                  fontWeight: FontWeight.w400,
                  color: Color(0x52000000),
                  height: 1.30,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 9),
              ),
              style: const TextStyle(
                fontFamily: 'Mabry Pro',
                fontSize: 17,
                fontWeight: FontWeight.w400,
                color: Color(0xDE000000),
                height: 1.30,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddressField() {
    return BlocBuilder<ApplicationBloc, ApplicationState>(
      builder: (context, state) {
        final formState = state is ApplicationFormState
            ? state
            : const ApplicationFormState();

        return Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F2F1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                child: TextField(
                  controller: _addressController,
                  focusNode: _addressFocusNode,
                  onChanged: (value) {
                    context.read<ApplicationBloc>().add(
                      UpdateAddressQueryEvent(addressQuery: value),
                    );

                    if (value.trim().isNotEmpty) {
                      Future.delayed(const Duration(milliseconds: 1500), () {
                        if (_addressController.text == value &&
                            value.trim().isNotEmpty) {
                          final city = _cityController.text.trim();
                          final query = city.isNotEmpty
                              ? '$city, $value'
                              : value;
                          context.read<ApplicationBloc>().add(
                            GeocodeAddressEvent(query: query),
                          );
                        }
                      });
                    }
                  },
                  decoration: const InputDecoration(
                    hintText: 'Город, улица, здание',
                    hintStyle: TextStyle(
                      fontFamily: 'Mabry Pro',
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                      color: Color(0x52000000),
                      height: 1.30,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 9),
                  ),
                  style: const TextStyle(
                    fontFamily: 'Mabry Pro',
                    fontSize: 17,
                    fontWeight: FontWeight.w400,
                    color: Color(0xDE000000),
                    height: 1.30,
                  ),
                ),
              ),
            ),
            if (formState.geocodeResults.isNotEmpty)
              GecodeSuggestionsWidget(
                suggestions: formState.geocodeResults,
                onSuggestionSelected: (address) {
                  _addressController.text = address.displayName;
                  context.read<ApplicationBloc>().add(
                    SelectGeocodeResultEvent(address: address),
                  );
                  _addressFocusNode.unfocus();
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildUseLocationButton() {
    return GestureDetector(
      onTap: _requestLocationPermissionAndGetLocation,
      child: const Text(
        'Использовать текущую геолокацию',
        style: TextStyle(
          fontFamily: 'SF Compact',
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: Color(0xFF2782E3),
          height: 1.30,
        ),
      ),
    );
  }

  Widget _buildCommentField() {
    return Container(
      width: double.infinity,
      height: 90,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F2F1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: _commentController,
          focusNode: _commentFocusNode,
          maxLines: null,
          expands: true,
          onChanged: (value) {
            context.read<ApplicationBloc>().add(
              UpdateDescriptionEvent(description: value),
            );
          },
          decoration: const InputDecoration(
            hintText: 'Комментарий',
            hintStyle: TextStyle(
              fontFamily: 'Mabry Pro',
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: Color(0x52000000),
              height: 1.30,
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          style: const TextStyle(
            fontFamily: 'Mabry Pro',
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: Color(0xDE000000),
            height: 1.30,
          ),
          textAlignVertical: TextAlignVertical.top,
        ),
      ),
    );
  }

  Widget _buildPhotosSection() {
    return BlocBuilder<ApplicationBloc, ApplicationState>(
      builder: (context, state) {
        final formState = state is ApplicationFormState
            ? state
            : const ApplicationFormState();

        debugPrint(
          '📸 PhotosSection - imageUrls: ${formState.imageUrls.length}, uploading: ${formState.uploadingImages.length}',
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Фотографии',
              style: TextStyle(
                fontFamily: 'Mabry Pro',
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: Color(0xDE000000),
                height: 1.10,
              ),
            ),
            const SizedBox(height: 11),
            const Text(
              'Добавьте одну или несколько фотографий, описывающих проблему или другие особенности',
              style: TextStyle(
                fontFamily: 'Mabry Pro',
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Color(0x8A000000),
                height: 1.20,
              ),
            ),
            const SizedBox(height: 14),
            _buildPhotoSelector(),
            if (formState.imageUrls.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildImageGrid(formState.imageUrls),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPhotoSelector() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          debugPrint('📷 Photo selector tapped');
          _showImageSourceDialog();
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 90,
          height: 85,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFDFDFDF), width: 1),
          ),
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/camera.svg',
              width: 30,
              height: 23,
              colorFilter: const ColorFilter.mode(
                Color(0x8A000000),
                BlendMode.srcIn,
              ),
              semanticsLabel: 'camera',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageGrid(List<String> imageUrls) {
    debugPrint(
      '🖼️ Building image grid with ${imageUrls.length} images: $imageUrls',
    );
    return BlocBuilder<ApplicationBloc, ApplicationState>(
      builder: (context, state) {
        final formState = state is ApplicationFormState
            ? state
            : const ApplicationFormState();

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // Show uploaded images
            ...imageUrls.asMap().entries.map((entry) {
              final index = entry.key;
              final imageUrl = entry.value;
              debugPrint('📸 Rendering uploaded image $index: $imageUrl');

              return Stack(
                children: [
                  Container(
                    width: 90,
                    height: 85,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFDFDFDF),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _buildImageWidget(imageUrl),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () {
                        context.read<ApplicationBloc>().add(
                          RemoveImageEvent(index: index),
                        );
                      },
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
            // Show uploading images with progress indicator
            ...formState.uploadingImages.map((imageId) {
              debugPrint('⏳ Rendering uploading image with ID: $imageId');
              return Container(
                width: 90,
                height: 85,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFDFDFDF), width: 1),
                  color: Colors.grey[200],
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  bool _isValidUrl(String urlString) {
    try {
      final uri = Uri.parse(urlString);
      return uri.hasAbsolutePath &&
          (uri.isScheme('http') || uri.isScheme('https'));
    } catch (e) {
      return false;
    }
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<ApplicationBloc, ApplicationState>(
      builder: (context, state) {
        final formState = state is ApplicationFormState
            ? state
            : const ApplicationFormState();
        final isLoading = formState.isLoading;
        final isValid = formState.isValid;

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 35),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: (isValid && !isLoading) ? _submitApplication : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Отправить',
                      style: TextStyle(
                        fontFamily: 'Mabry Pro',
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  void _showImageSourceDialog() {
    debugPrint('📋 Showing image source selection dialog...');
    if (!kIsWeb) {
      // Use enhanced UI for mobile platforms
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext context) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.photo_camera, size: 28),
                    title: const Text(
                      'Камера',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      debugPrint('📷 User selected camera option');
                      Navigator.pop(context);
                      _pickImageFromCameraFallback();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library, size: 28),
                    title: const Text(
                      'Галерея',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      debugPrint('🖼️ User selected gallery option');
                      Navigator.pop(context);
                      _pickImageFromGalleryFallback();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.attach_file, size: 28),
                    title: const Text(
                      'Файлы',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      debugPrint('📎 User selected file option');
                      Navigator.pop(context);
                      _pickFile();
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      );
    } else {
      // Web implementation - only show file picker (camera/gallery not supported on web)
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext context) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.attach_file, size: 28),
                    title: const Text(
                      'Выбрать файл',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      debugPrint('📎 User selected file option');
                      Navigator.pop(context);
                      _pickFile();
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      );
    }
  }

  Future<void> _pickFile() async {
    debugPrint('📎 Starting file picker...');
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true, // Ensure bytes are loaded
      );

      if (result != null && result.files.single.bytes != null) {
        final fileBytes = result.files.single.bytes!;
        debugPrint('📁 File picked successfully: ${result.files.single.name}');
        debugPrint('💾 File bytes: ${fileBytes.length} bytes');

        context.read<ApplicationBloc>().add(
          AddImageEvent(imageBytes: fileBytes),
        );
        debugPrint('✅ AddImageEvent dispatched to ApplicationBloc');
      } else {
        debugPrint('❌ No file was picked or file has no bytes');
      }
    } catch (e, stackTrace) {
      debugPrint('💥 Error in _pickFile: $e');
      debugPrint('Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _requestLocationPermissionAndGetLocation() async {
    try {
      // Check and request permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      // Get current position with timeout
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      context.read<ApplicationBloc>().add(
        GetGeolocationEvent(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } catch (e) {
      // Do nothing
    }
  }

  void _submitApplication() {
    final state = context.read<ApplicationBloc>().state;
    if (state is ApplicationFormState && state.isValid) {
      debugPrint('Submitting application with imageUrls: ${state.imageUrls}');
      context.read<ApplicationBloc>().add(
        CreateApplicationEvent(
          description: state.description,
          imageUrls: state.imageUrls,
          addressQuery: state.addressQuery,
          latitude: state.latitude!,
          longitude: state.longitude!,
        ),
      );
    }
  }

  Widget _buildImageWidget(String imageUrl) {
    debugPrint(
      '🖼️ Building image widget for URL: $imageUrl, isValidUrl: ${_isValidUrl(imageUrl)}',
    );

    if (_isValidUrl(imageUrl)) {
      return WebSafeImage(
        imageUrl: imageUrl,
        width: 90,
        height: 85,
        fit: BoxFit.cover,
        borderRadius: BorderRadius.circular(8),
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
        errorBuilder: (context, error, stackTrace) {
          debugPrint('❌ Image load error for $imageUrl: $error');
          return Container(
            width: 90,
            height: 85,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.image, color: Colors.grey, size: 30),
                SizedBox(height: 4),
                Text(
                  'Image uploaded',
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    } else {
      // Local file path - only for mobile
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(imageUrl),
          width: 90,
          height: 85,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('❌ Local file error for $imageUrl: $error');
            return Container(
              width: 90,
              height: 85,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.error, color: Colors.red, size: 30),
            );
          },
        ),
      );
    }
  }

  Future<void> _pickImageFromGalleryFallback() async {
    debugPrint('🔄 Trying gallery picker without explicit permissions...');
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        debugPrint('📁 Fallback gallery image picked: ${pickedFile.path}');
        final imageBytes = await pickedFile.readAsBytes();
        debugPrint('💾 Fallback gallery bytes: ${imageBytes.length}');

        context.read<ApplicationBloc>().add(
          AddImageEvent(imageBytes: imageBytes),
        );
        debugPrint('✅ Fallback gallery AddImageEvent dispatched');
      } else {
        debugPrint('❌ No image selected in fallback method');
      }
    } catch (e) {
      debugPrint('❌ Fallback gallery error: $e');
    }
  }

  Future<void> _pickImageFromCameraFallback() async {
    debugPrint('🔄 Trying camera picker without explicit permissions...');
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        debugPrint('📁 Fallback camera image picked: ${pickedFile.path}');
        final imageBytes = await pickedFile.readAsBytes();
        debugPrint('💾 Fallback camera bytes: ${imageBytes.length}');

        context.read<ApplicationBloc>().add(
          AddImageEvent(imageBytes: imageBytes),
        );
        debugPrint('✅ Fallback camera AddImageEvent dispatched');
      } else {
        debugPrint('❌ No image captured in fallback method');
      }
    } catch (e) {
      debugPrint('❌ Fallback camera error: $e');
    }
  }
}
