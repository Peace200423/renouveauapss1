class Song {
  final String id;
  final String title;
  final String lyrics;
  final String? author;
  final String? composer;
  final int? yearComposed;
  final String? copyrightInfo;
  final int? songNumber;
  final String? categoryId;
  final String status;
  final List<String> tags;
  final String? audioFileUrl;
  final String? sheetMusicUrl;
  final String? youtubeUrl;
  final String? spotifyUrl;
  final bool isFeatured;
  final int viewCount;
  final int favoriteCount;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Song({
    required this.id,
    required this.title,
    required this.lyrics,
    this.author,
    this.composer,
    this.yearComposed,
    this.copyrightInfo,
    this.songNumber,
    this.categoryId,
    required this.status,
    required this.tags,
    this.audioFileUrl,
    this.sheetMusicUrl,
    this.youtubeUrl,
    this.spotifyUrl,
    this.isFeatured = false,
    this.viewCount = 0,
    this.favoriteCount = 0,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Song.fromMap(Map<String, dynamic> map) {
    return Song(
      id: map['id'] as String,
      title: map['title'] as String,
      lyrics: map['lyrics'] as String,
      author: map['author'] as String?,
      composer: map['composer'] as String?,
      yearComposed: map['year_composed'] as int?,
      copyrightInfo: map['copyright_info'] as String?,
      songNumber: map['song_number'] as int?,
      categoryId: map['category_id'] as String?,
      status: map['status'] as String,
      tags: List<String>.from((map['tags'] as List?) ?? []),
      audioFileUrl: map['audio_file_url'] as String?,
      sheetMusicUrl: map['sheet_music_url'] as String?,
      youtubeUrl: map['youtube_url'] as String?,
      spotifyUrl: map['spotify_url'] as String?,
      isFeatured: map['is_featured'] as bool? ?? false,
      viewCount: map['view_count'] as int? ?? 0,
      favoriteCount: map['favorite_count'] as int? ?? 0,
      createdBy: map['created_by'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'lyrics': lyrics,
      'author': author,
      'composer': composer,
      'year_composed': yearComposed,
      'copyright_info': copyrightInfo,
      'song_number': songNumber,
      'category_id': categoryId,
      'status': status,
      'tags': tags,
      'audio_file_url': audioFileUrl,
      'sheet_music_url': sheetMusicUrl,
      'youtube_url': youtubeUrl,
      'spotify_url': spotifyUrl,
      'is_featured': isFeatured,
      'view_count': viewCount,
      'favorite_count': favoriteCount,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Song copyWith({
    String? id,
    String? title,
    String? lyrics,
    String? author,
    String? composer,
    int? yearComposed,
    String? copyrightInfo,
    int? songNumber,
    String? categoryId,
    String? status,
    List<String>? tags,
    String? audioFileUrl,
    String? sheetMusicUrl,
    String? youtubeUrl,
    String? spotifyUrl,
    bool? isFeatured,
    int? viewCount,
    int? favoriteCount,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      lyrics: lyrics ?? this.lyrics,
      author: author ?? this.author,
      composer: composer ?? this.composer,
      yearComposed: yearComposed ?? this.yearComposed,
      copyrightInfo: copyrightInfo ?? this.copyrightInfo,
      songNumber: songNumber ?? this.songNumber,
      categoryId: categoryId ?? this.categoryId,
      status: status ?? this.status,
      tags: tags ?? this.tags,
      audioFileUrl: audioFileUrl ?? this.audioFileUrl,
      sheetMusicUrl: sheetMusicUrl ?? this.sheetMusicUrl,
      youtubeUrl: youtubeUrl ?? this.youtubeUrl,
      spotifyUrl: spotifyUrl ?? this.spotifyUrl,
      isFeatured: isFeatured ?? this.isFeatured,
      viewCount: viewCount ?? this.viewCount,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
