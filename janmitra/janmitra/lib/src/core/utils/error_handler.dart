class ErrorHandler {
  static String getFriendlyMessage(Object error) {
    final String errString = error.toString().toLowerCase();
    
    if (errString.contains('socket') || errString.contains('network') || errString.contains('clientexception')) {
      return 'Unable to connect to the server. Please check your internet connection.';
    }
    if (errString.contains('firebase') || errString.contains('firestore')) {
      return 'Our servers are currently busy. Please try again in a moment.';
    }
    if (errString.contains('timeout')) {
      return 'The request timed out. Please try again.';
    }
    if (errString.contains('permission')) {
      return 'Permission denied. Please check your app settings.';
    }
    if (errString.contains('format') || errString.contains('type')) {
      return 'We encountered an issue processing the data. Please ensure everything is correct.';
    }
    
    // Fallback for general errors
    return 'Something went wrong. Please try again later.';
  }
}
