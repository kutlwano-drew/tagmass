import 'dart:io';
import 'package:metadata_god/metadata_god.dart';
import '../models/audio_track.dart';

class FFmpegService {
  /// Writes metadata tags and duplicates files natively without deep hook allocations.
  /// Dynamically targets user's requested container extension layout formats.
  static Future<String?> transcodeToTargetFormat({
    required String inputPath,
    required EditableTags tags,
    required String targetExtension,
  }) async {
    try {
      final inputDirectory = File(inputPath).parent.path;
      final originalNameWithoutExtension = inputPath.split('/').last.split('.').first;
      
      // Builds export paths using the dynamic dropdown selection
      final outputPath = "$inputDirectory/${originalNameWithoutExtension}_processed.$targetExtension";

      final inputFile = File(inputPath);
      if (!await inputFile.exists()) {
        stderr.writeln("Tagging Failure: Input file does not exist.");
        return null;
      }

      // Read current source metadata to extract image frames if no new ones are provided
      Picture? targetPicture;
      try {
        final currentMetadata = await MetadataGod.readMetadata(file: inputPath);
        if (tags.coverArtBytes != null) {
          targetPicture = Picture(
            mimeType: "image/jpeg",
            data: tags.coverArtBytes!,
          );
        } else {
          targetPicture = currentMetadata.picture;
        }
      } catch (readError) {
        stderr.writeln("Source tag reading exception during transcode stage: $readError");
      }

      final existingFile = File(outputPath);
      if (await existingFile.exists()) {
        await existingFile.delete();
      }
      
      // Copy the source file over to the new format path destination
      await inputFile.copy(outputPath);

      // Build unified layout payload matching metadata_god's exact schema definition
      final unifiedPayload = Metadata(
        title: tags.title?.isNotEmpty == true ? tags.title : null,
        artist: tags.artist?.isNotEmpty == true ? tags.artist : null,
        album: tags.album?.isNotEmpty == true ? tags.album : null,
        albumArtist: tags.albumArtist?.isNotEmpty == true ? tags.albumArtist : null,
        genre: tags.genre?.isNotEmpty == true ? tags.genre : null,
        year: tags.year?.isNotEmpty == true ? int.tryParse(tags.year!) : null,
        trackNumber: tags.trackNumber?.isNotEmpty == true ? int.tryParse(tags.trackNumber!) : null,
        discNumber: tags.discNumber?.isNotEmpty == true ? int.tryParse(tags.discNumber!) : null,
        picture: targetPicture,
        // comment parameter dropped to match package limits
      );

      // Write the clean, un-fragmented metadata to the newly copied container path
      await MetadataGod.writeMetadata(file: outputPath, metadata: unifiedPayload);
      
      return outputPath;
    } catch (e) {
      stderr.writeln("Tagging System Engine Exception: $e");
      return null;
    }
  }
}