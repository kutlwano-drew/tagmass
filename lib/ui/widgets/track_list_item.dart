import 'package:flutter/material.dart';
import '../../models/audio_track.dart';

class TrackListItem extends StatelessWidget {
  final AudioTrack track;
  final bool isFocused;         // Explicit identifier for panel focus highlighting
  final VoidCallback onTap;       // Immediate view loading trigger
  final VoidCallback onToggle;   // Batch toggle check selection handler

  const TrackListItem({
    Key? key,
    required this.track,
    required this.isFocused,
    required this.onTap,
    required this.onToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayTags = track.displayTags;

    return InkWell(
      onTap: onTap, // Instant center panel view loading hook on click
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: isFocused ? const Color(0xFF1E1E24) : const Color(0xFF1A1A1E),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isFocused ? const Color(0xFF6366F1).withOpacity(0.5) : const Color(0xFF2A2A32),
            width: isFocused ? 1.5 : 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Checkbox(
              value: track.isSelected,
              activeColor: const Color(0xFF6366F1),
              onChanged: (_) => onToggle(), // Isolated batch inclusion check
            ),
            const SizedBox(width: 8),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF27272A),
                borderRadius: BorderRadius.circular(6),
              ),
              child: displayTags.coverArtBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(displayTags.coverArtBytes!, fit: BoxFit.cover),
                    )
                  : const Icon(Icons.music_note, color: Colors.grey),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayTags.title?.isNotEmpty == true ? displayTags.title! : track.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayTags.artist?.isNotEmpty == true ? displayTags.artist! : "Unknown Artist",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            _buildTrailingLifecycleStatus(),
          ],
        ),
      ),
    );
  }

  /// Dynamic trailing engine handler mapping your new linear states
  Widget _buildTrailingLifecycleStatus() {
    switch (track.status) {
      case ProcessingStatus.saving:
        return const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2, 
            valueColor: AlwaysStoppedAnimation(Color(0xFF6366F1)),
          ),
        );
      case ProcessingStatus.completed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF065F46),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            "DONE",
            style: TextStyle(color: Color(0xFF34D399), fontSize: 10, fontWeight: FontWeight.bold),
          ),
        );
      case ProcessingStatus.failed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF991B1B),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            "FAILED",
            style: TextStyle(color: Color(0xFFFCA5A5), fontSize: 10, fontWeight: FontWeight.bold),
          ),
        );
      case ProcessingStatus.idle:
      default:
        // Render nothing when clear and stable
        return const SizedBox.shrink();
    }
  }
}