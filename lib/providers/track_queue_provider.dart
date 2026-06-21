import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/audio_track.dart';
import '../services/metadata_service.dart';
import '../services/ffmpeg_service.dart';

class TrackQueueManager extends ChangeNotifier {
  List<AudioTrack> _tracks = [];
  List<AudioTrack> get tracks => _tracks;

  Future<void> addFiles(List<String> filePaths) async {
    for (final path in filePaths) {
      if (_tracks.any((t) => t.filePath == path)) continue;
      final fileName = path.split('/').last;
      final originalTags = await MetadataService.readTags(path);
      _tracks.add(AudioTrack(id: path, filePath: path, fileName: fileName, currentTags: originalTags));
    }
    notifyListeners();
  }

  void toggleSelection(String id) {
    _tracks = _tracks.map((t) => t.id == id ? t.copyWith(isSelected: !t.isSelected) : t).toList();
    notifyListeners();
  }

  void updateStagedFields({
    String? title,
    String? artist,
    String? album,
    String? albumArtist,
    String? genre,
    String? year,
    String? trackNumber,
    String? discNumber,
    Uint8List? coverArtBytes,
  }) {
    _tracks = _tracks.map((track) {
      if (!track.isSelected) return track;
      final base = track.stagedTags ?? track.currentTags;
      return track.copyWith(
        stagedTags: base.copyWith(
          title: title,
          artist: artist,
          album: album,
          albumArtist: albumArtist,
          genre: genre,
          year: year,
          trackNumber: trackNumber,
          discNumber: discNumber,
          coverArtBytes: coverArtBytes,
        ),
      );
    }).toList();
    notifyListeners();
  }

  Future<void> saveMetadataChangesLocally() async {
    for (int i = 0; i < _tracks.length; i++) {
      if (_tracks[i].isSelected && _tracks[i].stagedTags != null) {
        final success = await MetadataService.writeTags(_tracks[i].filePath, _tracks[i].stagedTags!);
        if (success) {
          _tracks[i] = _tracks[i].copyWith(currentTags: _tracks[i].stagedTags, stagedTags: null, status: ProcessingStatus.completed);
        } else {
          _tracks[i] = _tracks[i].copyWith(status: ProcessingStatus.failed);
        }
      }
    }
    notifyListeners();
  }
}