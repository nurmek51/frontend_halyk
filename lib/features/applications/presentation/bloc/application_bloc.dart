import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/image_upload_service.dart';
import '../../domain/entities/application_entities.dart';
import '../../domain/usecases/create_application.dart';
import '../../domain/usecases/get_user_applications.dart';
import '../../domain/usecases/geocode_address.dart' as geocode_usecase;
import '../../domain/usecases/get_geolocation_address.dart';
import 'application_event.dart';
import 'application_state.dart';

class ApplicationBloc extends Bloc<ApplicationEvent, ApplicationState> {
  final CreateApplication createApplication;
  final GetUserApplications getUserApplications;
  final geocode_usecase.GeocodeAddress geocodeAddress;
  final GetGeolocationAddress getGeolocationAddress;
  final ImageUploadService imageUploadService;

  ApplicationBloc({
    required this.createApplication,
    required this.getUserApplications,
    required this.geocodeAddress,
    required this.getGeolocationAddress,
    required this.imageUploadService,
  }) : super(const ApplicationFormState()) {
    on<CreateApplicationEvent>(_onCreateApplication);
    on<GetUserApplicationsEvent>(_onGetUserApplications);
    on<RefreshApplicationsEvent>(_onRefreshApplications);
    on<GeocodeAddressEvent>(_onGeocodeAddress);
    on<GetGeolocationEvent>(_onGetGeolocation);
    on<InitializeFormEvent>(_onInitializeForm);
    on<ClearGeocodeResultsEvent>(_onClearGeocodeResults);
    on<AddImageEvent>(_onAddImage);
    on<UploadImageEvent>(_onUploadImage);
    on<RemoveImageEvent>(_onRemoveImage);
    on<UpdateDescriptionEvent>(_onUpdateDescription);
    on<UpdateAddressQueryEvent>(_onUpdateAddressQuery);
    on<SelectGeocodeResultEvent>(_onSelectGeocodeResult);

    // Initialize form via event only.
    add(InitializeFormEvent());
  }

