class Note {

  int? id;
  String title;
  String description;
  String date;
  int isDone;

  Note({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    this.isDone = 0
  });

  Map<String,dynamic> toMap(){

    return{
      'id': id,
      'title': title,
      'description': description,
      'date': date,
      'isDone': isDone
    };
  }

  factory Note.fromMap(Map<String,dynamic> map){

    return Note(
        id: map['id'],
        title: map['title'],
        description: map['description'],
        date: map['date'],
        isDone: map['isDone']
    );
  }
}