import 'package:flutter/foundation.dart';
import 'package:save_pass/src/model/profile_model.dart';
import 'package:save_pass/src/model/repository/interface/i_profile_repository.dart';
import 'package:save_pass/src/model/repository/sqlite_password_respository.dart';
import 'package:save_pass/src/model/repository/sqlite_profile_repository.dart';

class ProfileController extends ChangeNotifier {
  /// Abre a base SQLite do app e carrega o perfil salvo.
  ProfileController() {
    _ready = SQlitePasswordRepository.open().then((database) {
      _repository = SQliteProfileRepository(database);
      return _load();
    });
  }

  /// Permite injetar um repositório (útil em testes).
  ProfileController.withRepository(IProfileRepository repository)
      : _repository = repository {
    _ready = _load();
  }

  late IProfileRepository _repository;
  late final Future<void> _ready;

  ProfileModel? _profile;
  bool _isLoading = true;

  ProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;

  /// Conclui quando o perfil salvo já foi carregado.
  Future<void> get ready => _ready;

  Future<void> _load() async {
    _profile = await _repository.getProfile();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveProfile(ProfileModel profile) async {
    await _ready;
    await _repository.saveProfile(profile);
    _profile = profile;
    notifyListeners();
  }
}
