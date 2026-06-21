import 'dart:typed_data';

enum ProcessingStatus { idle, saving, completed, failed }

class EditableTags {
  final String? title;
  final String? artist;
  final String? album;
  final String? albumArtist;
  final String? genre;
  final String? year;
  final String? trackNumber;
  final String? discNumber;
  final String? comment;
  final Uint8List? coverArtBytes;

  const EditableTags({
    this.title,
    this.artist,
    this.album,
    this.albumArtist,
    this.genre,
    this.year,
    this.trackNumber,
    this.discNumber,
    this.comment,
    this.coverArtBytes,
  });

  EditableTags copyWith({
    String? title,
    String? artist,
    String? album,
    String? albumArtist,
    String? genre,
    String? year,
    String? trackNumber,
    String? discNumber,
    String? comment,
    Uint8List? coverArtBytes,
  }) {
    return EditableTags(
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      albumArtist: albumArtist ?? this.albumArtist,
      genre: genre ?? this.genre,
      year: year ?? this.year,
      trackNumber: trackNumber ?? this.trackNumber,
      discNumber: discNumber ?? this.discNumber,
      comment: comment ?? this.comment,
      coverArtBytes: coverArtBytes ?? this.coverArtBytes,
    );
  }
}

class AudioTrack {
  final String id;
  final String filePath;
  final String fileName;
  final EditableTags currentTags;
  final EditableTags? stagedTags;
  final ProcessingStatus status;
  final bool isSelected;

  const AudioTrack({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.currentTags,
    this.stagedTags,
    this.status = ProcessingStatus.idle,
    this.isSelected = false,
  });

  String get currentExtension => filePath.split('.').last.toLowerCase();

  // Fallback helper to always get the most up-to-date data for the UI
  EditableTags get displayTags => stagedTags ?? currentTags;

  AudioTrack copyWith({
    String? id,
    String? filePath,
    String? fileName,
    EditableTags? currentTags,
    EditableTags? stagedTags,
    ProcessingStatus? status,
    bool? isSelected,
  }) {
    return AudioTrack(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      currentTags: currentTags ?? this.currentTags,
      stagedTags: stagedTags ?? this.stagedTags,
      status: status ?? this.status,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}