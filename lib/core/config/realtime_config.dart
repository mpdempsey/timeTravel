import 'package:flutter_dotenv/flutter_dotenv.dart';

/// OpenAI Realtime API Configuration
/// 
/// Loads API key from environment variables for security
class RealtimeConfig {
  // Load OpenAI API key from environment variables
  static String get openAiApiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  
  // OpenAI Realtime API model
  static const String model = 'gpt-4o-realtime-preview-2024-10-01';
  
  // Audio settings
  static const int sampleRate = 24000; // OpenAI preferred sample rate
  static const int channels = 1; // Mono audio
  static const int bitRate = 128000;
  
  // Session settings
  static const String voice = 'alloy'; // Available: alloy, echo, fable, onyx, nova, shimmer
  static const double temperature = 0.8;
  static const double vadThreshold = 0.5;
  static const int prefixPaddingMs = 300;
  static const int silenceDurationMs = 200;
  
  // Default instructions for construction site transcription
  static const String defaultInstructions = '''
    You are a helpful assistant for transcribing construction site notes. 
    Please transcribe speech clearly and accurately, focusing on:
    - Work progress and completion status
    - Safety observations and incidents
    - Materials and equipment usage
    - Quality control notes
    - Any issues or concerns
    
    Ensure the transcription is professional and includes relevant construction terminology.
  ''';
  
  // Validation settings
  static const List<String> constructionKeywords = [
    'concrete', 'steel', 'foundation', 'framework', 'safety', 'helmet',
    'tools', 'equipment', 'materials', 'progress', 'inspection', 'quality',
    'rebar', 'excavation', 'scaffolding', 'crane', 'forklift', 'blueprint',
    'permit', 'supervisor', 'contractor', 'subcontractor', 'delivery',
    'schedule', 'delay', 'weather', 'site', 'building', 'construction'
  ];
  
  static const int minNoteLength = 10;
  static const int maxNoteLength = 500;
  static const int optimalNoteLength = 200;
} 