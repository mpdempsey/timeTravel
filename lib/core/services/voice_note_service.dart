import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import 'package:record/record.dart';
import '../models/api_response.dart';
import '../config/realtime_config.dart';

/// OpenAI Realtime API Voice Service
/// Handles real-time audio streaming and transcription using WebSocket
class VoiceNoteService {
  // OpenAI Realtime API WebSocket endpoint
  static const String _realtimeApiUrl = 'wss://api.openai.com/v1/realtime';
  
  // Audio recorder for real-time streaming
  static final AudioRecorder _recorder = AudioRecorder();
  
  // WebSocket connection for real-time communication
  static WebSocketChannel? _webSocketChannel;
  
  // Stream controllers for real-time updates
  static final StreamController<String> _transcriptionController = StreamController<String>.broadcast();
  static final StreamController<bool> _isRecordingController = StreamController<bool>.broadcast();
  static final StreamController<String> _validationController = StreamController<String>.broadcast();
  
  // Current session state
  static bool _isRecording = false;
  static bool _isConnected = false;
  static String _currentTranscription = '';
  static String _sessionId = '';
  
  // Configuration
  static const int _sampleRate = 24000; // OpenAI Realtime API preferred sample rate
  static const int _channels = 1; // Mono audio
  
  /// Stream for real-time transcription updates
  static Stream<String> get transcriptionStream => _transcriptionController.stream;
  
  /// Stream for recording state updates
  static Stream<bool> get isRecordingStream => _isRecordingController.stream;
  
  /// Stream for validation feedback
  static Stream<String> get validationStream => _validationController.stream;
  
  /// Current transcription text
  static String get currentTranscription => _currentTranscription;
  
  /// Check if currently recording
  static bool get isRecording => _isRecording;
  
  /// Check if WebSocket is connected
  static bool get isConnected => _isConnected;

  /// Initialize the OpenAI Realtime API connection
  static Future<ApiResponse<bool>> initializeRealtimeAPI({
    String model = 'gpt-4o-realtime-preview-2024-10-01',
    Map<String, dynamic>? instructions,
  }) async {
    try {
      // Get API key from environment
      final apiKey = RealtimeConfig.openAiApiKey;
      if (apiKey.isEmpty) {
        return ApiResponse.error('OpenAI API key not found. Please check your .env file.');
      }

      // Check microphone permission
      if (!await requestMicrophonePermission()) {
        return ApiResponse.error('Microphone permission denied');
      }

      // Close existing connection if any
      await _closeConnection();

      // Create WebSocket connection with authentication
      final uri = Uri.parse('$_realtimeApiUrl?model=$model');
      _webSocketChannel = IOWebSocketChannel.connect(
        uri,
        headers: {
          'Authorization': 'Bearer $apiKey',
          'OpenAI-Beta': 'realtime=v1',
        },
      );

      // Listen for WebSocket messages
      _webSocketChannel!.stream.listen(
        _handleWebSocketMessage,
        onError: (error) {
          print('WebSocket error: $error');
          _isConnected = false;
        },
        onDone: () {
          print('WebSocket connection closed');
          _isConnected = false;
        },
      );

      // Send session configuration
      await _sendSessionConfig(instructions ?? {});
      
      _isConnected = true;
      return ApiResponse.success(true);
    } catch (e) {
      print('Failed to initialize Realtime API: $e');
      return ApiResponse.error('Failed to connect to OpenAI Realtime API: $e');
    }
  }

