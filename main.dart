// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class Note {
  int id;
  String texte;
  String date;

  Note({required this.id, required this.texte, required this.date});
}

Future <void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://bwyhlbijgqxbvrpeewcb.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJ3eWhsYmlqZ3F4YnZycGVld2NiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ1NDUwNDIsImV4cCI6MjA4MDEyMTA0Mn0.my53VeshImD6SvZhABHekO-wnPUgmNBPjUXmMFkBrS8',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SupaNotes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter SupaNotes'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Note> notes = [];
  bool isLoading = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png', 
              height: 30,
              width: 30,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 12),
            Text(
              widget.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.amber,
                fontSize: 20,
              ),
            ),
          ],
        ),
        

        actions: [
          IconButton(
            icon: const Icon(Icons.note_add),
            color: Colors.amber,
            iconSize: 25,
            onPressed: addNote,
          )
        ],
      ),
      body: isLoading
      ? const Center(child: CircularProgressIndicator())
      : SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: notesColumnBuilder()
            ),
        ),
      );
    }

  Column notesColumnBuilder() {
    return Column(
      children: notes.map((note) => cardBuilder(note)).toList(),
    );
  }

  Card cardBuilder(Note note) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.texte,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Text(note.date,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.blue,
                    ),
                ),
                Spacer(),

                IconButton(
                  icon: Icon(Icons.edit_document, color: Colors.green),
                  iconSize: 24,
                  onPressed: () => editNote(note),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  iconSize: 24,
                  onPressed: () => deleteNote(note),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
  void addNote() {

    TextEditingController texteController = TextEditingController();

    final date = DateTime.now();
    final dateAujordhui = '${date.day.toString().padLeft(2, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.year}';

    TextEditingController dateController = TextEditingController(text: dateAujordhui);

    showDialog(
      context: context, 
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Ajouter une note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: texteController,
                decoration: InputDecoration(
                  labelText: 'Texte de la note',
                  hintText: 'Entrez le texte ici',
                  ),
                maxLines: 3,
              ),
              SizedBox(height: 16),

              TextField(
                controller: dateController,
                decoration: InputDecoration(
                  labelText: 'Date',
                  hintText: 'Entrez la date ici',
                  ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Annuler'),
            ),

            TextButton(
              onPressed: () async{

                if (texteController.text.isNotEmpty && dateController.text.isNotEmpty) {
                  try {
                    await supabase
                      .from('notes')
                      .insert({
                        'texte': texteController.text,
                        'date': dateController.text,
                      });
                    await loadNotes();
                    Navigator.of(context).pop();
                  } catch (error) {
                    debugPrint('Erreur lors de l\'ajout de la note : $error');
                  }
                }
              },
              child: Text('Ajouter'),
            ),
          ],
        );
      }
    );
  }
  void deleteNote(Note note) {
    showDialog(
      context: context, 
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Supprimer la note'),
          content: Text('Êtes-vous sûr de vouloir supprimer cette note ?'),
          actions: [
            TextButton(
              child: Text('Annuler'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              onPressed: () async {
              try {

                await supabase.from('notes').delete().eq('id', note.id);

                await loadNotes();

                Navigator.of(context).pop();
              } catch (error) {
                debugPrint('Erreur lors de la suppression : $error');
              }
            },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: Text('Supprimer'),
            ),
          ],
        );
      }
    );
  }
  
  void editNote(Note note) {
    TextEditingController texteController = TextEditingController(text: note.texte);
    TextEditingController dateController = TextEditingController(text: note.date);  

    showDialog(
      context: context, 
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Modifier la note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: texteController,
                decoration: InputDecoration(
                  labelText: 'Texte de la note',
                ),
                maxLines: 3,
              ),
              SizedBox(height: 16),

              TextField(
                controller: dateController,
                decoration: InputDecoration(
                  labelText: 'Date (aaaa-mm-jj)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Annuler'),
            ),

            TextButton(
              onPressed: () async {
              try {
                await supabase.from('notes').update({
                  'texte': texteController.text,
                  'date': dateController.text,
                }).eq('id', note.id);

                await loadNotes();

                Navigator.of(context).pop();
              } catch (error) {
                debugPrint('Erreur lors de la modification : $error');
              }
              },
              child: Text('Enregistrer'),
            ),
          ],
        );
      }
    );
  }
  Future<void> loadNotes() async {
    setState(() {
      isLoading = true;
    });

    try {

    final response = await supabase 
      .from('notes') 
      .select() 
      .order('id', ascending: false);
    
    final List<Note> loadedNotes = [];
    for (var item in response) {
      loadedNotes.add(Note(
        id: item['id'],
        texte: item['texte'],
        date: item['date']
      ));
    }

    setState(() {
      notes = loadedNotes;
      isLoading = false;
    });
    } catch (e) {
      debugPrint('Erreur lors du chargement des notes : $e');
      setState(() {
        isLoading = false;
      });
    }
  }
  @override
  void initState() {
    super.initState();
    loadNotes();
  }
}