  Future<void> _onCreateApplication(
    CreateApplicationEvent event,
    Emitter<ApplicationState> emit,
  ) async {
    emit(
      (state as ApplicationFormState).copyWith(
        isLoading: true,
        clearError: true,
      ),
    );

    try {
      final request = CreateApplicationRequest(
        description: event.description,
        imageUrls: event.imageUrls,
        addressQuery: event.addressQuery,
        latitude: event.latitude,
        longitude: event.longitude,
      );

      final application = await createApplication(request);

      emit(ApplicationCreated(application: application));
    } catch (e) {
      emit(
        (state as ApplicationFormState).copyWith(
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  Future<void> _onGetUserApplications(
    GetUserApplicationsEvent event,
    Emitter<ApplicationState> emit,
  ) async {
    emit(ApplicationsHistoryLoading());

    try {
      final applications = await getUserApplications();
      emit(ApplicationsHistoryLoaded(applications: applications));
    } catch (e) {
      emit(ApplicationsHistoryError(message: e.toString()));
    }
  }

  Future<void> _onRefreshApplications(
    RefreshApplicationsEvent event,
    Emitter<ApplicationState> emit,
  ) async {
    try {
      final applications = await getUserApplications();
      emit(ApplicationsHistoryLoaded(applications: applications));
    } catch (e) {
      emit(ApplicationsHistoryError(message: e.toString()));
    }
  }

  Future<void> _onGeocodeAddress(
    GeocodeAddressEvent event,
    Emitter<ApplicationState> emit,
  ) async {
    final currentState = state as ApplicationFormState;
    emit(currentState.copyWith(isLoading: true, clearError: true));

    try {
      final result = await geocodeAddress(event.query, event.limit);

      emit(
        currentState.copyWith(isLoading: false, geocodeResults: result.results),
      );
    } catch (e) {
      emit(currentState.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onGetGeolocation(
    GetGeolocationEvent event,
    Emitter<ApplicationState> emit,
  ) async {
    final currentState = state as ApplicationFormState;
    emit(currentState.copyWith(isLoading: true, clearError: true));

    try {
      final request = GeolocationRequest(
        latitude: event.latitude,
        longitude: event.longitude,
      );

      final result = await getGeolocationAddress(request);

      // Emit the geolocation result and update the form state
      emit(GeolocationSuccess(result: result));
      emit(
        currentState.copyWith(
          isLoading: false,
          addressQuery: result.displayName,
          latitude: double.parse(result.lat),
          longitude: double.parse(result.lon),
          selectedCity: result.address.city,
          clearGeocodeResults: true,
        ),
      );
    } catch (e) {
      emit(GeolocationError(message: e.toString()));
      emit(currentState.copyWith(isLoading: false, error: e.toString()));
    }
  }

  void _onClearGeocodeResults(
    ClearGeocodeResultsEvent event,
    Emitter<ApplicationState> emit,
  ) {
    final currentState = state as ApplicationFormState;
    emit(currentState.copyWith(clearGeocodeResults: true));
  }

  void _onAddImage(AddImageEvent event, Emitter<ApplicationState> emit) {
    debugPrint(
      '🖼️ AddImageEvent received: bytes length = ${event.imageBytes.length}, name = ${event.name}',
    );
    final currentState = state as ApplicationFormState;
    debugPrint(
      '📊 Current state: imageUrls=${currentState.imageUrls.length}, uploading=${currentState.uploadingImages.length}',
    );

    // Instead of directly adding the local image path, trigger an upload
    debugPrint('🔄 Triggering UploadImageEvent...');
    add(UploadImageEvent(imageBytes: event.imageBytes, name: event.name));
  }

  Future<void> _onUploadImage(
    UploadImageEvent event,
    Emitter<ApplicationState> emit,
  ) async {
    debugPrint(
      '⬆️ Starting image upload: bytes length = ${event.imageBytes.length}',
    );
    final currentState = state as ApplicationFormState;

    // Add the image bytes to uploading set (use a unique identifier)
    final imageId = '${event.name}_${DateTime.now().millisecondsSinceEpoch}';
    debugPrint('🆔 Generated image ID: $imageId');

    final updatedUploadingImages = Set<String>.from(
      currentState.uploadingImages,
    )..add(imageId);

    debugPrint(
      '📤 Added to uploading queue. Total uploading: ${updatedUploadingImages.length}',
    );
    emit(
      currentState.copyWith(
        isUploadingImage: true,
        uploadingImages: updatedUploadingImages,
      ),
    );

    try {
      debugPrint('🔄 Calling imageUploadService.uploadImageFromBytes...');
      final imageUrl = await imageUploadService.uploadImageFromBytes(
        event.imageBytes,
        name: event.name,
      );
      debugPrint('✅ Image upload successful: $imageUrl');

      // Remove from uploading set
      final finalUploadingImages = Set<String>.from(updatedUploadingImages)
        ..remove(imageId);

      // Add the uploaded URL to imageUrls
      final updatedImageUrls = List<String>.from(currentState.imageUrls)
        ..add(imageUrl);

      debugPrint('📝 Updated imageUrls list: $updatedImageUrls');
      emit(
        currentState.copyWith(
          imageUrls: updatedImageUrls,
          isUploadingImage: finalUploadingImages.isNotEmpty,
          uploadingImages: finalUploadingImages,
        ),
      );
    } catch (e) {
      debugPrint('❌ Image upload failed: $e');
      // Remove from uploading set on error
      final finalUploadingImages = Set<String>.from(updatedUploadingImages)
        ..remove(imageId);

      emit(
        currentState.copyWith(
          isUploadingImage: finalUploadingImages.isNotEmpty,
          uploadingImages: finalUploadingImages,
          error: 'Failed to upload image: ${e.toString()}',
        ),
      );
    }
  }

  void _onRemoveImage(RemoveImageEvent event, Emitter<ApplicationState> emit) {
    final currentState = state as ApplicationFormState;
    final updatedImages = List<String>.from(currentState.imageUrls)
      ..removeAt(event.index);

    emit(currentState.copyWith(imageUrls: updatedImages));
  }

  void _onUpdateDescription(
    UpdateDescriptionEvent event,
    Emitter<ApplicationState> emit,
  ) {
    final currentState = state as ApplicationFormState;
    emit(currentState.copyWith(description: event.description));
  }

  void _onUpdateAddressQuery(
    UpdateAddressQueryEvent event,
    Emitter<ApplicationState> emit,
  ) {
    final currentState = state as ApplicationFormState;
    emit(
      currentState.copyWith(
        addressQuery: event.addressQuery,
        clearLatLng: true,
        clearGeocodeResults: true,
      ),
    );
  }

  void _onSelectGeocodeResult(
    SelectGeocodeResultEvent event,
    Emitter<ApplicationState> emit,
  ) async {
    final currentState = state as ApplicationFormState;

    // Update the form with the selected geocode result
    emit(
      currentState.copyWith(
        addressQuery: event.address.displayName,
        latitude: double.parse(event.address.lat),
        longitude: double.parse(event.address.lon),
        selectedCity: event.address.address.city,
        selectedGeocodeResult: event.address,
        clearGeocodeResults: true,
      ),
    );
  }

  void _onInitializeForm(
    InitializeFormEvent event,
    Emitter<ApplicationState> emit,
  ) {
    // Initialize form — no profile-based changes here. The form state is left as default.
  }
}
