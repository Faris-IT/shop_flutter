import '../models/user_model.dart';

final List<UserModel> dummyUsers = [
  UserModel(
    id: '1',
    username: 'user',
    password: '1234',
    isSeller: false,
  ),
  UserModel(
    id: '2',
    username: 'Faris',
    password: '1234',
    isSeller: false,
  ),
  UserModel(
    id: '3',
    username: 'seller',
    password: '1234',
    isSeller: true,
  ),
];