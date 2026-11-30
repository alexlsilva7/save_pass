import 'package:save_pass/src/model/profile_model.dart';
import 'package:save_pass/src/model/repository/interface/i_profile_repository.dart';
import 'package:sqflite/sqflite.dart';

/// Salva o perfil na mesma base SQLite das senhas, em uma tabela com uma
/// única linha (id = 1).
class SQliteProfileRepository implements IProfileRepository {
  SQliteProfileRepository(this.database);

  final Database database;

  static const _profileId = 1;

  @override
  Future<ProfileModel?> getProfile() async {
    final result = await database.query(
      'profile',
      where: 'id = ?',
      whereArgs: [_profileId],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return ProfileModel.fromJson(result.first);
  }

  @override
  Future<void> saveProfile(ProfileModel profile) async {
    await database.insert(
      'profile',
      {'id': _profileId, ...profile.toJson()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
