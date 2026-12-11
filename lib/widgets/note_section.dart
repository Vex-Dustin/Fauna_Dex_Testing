import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/animal.dart';
import '../providers/notes_provider.dart';

/// Kotak catatan kesan pengguna untuk satu satwa favorit.
/// Ketuk kotaknya untuk menulis atau mengubah catatan.
class NoteSection extends StatelessWidget {
  final Animal animal;

  const NoteSection({super.key, required this.animal});

  @override
  Widget build(BuildContext context) {
    final note = context.select<NotesProvider, String>(
          (n) => n.noteOf(animal.id),
    );
    final scheme = Theme.of(context).colorScheme;
    final isEmpty = note.isEmpty;

    return Material(
      color: scheme.secondaryContainer.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showNoteSheet(context, animal),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.edit_note_rounded),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Kesanku saat menemukan satwa ini',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Icon(
                    isEmpty ? Icons.add_circle_outline : Icons.edit_outlined,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                isEmpty
                    ? 'Ketuk untuk menulis. Di mana kamu melihatnya? Apa yang kamu rasakan?'
                    : note,
                style: TextStyle(
                  height: 1.4,
                  fontStyle: isEmpty ? FontStyle.italic : FontStyle.normal,
                  color: isEmpty ? Colors.grey.shade600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showNoteSheet(BuildContext context, Animal animal) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _NoteSheet(animal: animal),
  );
}

class _NoteSheet extends StatefulWidget {
  final Animal animal;

  const _NoteSheet({required this.animal});

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TextEditingController _controller;
  late final bool _hadNote;

  @override
  void initState() {
    super.initState();
    final existing = context.read<NotesProvider>().noteOf(widget.animal.id);
    _hadNote = existing.isNotEmpty;
    _controller = TextEditingController(text: existing);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save(String text, String message) async {
    final notes = context.read<NotesProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    await notes.setNote(widget.animal.id, text);
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kesan saat menemukan ${widget.animal.name}',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 3,
            maxLines: 6,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText:
              'Contoh: Pertama kali lihat di Taman Nasional... rasanya takjub!',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (_hadNote)
                TextButton.icon(
                  onPressed: () => _save('', 'Catatan dihapus'),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () =>
                    _save(_controller.text, 'Catatan disimpan'),
                icon: const Icon(Icons.check),
                label: const Text('Simpan'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}