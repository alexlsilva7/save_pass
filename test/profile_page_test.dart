import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:save_pass/src/controller/profile_controller.dart';
import 'package:save_pass/src/model/profile_model.dart';
import 'package:save_pass/src/model/repository/interface/i_profile_repository.dart';
import 'package:save_pass/src/view/profile/profile_page.dart';

/// Repositório em memória para os testes (sem SQLite).
class FakeProfileRepository implements IProfileRepository {
  FakeProfileRepository([this.saved]);

  ProfileModel? saved;
  int saveCount = 0;

  @override
  Future<ProfileModel?> getProfile() async => saved;

  @override
  Future<void> saveProfile(ProfileModel profile) async {
    saveCount++;
    saved = profile;
  }
}

Future<void> _pumpProfilePage(
  WidgetTester tester,
  ProfileController controller,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

Future<void> _tapSave(WidgetTester tester) async {
  final save = find.byKey(const Key('profile_save'));
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

Finder _field(String key) => find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(TextFormField),
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('mostra erros e não salva quando os dados são inválidos',
      (tester) async {
    final repository = FakeProfileRepository();
    final controller = ProfileController.withRepository(repository);
    await _pumpProfilePage(tester, controller);

    // Tudo vazio.
    await _tapSave(tester);
    expect(find.text('Informe o nome de usuário'), findsOneWidget);
    expect(find.text('Informe o e-mail de recuperação'), findsOneWidget);
    expect(find.text('Informe a senha'), findsOneWidget);

    // Valores curtos / mal formatados.
    await tester.enterText(_field('profile_username'), 'Al');
    await tester.enterText(_field('profile_email'), 'al@email');
    await tester.enterText(_field('profile_password'), '123');
    await _tapSave(tester);
    expect(find.text('O nome deve ter pelo menos 3 caracteres'), findsOneWidget);
    expect(find.text('Informe um e-mail válido'), findsOneWidget);
    expect(find.text('A senha deve ter pelo menos 6 caracteres'), findsOneWidget);

    expect(repository.saveCount, 0);
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('salva um perfil válido e volta para a tela anterior',
      (tester) async {
    final repository = FakeProfileRepository();
    final controller = ProfileController.withRepository(repository);
    await _pumpProfilePage(tester, controller);

    await tester.enterText(_field('profile_username'), '  Ana Silva ');
    await tester.enterText(_field('profile_email'), 'ana@email.com');
    await tester.enterText(_field('profile_password'), 'segredo1');
    await _tapSave(tester);

    expect(repository.saveCount, 1);
    expect(repository.saved?.username, 'Ana Silva');
    expect(repository.saved?.email, 'ana@email.com');
    expect(controller.profile?.username, 'Ana Silva');
    expect(find.byType(ProfilePage), findsNothing);
  });

  testWidgets('preenche os campos com o perfil já salvo', (tester) async {
    final repository = FakeProfileRepository(
      const ProfileModel(
        username: 'Ana Silva',
        email: 'ana@email.com',
        password: 'segredo1',
      ),
    );
    final controller = ProfileController.withRepository(repository);
    await _pumpProfilePage(tester, controller);

    expect(find.text('Ana Silva'), findsOneWidget);
    expect(find.text('ana@email.com'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(_field('profile_password')).controller?.text,
      'segredo1',
    );
  });
}
