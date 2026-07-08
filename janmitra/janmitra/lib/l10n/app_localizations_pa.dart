// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Panjabi Punjabi (`pa`).
class AppLocalizationsPa extends AppLocalizations {
  AppLocalizationsPa([String locale = 'pa']) : super(locale);

  @override
  String get appTitle => 'JanMitra AI';

  @override
  String get tagline =>
      'Turning Citizen Voices into Actionable Development Plans.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get chooseLanguage => 'Choose Language';

  @override
  String get authTitle => 'Authentication';

  @override
  String get citizenHomeTitle => 'Citizen Home';

  @override
  String get welcomeBannerGreeting => 'Welcome back';

  @override
  String get welcomeBannerSubtitle =>
      'Your voice helps shape impactful development priorities.';

  @override
  String get totalSubmittedComplaints => 'Total Submitted Complaints';

  @override
  String get complaintStatus => 'Complaint Status';

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get submitComplaint => 'Submit Complaint';

  @override
  String get submitComplaintSubtitle =>
      'Share issues via voice, text, or image';

  @override
  String get viewMpDashboard => 'View MP Dashboard';

  @override
  String get voiceInput => 'Voice';

  @override
  String get textInput => 'Text';

  @override
  String get imageInput => 'Image';

  @override
  String get startRecording => 'Tap to record';

  @override
  String get stopRecording => 'Tap to stop';

  @override
  String get recordingTimer => 'Recording';

  @override
  String get transcriptPreview => 'Transcript Preview';

  @override
  String get issueDescription => 'Issue Description';

  @override
  String get issueDescriptionHint =>
      'Describe the development issue in detail...';

  @override
  String characterCounter(int current, int max) {
    return '$current/$max characters';
  }

  @override
  String get pickFromGallery => 'Pick from Gallery';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get retakePhoto => 'Retake';

  @override
  String get removeImage => 'Remove';

  @override
  String get location => 'Location';

  @override
  String get fetchGps => 'Fetch GPS';

  @override
  String get address => 'Address';

  @override
  String get village => 'Village';

  @override
  String get district => 'District';

  @override
  String get state => 'State';

  @override
  String get manualCorrection => 'Manual correction';

  @override
  String get reviewComplaint => 'Review Complaint';

  @override
  String get detectedLocation => 'Detected Location';

  @override
  String get language => 'Language';

  @override
  String get submit => 'Submit';

  @override
  String get edit => 'Edit';

  @override
  String get aiProcessingTitle => 'AI Analysis';

  @override
  String get aiProcessingHeadline => 'Analyzing your submission';

  @override
  String get aiProcessingSubtitle =>
      'JanMitra AI is preparing actionable insights for your representative.';

  @override
  String get detectingLanguage => 'Detecting Language';

  @override
  String get transcribingVoice => 'Transcribing Voice';

  @override
  String get analyzingImage => 'Analyzing Image';

  @override
  String get findingDuplicates => 'Finding Duplicate Complaints';

  @override
  String get calculatingSeverity => 'Calculating Severity';

  @override
  String get preparingSummary => 'Preparing AI Summary';

  @override
  String get uploadingToFirebase => 'Uploading to Firebase';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusSubmitted => 'Submitted';

  @override
  String get statusProcessing => 'Processing';

  @override
  String get statusUnderReview => 'Under Review';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusResolved => 'Resolved';

  @override
  String get noRecentActivity =>
      'No complaints submitted yet. Share your first issue.';

  @override
  String get continueToReview => 'Continue to Review';

  @override
  String get selectSubmissionType => 'How would you like to submit?';

  @override
  String get imagePreview => 'Image Preview';

  @override
  String get stepPending => 'Waiting';

  @override
  String get stepActive => 'In progress';

  @override
  String get stepCompleted => 'Completed';

  @override
  String get stepFailed => 'Failed';

  @override
  String get noComplaintToProcess => 'No complaint available for processing.';
}
