import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:save_pass/src/controller/profile_controller.dart';
import 'package:save_pass/src/model/profile_model.dart';
import 'package:save_pass/src/view/profile/profile_validators.dart';
import 'package:save_pass/ui/colors.dart';
import 'package:save_pass/ui/components/app_button.dart';
import 'package:save_pass/ui/components/app_form_field.dart';
import 'package:save_pass/ui/text_styles.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isObscure = true;
  bool _isSaving = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final controller = context.read<ProfileController>();
    // Preenche os campos com o perfil salvo assim que ele estiver carregado.
    controller.ready.then((_) {
      if (!mounted) return;
      final profile = controller.profile;
      if (profile != null) {
        _usernameController.text = profile.username;
        _emailController.text = profile.email;
        _passwordController.text = profile.password;
      }
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      // A partir daqui, os erros são revalidados enquanto o usuário digita.
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Corrija os campos destacados')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final profile = ProfileModel(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    await context.read<ProfileController>().saveProfile(profile);
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil salvo com sucesso')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Meu Perfil'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidateMode,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _ProfileHeader(),
                  const SizedBox(height: 32),
                  AppFormField(
                    key: const Key('profile_username'),
                    label: 'Nome de usuário',
                    hintText: 'Como você quer ser chamado',
                    icon: Icons.person_outline,
                    controller: _usernameController,
                    validator: ProfileValidators.username,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                  ),
                  const SizedBox(height: 20),
                  AppFormField(
                    key: const Key('profile_email'),
                    label: 'E-mail de recuperação',
                    hintText: 'nome@exemplo.com',
                    icon: Icons.email_outlined,
                    controller: _emailController,
                    validator: ProfileValidators.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: 20),
                  AppFormField(
                    key: const Key('profile_password'),
                    label: 'Senha',
                    hintText: 'Mínimo de 6 caracteres',
                    icon: Icons.lock_outline,
                    controller: _passwordController,
                    validator: ProfileValidators.password,
                    obscureText: _isObscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    suffix: IconButton(
                      tooltip: _isObscure ? 'Mostrar senha' : 'Ocultar senha',
                      icon: Icon(
                        _isObscure ? Icons.visibility_off : Icons.visibility,
                        color: AppColors.gray200,
                      ),
                      onPressed: () => setState(() => _isObscure = !_isObscure),
                    ),
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    key: const Key('profile_save'),
                    onPressed: _isSaving ? null : _save,
                    text: _isSaving ? 'Salvando...' : 'Salvar',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Avatar e subtítulo no topo da tela de perfil.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.black800,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.accent, width: 2),
          ),
          child: const Icon(Icons.person, size: 48, color: AppColors.accent),
        ),
        const SizedBox(height: 16),
        Text(
          'Mantenha seus dados atualizados',
          textAlign: TextAlign.center,
          style: AppTextStyle.subtitle2.copyWith(color: AppColors.gray200),
        ),
      ],
    );
  }
}
