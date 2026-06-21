import 'dart:io';
import 'package:metadata_god/metadata_god.dart';
import '../models/audio_track.dart';

class MetadataService {
  /// Core Read: Parses native metadata headers using static FFI compilation
  static Future<EditableTags> readTags(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return const EditableTags();

      // 1. Pull raw unmutated structure directly from metadata_god
      final nativeMeta = await MetadataGod.readMetadata(file: filePath);

      // 2. Map primitive types safely into your app's EditableTags schema
      return EditableTags(
        title: nativeMeta.title,
        artist: nativeMeta.artist,
        album: nativeMeta.album,
        albumArtist: nativeMeta.albumArtist,
        genre: nativeMeta.genre,
        year: nativeMeta.year?.toString(),
        trackNumber: nativeMeta.trackNumber?.toString(),
        discNumber: nativeMeta.discNumber?.toString(),
        // Extract raw image byte array from the native picture block frame
        coverArtBytes: nativeMeta.picture?.data,
        comment: null, // Dropped to respect package schema limits
      );
    } catch (e) {
      stderr.writeln("Native Parser Stream Exception on Read: $e");
      return const EditableTags();
    }
  }

  /// Core Write: Commits metadata changes losslessly by anchoring art buffers
  static Future<bool> writeTags(String filePath, EditableTags stagedTags) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;

      // 1. Introspect file state first to extract existing cover art if unchanged
      final currentMetadata = await MetadataGod.readMetadata(file: filePath);

      // 2. Build the output payload explicitly adhering to available properties
      final unifiedPayload = Metadata(
        title: stagedTags.title,
        artist: stagedTags.artist,
        album: stagedTags.album,
        albumArtist: stagedTags.albumArtist,
        genre: stagedTags.genre,
        year: stagedTags.year != null ? int.tryParse(stagedTags.year!) : null,
        trackNumber: stagedTags.trackNumber != null ? int.tryParse(stagedTags.trackNumber!) : null,
        discNumber: stagedTags.discNumber != null ? int.tryParse(stagedTags.discNumber!) : null,
        
        // Lossless Art Guard
        picture: stagedTags.coverArtBytes != null 
            ? Picture(mimeType: "image/jpeg", data: stagedTags.coverArtBytes!)
            : currentMetadata.picture,
      );

      // 3. Commit modification to file header padding frames natively
      await MetadataGod.writeMetadata(
        file: filePath,
        metadata: unifiedPayload,
      );
      
      return true;
    } catch (e) {
      stderr.writeln("Native Writer FFI Exception on Local Save: $e");
      return false;
    }
  }
}