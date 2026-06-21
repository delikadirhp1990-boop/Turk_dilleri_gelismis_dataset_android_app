class Content {
  String definition;
  List<String> examples;
  String etymology;
  String phonetics;
  String morphology;
  String syntax;
  String notes;
  List<String> sources;

  Content({
    this.definition = '',
    this.examples = const [],
    this.etymology = '',
    this.phonetics = '',
    this.morphology = '',
    this.syntax = '',
    this.notes = '',
    this.sources = const [],
  });

  factory Content.fromJson(Map<String, dynamic> json) => Content(
    definition: json['definition'] ?? '',
    examples: List<String>.from(json['examples'] ?? []),
    etymology: json['etymology'] ?? '',
    phonetics: json['phonetics'] ?? '',
    morphology: json['morphology'] ?? '',
    syntax: json['syntax'] ?? '',
    notes: json['notes'] ?? '',
    sources: List<String>.from(json['sources'] ?? []),
  );

  Map<String, dynamic> toJson() => {
    'definition': definition,
    'examples': examples,
    'etymology': etymology,
    'phonetics': phonetics,
    'morphology': morphology,
    'syntax': syntax,
    'notes': notes,
    'sources': sources,
  };
}

class LinguisticFeatures {
  bool vowelDrop;
  bool consonantSoftening;
  bool vowelHarmony;
  String root;
  List<String> suffixes;

  LinguisticFeatures({
    this.vowelDrop = false,
    this.consonantSoftening = false,
    this.vowelHarmony = false,
    this.root = '',
    this.suffixes = const [],
  });

  factory LinguisticFeatures.fromJson(Map<String, dynamic> json) =>
      LinguisticFeatures(
        vowelDrop: json['vowelDrop'] ?? false,
        consonantSoftening: json['consonantSoftening'] ?? false,
        vowelHarmony: json['vowelHarmony'] ?? false,
        root: json['root'] ?? '',
        suffixes: List<String>.from(json['suffixes'] ?? []),
      );

  Map<String, dynamic> toJson() => {
    'vowelDrop': vowelDrop,
    'consonantSoftening': consonantSoftening,
    'vowelHarmony': vowelHarmony,
    'root': root,
    'suffixes': suffixes,
  };
}

class AIMetadata {
  List<double> embedding;
  List<String> autoTags;
  String difficulty;
  List<String> similarItems;

  AIMetadata({
    this.embedding = const [],
    this.autoTags = const [],
    this.difficulty = 'A1',
    this.similarItems = const [],
  });

  factory AIMetadata.fromJson(Map<String, dynamic> json) => AIMetadata(
    embedding: List<double>.from(json['embedding'] ?? []),
    autoTags: List<String>.from(json['autoTags'] ?? []),
    difficulty: json['difficulty'] ?? 'A1',
    similarItems: List<String>.from(json['similarItems'] ?? []),
  );

  Map<String, dynamic> toJson() => {
    'embedding': embedding,
    'autoTags': autoTags,
    'difficulty': difficulty,
    'similarItems': similarItems,
  };
}

class SyncStatus {
  String firebaseId;
  String lastSync;
  String status;

  SyncStatus({
    this.firebaseId = '',
    this.lastSync = '',
    this.status = 'local',
  });

  factory SyncStatus.fromJson(Map<String, dynamic> json) => SyncStatus(
    firebaseId: json['firebaseId'] ?? '',
    lastSync: json['lastSync'] ?? '',
    status: json['status'] ?? 'local',
  );

  Map<String, dynamic> toJson() => {
    'firebaseId': firebaseId,
    'lastSync': lastSync,
    'status': status,
  };
}

class Record {
  String id;
  String language;
  String category;
  String title;
  Content content;
  LinguisticFeatures linguisticFeatures;
  AIMetadata aiMetadata;
  SyncStatus sync;

  Record({
    this.id = '',
    this.language = 'TR',
    this.category = '',
    this.title = '',
    Content? content,
    LinguisticFeatures? linguisticFeatures,
    AIMetadata? aiMetadata,
    SyncStatus? sync,
  })  : content = content ?? Content(),
        linguisticFeatures = linguisticFeatures ?? LinguisticFeatures(),
        aiMetadata = aiMetadata ?? AIMetadata(),
        sync = sync ?? SyncStatus();

  factory Record.fromFirestore(Map<String, dynamic> json, String firestoreDocId) {
    return Record(
      id: json['id'] ?? '',
      language: json['language'] ?? 'TR',
      category: json['category'] ?? '',
      title: json['title'] ?? '',
      content: Content.fromJson(json['content'] ?? {}),
      linguisticFeatures: LinguisticFeatures.fromJson(json['linguisticFeatures'] ?? {}),
      aiMetadata: AIMetadata.fromJson(json['aiMetadata'] ?? {}),
      sync: SyncStatus.fromJson(json['sync'] ?? {})..firebaseId = firestoreDocId,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'language': language,
      'category': category,
      'title': title,
      'content': content.toJson(),
      'linguisticFeatures': linguisticFeatures.toJson(),
      'aiMetadata': aiMetadata.toJson(),
      'sync': sync.toJson(),
    };
  }
}