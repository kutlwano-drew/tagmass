import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/track_queue_provider.dart';

class BatchEditPanel extends StatefulWidget {
  final TrackQueueManager manager;
  const BatchEditPanel({Key? key, required this.manager}) : super(key: key);

  @override
  State<BatchEditPanel> createState() => _BatchEditPanelState();
}

class _BatchEditPanelState extends State<BatchEditPanel> {
  late TextEditingController _artistController;
  late TextEditingController _albumController;
  late TextEditingController _albumArtistController;
  late TextEditingController _genreController;
  late TextEditingController _yearController;

  @override
  void initState() {
    super.initState();
    _artistController = TextEditingController();
    _albumController = TextEditingController();
    _albumArtistController = TextEditingController();
    _genreController = TextEditingController();
    _yearController = TextEditingController();
  }

  @override
  void dispose() {
    _artistController.dispose();
    _albumController.dispose();
    _albumArtistController.dispose();
    _genreController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _dispatchBatchChange({Uint8List? artwork}) {
    widget.manager.updateStagedFields(
      artist: _artistController.text.isEmpty ? null : _artistController.text,
      album: _albumController.text.isEmpty ? null : _albumController.text,
      albumArtist: _albumArtistController.text.isEmpty ? null : _albumArtistController.text,
      genre: _genreController.text.isEmpty ? null : _genreController.text,
      year: _yearController.text.isEmpty ? null : _yearController.text,
      coverArtBytes: artwork,
      // comment argument dropped to remain byte-compatible with the backend schema limits
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedTracks = widget.manager.tracks.where((t) => t.isSelected).toList();
    if (selectedTracks.isEmpty) return const SizedBox.shrink();

    final activeArtBytes = selectedTracks.firstWhere(
      (t) => t.displayTags.coverArtBytes != null,
      orElse: () => selectedTracks.first,
    ).displayTags.coverArtBytes;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            const Icon(Icons.edit_note, color: Color(0xFF6366F1)),
            const SizedBox(width: 8),
            Text(
              "Batch Configuration (${selectedTracks.length})",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Center(
          child: GestureDetector(
            onTap: () async {
              final result = await FilePicker.pickFiles(type: FileType.image);
              if (result != null && result.files.single.path != null) {
                final bytes = await File(result.files.single.path!).readAsBytes();
                _dispatchBatchChange(artwork: bytes);
              }
            },
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFF27272A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF3F3F46)),
              ),
              child: activeArtBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.memory(activeArtBytes, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.add_photo_alternate_outlined, size: 40, color: Colors.grey),
                        SizedBox(height: 8),
                        Text("Inject Shared Art", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildInputField("Artist", _artistController),
        _buildInputField("Album", _albumController),
        _buildInputField("Album Artist", _albumArtistController),
        _buildInputField("Genre", _genreController),
        _buildInputField("Year", _yearController, maxCharacters: 4),
        // Comment UI element removed entirely from list viewport layout
      ],
    );
  }

  Widget _buildInputField(String description, TextEditingController controller, {bool multipage = false, int? maxCharacters}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        maxLines: multipage ? 3 : 1,
        maxLength: maxCharacters,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        onChanged: (_) => _dispatchBatchChange(),
        decoration: InputDecoration(
          labelText: description,
          counterText: "",
          labelStyle: const TextStyle(color: Colors.grey),
          fillColor: const Color(0xFF27272A),
          filled: true,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF3F3F46)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
          ),
        ),
      ),
    );
  }
}