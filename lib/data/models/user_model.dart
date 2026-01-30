class UserModel{
  final String userId;
  final String userName;

  UserModel({required this.userId, required this.userName});

  Map<String,dynamic> toMap(){
    return {
      'name': userName
    };
  }
  
  factory UserModel.fromFirestore(Map<String,dynamic>date, String docId){
    return UserModel(userId: docId, userName: date['name']);
  }
}