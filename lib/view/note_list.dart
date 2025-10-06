import 'package:flutter/material.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:sqlitelocalstorage/models/note_model.dart';
import 'package:sqlitelocalstorage/utils/db_helper.dart';
import 'package:sqlitelocalstorage/view/noteDetails.dart';

class NoteList extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return NoteListState();
  }
}

class NoteListState extends State<NoteList> {
  DatabaseHelper databaseHelper = DatabaseHelper();
  List<NoteModel> noteList = [];
  int count = 0;

  @override
  Widget build(BuildContext context) {
    if (noteList.isEmpty) {
      updateListView();
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text('Notes', style: TextStyle(color: Colors.white)),
      ),
      body: getNoteListView(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        onPressed: () {
          navigateToDetail('Add Note', null);
        },
        tooltip: 'Add Note',
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  ListView getNoteListView() {
    return ListView.builder(
      itemCount: count,
      itemBuilder: (BuildContext context, int position) {
        return Card(
          color: Colors.white,
          elevation: 2.0,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: getPriorityColor(
                this.noteList[position].priority,
              ),
              child: getPriorityIcon(this.noteList[position].priority),
            ),
            title: Text(this.noteList[position].title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  this.noteList[position].description ?? '',
                  style: TextStyle(color: Colors.black87),
                ),
                SizedBox(height: 5),
                Text(
                  this.noteList[position].date,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            trailing: InkWell(
              onTap: () {
                _delete(context, noteList[position]);
              },
              child: Icon(Icons.delete, color: Colors.grey),
            ),
            onTap: () {
              navigateToDetail('Edit Note', this.noteList[position]);
            },
          ),
        );
      },
    );
  }

  Color getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.yellow;
      default:
        return Colors.yellow;
    }
  }

  Icon getPriorityIcon(int priority) {
    switch (priority) {
      case 1:
        return Icon(Icons.play_arrow, color: Colors.white);
      case 2:
        return Icon(Icons.keyboard_arrow_right, color: Colors.white);
      default:
        return Icon(Icons.keyboard_arrow_right, color: Colors.white);
    }
  }

  void _delete(BuildContext context, NoteModel note) async {
    int result = await databaseHelper.deleteNote(note.id!);
    if (result != 0) {
      showSnackBar(context, 'Note Deleted Successfully!');
      updateListView();
    }
  }

  void showSnackBar(BuildContext context, String message) {
    final snackBar = SnackBar(content: Text(message));
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  void navigateToDetail(String title, NoteModel? note) async {
    bool result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return Notedetails(title, note: note);
        },
      ),
    );

    if (result == true) {
      updateListView();
    }
  }

  void updateListView() {
    final Future<Database> dbFuture = databaseHelper.initializeDatabase();
    dbFuture.then((database) {
      Future<List<NoteModel>> noteListFuture = databaseHelper.getNoteList();
      noteListFuture.then((noteList) {
        setState(() {
          this.noteList = noteList;
          this.count = noteList.length;
        });
      });
    });
  }
}
