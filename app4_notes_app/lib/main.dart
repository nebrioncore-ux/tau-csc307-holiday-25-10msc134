
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NotesApp());
}

class Note {
  String id;
  String title;
  String body;
  DateTime updatedAt;
  bool isPinned;
  bool isCompleted;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.isPinned = false,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
    'isPinned': isPinned,
    'isCompleted': isCompleted,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'],
    title: json['title'],
    body: json['body'],
    updatedAt: DateTime.parse(json['updatedAt']),
    isPinned: json['isPinned'] ?? false,
    isCompleted: json['isCompleted'] ?? false,
  );
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NoteNest',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6257D9),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F7FC),
      ),
      home: const NotesHomePage(),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  const NotesHomePage({super.key});

  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> {
  List<Note> notes = [];
  bool isLoading = true;
  String searchQuery = '';
  bool showCompleted = false;

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('notenest_notes');

    if (saved != null) {
      try {
        final List decoded = jsonDecode(saved);
        notes = decoded.map((item) => Note.fromJson(item)).toList();
      } catch (_) {
        notes = [];
      }
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'notenest_notes',
      jsonEncode(notes.map((note) => note.toJson()).toList()),
    );
  }

  List<Note> get filteredNotes {
    final result = notes.where((note) {
      final matchesSearch =
          note.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          note.body.toLowerCase().contains(searchQuery.toLowerCase());

      return matchesSearch && note.isCompleted == showCompleted;
    }).toList();

    result.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });

    return result;
  }

  void openEditor({Note? existing}) {
    final titleController =
        TextEditingController(text: existing?.title ?? '');
    final bodyController =
        TextEditingController(text: existing?.body ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 22,
          right: 22,
          top: 24,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 25,
        ),
        child: StatefulBuilder(
          builder: (context, updateSheet) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'Create a note' : 'Edit note',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Note title',
                    hintText: 'Give your note a title',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: bodyController,
                  minLines: 5,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: 'Your thoughts',
                    hintText: 'Write something here...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      final title = titleController.text.trim();
                      final body = bodyController.text.trim();

                      if (title.isEmpty && body.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter a title or note.'),
                          ),
                        );
                        return;
                      }

                      setState(() {
                        if (existing == null) {
                          notes.add(Note(
                            id: DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            title: title.isEmpty ? 'Untitled note' : title,
                            body: body,
                            updatedAt: DateTime.now(),
                          ));
                        } else {
                          existing.title =
                              title.isEmpty ? 'Untitled note' : title;
                          existing.body = body;
                          existing.updatedAt = DateTime.now();
                        }
                      });

                      await saveNotes();
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                      }
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save note'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> togglePin(Note note) async {
    setState(() {
      note.isPinned = !note.isPinned;
      note.updatedAt = DateTime.now();
    });
    await saveNotes();
  }

  Future<void> toggleCompleted(Note note) async {
    setState(() {
      note.isCompleted = !note.isCompleted;
      note.updatedAt = DateTime.now();
    });
    await saveNotes();
  }

  Future<void> deleteNote(Note note) async {
    final index = notes.indexOf(note);

    setState(() => notes.remove(note));
    await saveNotes();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Note deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            setState(() {
              notes.insert(
                index.clamp(0, notes.length),
                note,
              );
            });
            await saveNotes();
          },
        ),
      ),
    );
  }

  String formatDate(DateTime date) {
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = notes.where((n) => n.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FC),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFF6257D9)),
            SizedBox(width: 9),
            Text(
              'NoteNest',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search notes',
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: NotesSearchDelegate(
                  notes: notes,
                  onEdit: openEditor,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openEditor(),
        backgroundColor: const Color(0xFF6257D9),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF6257D9),
                          Color(0xFF9289EF),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'YOUR PERSONAL SPACE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${notes.length} notes saved',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '$completedCount completed tasks · Keep your ideas organized.',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _filterButton('My Notes', false),
                      const SizedBox(width: 10),
                      _filterButton('Completed', true),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    showCompleted ? 'Completed notes' : 'Recent notes',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filteredNotes.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  showCompleted
                                      ? Icons.task_alt
                                      : Icons.note_alt_outlined,
                                  size: 55,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  showCompleted
                                      ? 'No completed notes yet'
                                      : 'Your notes will appear here',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Tap New note to get started.',
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 90),
                            itemCount: filteredNotes.length,
                            itemBuilder: (context, index) {
                              final note = filteredNotes[index];

                              return Dismissible(
                                key: ValueKey(note.id),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) => deleteNote(note),
                                background: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.only(right: 22),
                                  alignment: Alignment.centerRight,
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade400,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                  ),
                                ),
                                child: Card(
                                  elevation: 0,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  color: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(15),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                note.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  decoration:
                                                      note.isCompleted
                                                          ? TextDecoration
                                                              .lineThrough
                                                          : null,
                                                  color: note.isCompleted
                                                      ? Colors.grey
                                                      : Colors.black87,
                                                ),
                                              ),
                                            ),
                                            if (note.isPinned)
                                              const Icon(
                                                Icons.push_pin,
                                                size: 17,
                                                color: Color(0xFF6257D9),
                                              ),
                                            PopupMenuButton<String>(
                                              onSelected: (value) {
                                                if (value == 'edit') {
                                                  openEditor(existing: note);
                                                } else if (value == 'pin') {
                                                  togglePin(note);
                                                } else if (value == 'delete') {
                                                  deleteNote(note);
                                                }
                                              },
                                              itemBuilder: (_) => [
                                                const PopupMenuItem(
                                                  value: 'edit',
                                                  child: Text('Edit'),
                                                ),
                                                PopupMenuItem(
                                                  value: 'pin',
                                                  child: Text(
                                                    note.isPinned
                                                        ? 'Unpin'
                                                        : 'Pin note',
                                                  ),
                                                ),
                                                const PopupMenuItem(
                                                  value: 'delete',
                                                  child: Text('Delete'),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        if (note.body.isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            note.body,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              height: 1.4,
                                              decoration: note.isCompleted
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.access_time,
                                              size: 14,
                                              color: Colors.grey.shade500,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              formatDate(note.updatedAt),
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey.shade500,
                                              ),
                                            ),
                                            const Spacer(),
                                            TextButton.icon(
                                              onPressed: () =>
                                                  toggleCompleted(note),
                                              icon: Icon(
                                                note.isCompleted
                                                    ? Icons.undo
                                                    : Icons.check_circle_outline,
                                                size: 16,
                                              ),
                                              label: Text(
                                                note.isCompleted
                                                    ? 'Restore'
                                                    : 'Complete',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _filterButton(String label, bool completed) {
    final selected = showCompleted == completed;

    return Expanded(
      child: OutlinedButton(
        onPressed: () => setState(() => showCompleted = completed),
        style: OutlinedButton.styleFrom(
          backgroundColor:
              selected ? const Color(0xFF6257D9) : Colors.white,
          foregroundColor:
              selected ? Colors.white : Colors.black87,
          side: BorderSide(
            color: selected
                ? const Color(0xFF6257D9)
                : Colors.grey.shade300,
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(label),
      ),
    );
  }
}

class NotesSearchDelegate extends SearchDelegate {
  final List<Note> notes;
  final Function({Note? existing}) onEdit;

  NotesSearchDelegate({
    required this.notes,
    required this.onEdit,
  });

  @override
  String get searchFieldLabel => 'Search your notes...';

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(
      icon: const Icon(Icons.clear),
      onPressed: () => query = '',
    ),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, null),
  );

  @override
  Widget buildResults(BuildContext context) => _results();

  @override
  Widget buildSuggestions(BuildContext context) => _results();

  Widget _results() {
    final matches = notes.where((note) {
      return note.title.toLowerCase().contains(query.toLowerCase()) ||
          note.body.toLowerCase().contains(query.toLowerCase());
    }).toList();

    if (matches.isEmpty) {
      return const Center(child: Text('No matching notes found.'));
    }

    return ListView.builder(
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final note = matches[index];

        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.note_outlined),
          ),
          title: Text(note.title),
          subtitle: Text(
            note.body,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            close(context, null);
            onEdit(existing: note);
          },
        );
      },
    );
  }
}