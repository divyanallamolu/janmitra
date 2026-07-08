import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_location.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/submission_type.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/citizen_providers.dart';
import 'package:janmitra_ai/src/presentation/providers/locale_provider.dart';

class ComplaintSubmissionState {
  const ComplaintSubmissionState({
    this.selectedType = SubmissionType.text,
    this.description = '',
    this.transcript = '',
    this.audioPath,
    this.imagePath,
    this.location = const ComplaintLocation(),
    this.isLoadingLocation = false,
    this.locationError,
    this.hasFetchedLocation = false,
  });

  final SubmissionType selectedType;
  final String description;
  final String transcript;
  final String? audioPath;
  final String? imagePath;
  final ComplaintLocation location;
  final bool isLoadingLocation;
  final String? locationError;
  final bool hasFetchedLocation;

  String get effectiveDescription {
    if (selectedType == SubmissionType.voice && transcript.isNotEmpty) {
      return transcript;
    }
    return description;
  }

  bool get canProceedToReview {
    final bool hasContent = switch (selectedType) {
      SubmissionType.voice => transcript.isNotEmpty,
      SubmissionType.text => description.trim().isNotEmpty,
      SubmissionType.image => imagePath != null,
    };
    return hasContent && hasFetchedLocation;
  }

  ComplaintSubmissionState copyWith({
    SubmissionType? selectedType,
    String? description,
    String? transcript,
    String? audioPath,
    String? imagePath,
    ComplaintLocation? location,
    bool? isLoadingLocation,
    String? locationError,
    bool? hasFetchedLocation,
    bool clearImage = false,
    bool clearAudio = false,
  }) {
    return ComplaintSubmissionState(
      selectedType: selectedType ?? this.selectedType,
      description: description ?? this.description,
      transcript: transcript ?? this.transcript,
      audioPath: clearAudio ? null : audioPath ?? this.audioPath,
      imagePath: clearImage ? null : imagePath ?? this.imagePath,
      location: location ?? this.location,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      locationError: locationError,
      hasFetchedLocation: hasFetchedLocation ?? this.hasFetchedLocation,
    );
  }
}

class ComplaintSubmissionNotifier extends StateNotifier<ComplaintSubmissionState> {
  ComplaintSubmissionNotifier(this._ref) : super(const ComplaintSubmissionState());

  final Ref _ref;

  void selectType(SubmissionType type) {
    state = state.copyWith(selectedType: type);
  }

  void updateDescription(String value) {
    state = state.copyWith(description: value);
  }

  void updateTranscript(String value) {
    state = state.copyWith(transcript: value);
  }

  void updateAudioPath(String value) {
    state = state.copyWith(audioPath: value);
  }

  void updateLocationField({
    String? address,
    String? village,
    String? district,
    String? stateName,
  }) {
    state = state.copyWith(
      location: state.location.copyWith(
        address: address,
        village: village,
        district: district,
        state: stateName,
      ),
    );
  }

  Future<void> fetchLocation() async {
    state = state.copyWith(isLoadingLocation: true, locationError: null);
    try {
      final ComplaintLocation location =
          await _ref.read(getCurrentLocationProvider).call();
      state = state.copyWith(
        location: location,
        isLoadingLocation: false,
        hasFetchedLocation: true,
      );
    } catch (error) {
      final msg = error.toString().replaceAll('Exception: ', '');
      state = state.copyWith(
        isLoadingLocation: false,
        locationError: msg,
      );
    }
  }

  Future<void> pickFromGallery() async {
    final String? path =
        await _ref.read(mediaRepositoryProvider).pickImageFromGallery();
    if (path != null) {
      state = state.copyWith(imagePath: path);
    }
  }

  Future<void> captureFromCamera() async {
    final String? path =
        await _ref.read(mediaRepositoryProvider).captureImageFromCamera();
    if (path != null) {
      state = state.copyWith(imagePath: path);
    }
  }

  void removeImage() {
    state = state.copyWith(clearImage: true);
  }

  void reset() {
    state = const ComplaintSubmissionState();
  }

  String currentLanguageCode() => _ref.read(localeProvider).languageCode;
}

final StateNotifierProvider<ComplaintSubmissionNotifier, ComplaintSubmissionState>
    complaintSubmissionProvider =
    StateNotifierProvider<ComplaintSubmissionNotifier, ComplaintSubmissionState>(
  (Ref ref) {
    return ComplaintSubmissionNotifier(ref);
  },
);
