import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/audio_track.dart';
import '../providers/track_queue_provider.dart';

class WorkbenchScreen extends StatefulWidget {
  final TrackQueueManager manager;
  const WorkbenchScreen({Key? key, required this.manager}) : super(key: key);
  @override
  State<WorkbenchScreen> createState() => _WorkbenchScreenState();
}

class _WorkbenchScreenState extends State<WorkbenchScreen> {
  String? _focusedTrackId;

  @override
  Widget build(BuildContext context) {
    final track = _focusedTrackId != null 
        ? widget.manager.tracks.firstWhere((t) => t.id == _focusedTrackId) 
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF121214),
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(child: track == null ? const Center(child: Text("Select track", style: TextStyle(color: Colors.grey))) : _buildEditor(track)),
        ],
      ),
    );
  }

  Widget _buildEditor(AudioTrack track) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Row(children: [
             Container(width: 80, height: 80, color: Colors.grey[900], child: track.displayTags.coverArtBytes != null ? Image.memory(track.displayTags.coverArtBytes!, fit: BoxFit.cover) : const Icon(Icons.music_note, color: Colors.grey)),
             const SizedBox(width: 20),
             Text(track.fileName, style: const TextStyle(color: Colors.white, fontSize: 20))
          ]),
          const SizedBox(height: 30),
          Expanded(child: Wrap(spacing: 20, runSpacing: 20, children: [
            _buildField("Title", track.displayTags.title, (v) => widget.manager.updateStagedFields(title: v)),
            _buildField("Artist", track.displayTags.artist, (v) => widget.manager.updateStagedFields(artist: v)),
            _buildField("Album", track.displayTags.album, (v) => widget.manager.updateStagedFields(album: v)),
            _buildField("Album Artist", track.displayTags.albumArtist, (v) => widget.manager.updateStagedFields(albumArtist: v)),
            _buildField("Genre", track.displayTags.genre, (v) => widget.manager.updateStagedFields(genre: v)),
            _buildField("Year", track.displayTags.year, (v) => widget.manager.updateStagedFields(year: v)),
            _buildField("Track", track.displayTags.trackNumber, (v) => widget.manager.updateStagedFields(trackNumber: v)),
            _buildField("Disc Number", track.displayTags.discNumber, (v) => widget.manager.updateStagedFields(discNumber: v)),
          ])),
          ElevatedButton(onPressed: widget.manager.saveMetadataChangesLocally, child: const Text("Save Metadata"))
        ],
      ),
    );
  }

  Widget _buildField(String label, String? val, Function(String) onChanged) {
    return SizedBox(width: 280, child: TextFormField(
      key: ValueKey(label + (val ?? '')),
      initialValue: val ?? '',
      decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(color: Colors.grey)),
      style: const TextStyle(color: Colors.white),
      onChanged: onChanged,
    ));
  }

  Widget _buildSidebar() => Container(width: 300, color: const Color(0xFF1A1A1E), child: ListView.builder(
    itemCount: widget.manager.tracks.length,
    itemBuilder: (_, i) => ListTile(
      title: Text(widget.manager.tracks[i].fileName, style: const TextStyle(color: Colors.white)),
      onTap: () => setState(() => _focusedTrackId = widget.manager.tracks[i].id),
    )
  ));
}