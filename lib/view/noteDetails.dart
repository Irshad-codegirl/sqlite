import 'package:flutter/material.dart';
import 'package:sqlitelocalstorage/models/note_model.dart';
import 'package:sqlitelocalstorage/utils/db_helper.dart';

class Notedetails extends StatefulWidget {
  final String appBarTitle;
  final NoteModel? note;

  Notedetails(this.appBarTitle, {this.note, Key? key}) : super(key: key);

  @override
  State<Notedetails> createState() => _NotedetailsState();
}

class _NotedetailsState extends State<Notedetails> {
  static const List<String> _priorities = ['High', 'Low'];
  String _selectedPriority = 'Low';

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final DatabaseHelper helper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      titleController.text = widget.note!.title;
      descriptionController.text = widget.note!.description ?? '';
      // <<< FIXED LINE: use `priority` (singular)
      _selectedPriority = (widget.note!.priority == 1) ? 'High' : 'Low';
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    String title = titleController.text.trim();
    String desc = descriptionController.text.trim();
    int priority = (_selectedPriority == 'High') ? 1 : 2;
    String date = DateTime.now().toIso8601String();

    if (title.isEmpty) {
      _showSnackBar('Please enter title');
      return;
    }

    if (widget.note == null) {
      // Insert new
      NoteModel newNote = NoteModel(title, date, priority, desc);
      int id = await helper.insertNote(newNote);
      if (id != 0)
        Navigator.pop(context, true);
      else
        _showSnackBar('Error saving note');
    } else {
      // Update existing
      NoteModel updated = NoteModel.withId(
        widget.note!.id,
        title,
        date,
        priority,
        desc,
      );
      int result = await helper.updateNote(updated);
      if (result != 0)
        Navigator.pop(context, true);
      else
        _showSnackBar('Error updating note');
    }
  }

  Future<void> _delete() async {
    if (widget.note == null || widget.note!.id == null) {
      _showSnackBar('No note to delete');
      return;
    }
    int result = await helper.deleteNote(widget.note!.id!);
    if (result != 0)
      Navigator.pop(context, true);
    else
      _showSnackBar('Error deleting note');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text(
          widget.appBarTitle,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 30.0),
        child: ListView(
          children: <Widget>[
            ListTile(
              title: DropdownButton<String>(
                value: _selectedPriority,
                items: _priorities.map((String val) {
                  return DropdownMenuItem<String>(value: val, child: Text(val));
                }).toList(),
                onChanged: (v) => setState(() => _selectedPriority = v!),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15.0),
              child: TextField(
                controller: titleController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                  labelText: 'Title',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15.0),
              child: TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                  labelText: 'Description',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      onPressed: _save,
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      onPressed: _delete,
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
