import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../model/note_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  List<Note> notes = [];

  final titleController = TextEditingController();
  final descController = TextEditingController();

  @override
  void initState(){
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {

    final data = await DBHelper.instance.getNotes();

    setState(() {
      notes = data.map((e)=>Note.fromMap(e)).toList();
    });
  }

  Future<void> addNote() async {

    if(titleController.text.isEmpty) return;

    await DBHelper.instance.insertNote({
      'title':titleController.text,
      'description':descController.text,
      'date':DateTime.now().toString().substring(0,16),
      'isDone':0
    });

    titleController.clear();
    descController.clear();

    loadNotes();
  }

  void showAddDialog(){

    showDialog(
        context: context,
        builder:(context){

          return AlertDialog(

            title:const Text("Add New Note"),

            content:Column(
              mainAxisSize:MainAxisSize.min,
              children:[

                TextField(
                  controller:titleController,
                  decoration:const InputDecoration(
                      labelText:"Title"
                  ),
                ),

                TextField(
                  controller:descController,
                  decoration:const InputDecoration(
                      labelText:"Description"
                  ),
                )
              ],
            ),

            actions:[

              TextButton(
                onPressed: (){
                  Navigator.pop(context);
                },
                child:const Text("Cancel"),
              ),

              ElevatedButton(
                onPressed: () async {

                  await addNote();

                  Navigator.pop(context);
                },
                child:const Text("Save"),
              )
            ],
          );
        }
    );
  }

  Future<void> deleteNote(int id) async {

    await DBHelper.instance.deleteNote(id);

    loadNotes();
  }

  Future<void> toggleDone(Note note) async {

    await DBHelper.instance.updateNote({

      'id':note.id,
      'title':note.title,
      'description':note.description,
      'date':note.date,
      'isDone':note.isDone==1?0:1
    });

    loadNotes();
  }

  @override
  Widget build(BuildContext context){

    int completed =
        notes.where((note)=>note.isDone==1).length;

    return Scaffold(

      backgroundColor: Colors.grey.shade100,

      floatingActionButton: FloatingActionButton(
        onPressed: (){
          showAddDialog();
        },
        child: const Icon(Icons.add),
      ),

      body: SafeArea(

        child: Padding(

          padding: const EdgeInsets.all(16),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              const Text(
                "My Notes",
                style: TextStyle(
                    fontSize:28,
                    fontWeight:FontWeight.bold
                ),
              ),

              const SizedBox(height:4),

              const Text(
                "Manage your notes easily",
                style: TextStyle(
                    color:Colors.grey
                ),
              ),

              const SizedBox(height:20),

              Row(

                children: [

                  statCard("Total",notes.length,Colors.blue),

                  const SizedBox(width:12),

                  statCard("Completed",completed,Colors.green),
                ],
              ),

              const SizedBox(height:20),

              const Text(
                "Saved Notes",
                style: TextStyle(
                    fontSize:18,
                    fontWeight:FontWeight.bold
                ),
              ),

              const SizedBox(height:10),

              Expanded(

                child: notes.isEmpty

                    ? const Center(
                  child: Text("No notes yet"),
                )

                    : ListView.builder(

                  itemCount: notes.length,

                  itemBuilder:(context,index){

                    final note = notes[index];

                    return Card(

                      elevation:3,

                      shape:RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12)
                      ),

                      child:ListTile(

                        onTap: (){
                          toggleDone(note);
                        },

                        leading:Icon(
                          note.isDone==1
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color:note.isDone==1
                              ? Colors.green
                              : Colors.grey,
                        ),

                        title:Text(
                          note.title,
                          style:TextStyle(
                              fontWeight:FontWeight.bold,
                              decoration:note.isDone==1
                                  ? TextDecoration.lineThrough
                                  : null
                          ),
                        ),

                        subtitle:Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children:[

                            Text(note.description),

                            const SizedBox(height:4),

                            Text(
                              note.date,
                              style:const TextStyle(
                                  fontSize:12,
                                  color:Colors.grey
                              ),
                            )
                          ],
                        ),

                        trailing:IconButton(
                          icon:const Icon(Icons.delete,
                              color:Colors.red),
                          onPressed: (){
                            deleteNote(note.id!);
                          },
                        ),
                      ),
                    );
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget statCard(String title,int value,Color color){

    return Expanded(

      child:Container(

        padding:const EdgeInsets.all(16),

        decoration:BoxDecoration(
            color:color,
            borderRadius:
            BorderRadius.circular(12)
        ),

        child:Column(

          children:[

            Text(
              value.toString(),
              style:const TextStyle(
                  fontSize:24,
                  color:Colors.white,
                  fontWeight:FontWeight.bold
              ),
            ),

            const SizedBox(height:6),

            Text(
              title,
              style:const TextStyle(
                  color:Colors.white
              ),
            )
          ],
        ),
      ),
    );
  }
}