  /// Start real-time recording and transcription
  static Future<ApiResponse<bool>> startRealtimeRecording({
    String? jobId,
    String? noteType,
    String? prompt,
  }) async {
    try {
      if (!_isConnected) {
        return ApiResponse.error('Not connected to OpenAI Realtime API');
      }

      if (_isRecording) {
        return ApiResponse.error('Already recording');
      }

      // Start audio recording
      if (await _recorder.hasPermission()) {
        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.wav,
            sampleRate: _sampleRate,
            numChannels: _channels,
            bitRate: 128000,
          ),
          path: await _getTempFilePath(), // Temporary file for recording
        );

        // Start streaming audio data
        _startAudioStreaming();
        
        // Send conversation item if prompt provided
        if (prompt != null) {
          await _sendConversationItem(prompt);
        }

        _isRecording = true;
        _isRecordingController.add(true);
        
        return ApiResponse.success(true);
      } else {
        return ApiResponse.error('Microphone permission not granted');
      }
    } catch (e) {
      print('Failed to start recording: $e');
      return ApiResponse.error('Failed to start recording: $e');
    }
  }

  /// Stop real-time recording
  static Future<ApiResponse<String>> stopRealtimeRecording() async {
    try {
      if (!_isRecording) {
        return ApiResponse.error('Not currently recording');
      }

      // Stop audio recording
      await _recorder.stop();
      
      // Send input audio buffer commit
      await _sendInputAudioBufferCommit();
      
      _isRecording = false;
      _isRecordingController.add(false);
      
      return ApiResponse.success(_currentTranscription);
    } catch (e) {
      print('Failed to stop recording: $e');
      return ApiResponse.error('Failed to stop recording: $e');
    }
  }

  /// Send session configuration
  static Future<void> _sendSessionConfig(Map<String, dynamic> instructions) async {
    final config = {
      'type': 'session.update',
      'session': {
        'modalities': ['text', 'audio'],
        'instructions': instructions['prompt'] ?? 'You are a helpful assistant for transcribing construction site notes.',
        'voice': 'alloy',
        'input_audio_format': 'pcm16',
        'output_audio_format': 'pcm16',
        'input_audio_transcription': {
          'model': 'whisper-1'
        },
        'turn_detection': {
          'type': 'server_vad',
          'threshold': 0.5,
          'prefix_padding_ms': 300,
          'silence_duration_ms': 200,
        },
        'tools': [],
        'tool_choice': 'auto',
        'temperature': 0.8,
      }
    };

    _webSocketChannel?.sink.add(jsonEncode(config));
  }

  /// Send conversation item (prompt/context)
  static Future<void> _sendConversationItem(String prompt) async {
    final item = {
      'type': 'conversation.item.create',
      'item': {
        'type': 'message',
        'role': 'user',
        'content': [
          {
            'type': 'input_text',
            'text': prompt,
          }
        ]
      }
    };

    _webSocketChannel?.sink.add(jsonEncode(item));
  }

  /// Start streaming audio data to OpenAI
  static void _startAudioStreaming() {
    // This would typically involve getting audio stream from recorder
    // and converting to base64 for WebSocket transmission
    Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      if (!_isRecording) {
        timer.cancel();
        return;
      }

      // Get audio chunk from recorder (this is conceptual - actual implementation depends on recorder capabilities)
      // For now, we'll rely on the input_audio_transcription feature
    });
  }

  /// Send input audio buffer commit
  static Future<void> _sendInputAudioBufferCommit() async {
    final commit = {
      'type': 'input_audio_buffer.commit'
    };

    _webSocketChannel?.sink.add(jsonEncode(commit));
  }

  /// Handle WebSocket messages from OpenAI
  static void _handleWebSocketMessage(dynamic message) {
    try {
      final data = jsonDecode(message);
      final type = data['type'] as String?;

      switch (type) {
        case 'session.created':
          _sessionId = data['session']['id'] ?? '';
          print('Session created: $_sessionId');
          break;
          
        case 'input_audio_buffer.speech_started':
          print('Speech detected');
          break;
          
        case 'input_audio_buffer.speech_stopped':
          print('Speech ended');
          break;
          
        case 'conversation.item.input_audio_transcription.completed':
          final transcript = data['transcript'] as String? ?? '';
          _currentTranscription = transcript;
          _transcriptionController.add(transcript);
          print('Transcription: $transcript');
          break;
          
        case 'conversation.item.input_audio_transcription.failed':
          final error = data['error'] as Map<String, dynamic>? ?? {};
          print('Transcription failed: ${error['message'] ?? 'Unknown error'}');
          break;
          
        case 'response.audio_transcript.delta':
          final delta = data['delta'] as String? ?? '';
          _currentTranscription += delta;
          _transcriptionController.add(_currentTranscription);
          break;
          
        case 'response.done':
          print('Response completed');
          break;
          
        case 'error':
          final error = data['error'] as Map<String, dynamic>? ?? {};
          print('API Error: ${error['message'] ?? 'Unknown error'}');
          break;
          
        default:
          print('Unhandled message type: $type');
      }
    } catch (e) {
      print('Error handling WebSocket message: $e');
    }
  }

  /// Validate transcription in real-time
  static void validateTranscription(String text) {
    // Real-time validation logic
    final words = text.split(' ');
    final validationFeedback = <String>[];

    // Check for construction-related keywords
    const constructionKeywords = [
      'concrete', 'steel', 'foundation', 'framework', 'safety', 'helmet',
      'tools', 'equipment', 'materials', 'progress', 'inspection', 'quality'
    ];

    var keywordCount = 0;
    for (final word in words) {
      if (constructionKeywords.contains(word.toLowerCase())) {
        keywordCount++;
      }
    }

    if (keywordCount > 0) {
      validationFeedback.add('✓ Construction context detected');
    }

    // Check for completeness
    if (text.length < 10) {
      validationFeedback.add('⚠ Note seems short');
    } else if (text.length > 500) {
      validationFeedback.add('⚠ Note is getting long');
    } else {
      validationFeedback.add('✓ Good length');
    }

    // Check for clear speech patterns
    if (text.contains('um') || text.contains('uh') || text.contains('...')) {
      validationFeedback.add('⚠ Consider speaking more clearly');
    }

    _validationController.add(validationFeedback.join(', '));
  }

  /// Request microphone permission
  static Future<bool> requestMicrophonePermission() async {
    var status = await Permission.microphone.status;
    if (status.isDenied) {
      status = await Permission.microphone.request();
    }
    return status.isGranted;
  }

  /// Close WebSocket connection and cleanup
  static Future<void> _closeConnection() async {
    _isConnected = false;
    _isRecording = false;
    _currentTranscription = '';
    
    await _webSocketChannel?.sink.close();
    _webSocketChannel = null;
    
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
  }

  /// Get temporary file path for recording
  static Future<String> _getTempFilePath() async {
    final directory = await getTemporaryDirectory();
    return '${directory.path}/temp_recording_${DateTime.now().millisecondsSinceEpoch}.wav';
  }

  /// Dispose of all resources
  static Future<void> dispose() async {
    await _closeConnection();
    await _transcriptionController.close();
    await _isRecordingController.close();
    await _validationController.close();
    await _recorder.dispose();
  }
} 