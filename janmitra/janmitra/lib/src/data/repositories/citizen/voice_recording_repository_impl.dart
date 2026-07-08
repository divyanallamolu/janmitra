import 'package:janmitra_ai/src/data/datasources/local/voice_recording_datasource.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/voice_recording_repository.dart';

class VoiceRecordingRepositoryImpl implements VoiceRecordingRepository {
  VoiceRecordingRepositoryImpl(this._dataSource);

  final VoiceRecordingDataSource _dataSource;

  @override
  Stream<double> amplitudeStream() => _dataSource.amplitudeStream();

  @override
  Future<void> cancelRecording() => _dataSource.cancelRecording();

  @override
  Future<void> startRecording() => _dataSource.startRecording();

  @override
  Future<String> stopRecording() => _dataSource.stopRecording();

  @override
  Future<String> transcribeAudio(String audioPath) =>
      _dataSource.transcribeAudio(audioPath);
}
