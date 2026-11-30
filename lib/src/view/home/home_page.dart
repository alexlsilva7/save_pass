import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:save_pass/src/controller/profile_controller.dart';
import 'package:save_pass/src/controller/sqlite_password_controller.dart';
import 'package:save_pass/src/view/home/password_list_tile.dart';
import 'package:save_pass/src/view/home/search_text_field.dart';
import 'package:save_pass/ui/colors.dart';
import 'package:save_pass/ui/text_styles.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  Widget background() {
    return Column(
      children: [
        Container(
          color: AppColors.primary,
          height: 155,
        ),
        Expanded(
          child: Container(
            color: AppColors.black900,
          ),
        ),
      ],
    );
  }

  /// Iniciais do nome (até duas letras) exibidas no avatar.
  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  void _openProfile(BuildContext context) {
    Navigator.pushNamed(context, '/profile');
  }

  Widget _headerButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    Key? key,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.white),
        borderRadius: BorderRadius.circular(8),
      ),
      width: 48,
      height: 48,
      child: IconButton(
        key: key,
        tooltip: tooltip,
        icon: Icon(icon, color: AppColors.white),
        onPressed: onPressed,
      ),
    );
  }

  Widget header(BuildContext context) {
    final profile = context.watch<ProfileController>().profile;
    final name = profile?.username;
    final hasName = name != null && name.isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _openProfile(context),
            child: Row(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.black900,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  width: 48,
                  height: 48,
                  child: Center(
                    child: hasName
                        ? Text(
                            _initials(name),
                            style: AppTextStyle.headline6
                                .copyWith(color: AppColors.accent),
                          )
                        : const Icon(Icons.person, color: AppColors.accent),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: 'Olá, ',
                          style: AppTextStyle.headline5,
                          children: [
                            TextSpan(
                              text: hasName ? name : 'visitante',
                              style: AppTextStyle.headline4,
                            ),
                          ],
                        ),
                        key: const Key('home_greeting'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        hasName
                            ? 'Sinta-se seguro aqui'
                            : 'Toque para criar seu perfil',
                        style: AppTextStyle.subtitle2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        _headerButton(
          key: const Key('home_profile_button'),
          icon: Icons.person_outline,
          tooltip: 'Meu perfil',
          onPressed: () => _openProfile(context),
        ),
        const SizedBox(width: 8),
        _headerButton(
          icon: Icons.add,
          tooltip: 'Nova senha',
          onPressed: () => Navigator.pushNamed(context, '/new_password'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          background(),
          Consumer<SQlitePasswordController>(
              builder: (context, SQlitePasswordController controller, _) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 48),
                  header(context),
                  const SizedBox(height: 24),
                  SearchTextField(
                    hintText: 'Qual senha você procura?',
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        controller.search(value);
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Suas senhas',
                        style: AppTextStyle.headline5,
                      ),
                      Text('${controller.passwords.length} senhas',
                          style: AppTextStyle.bodyText2.copyWith(
                            color: AppColors.gray500,
                          )),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _searchController.text.isNotEmpty
                        ? ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: controller.filteredPasswords.length,
                            itemBuilder: (context, index) {
                              return PasswordListTile(
                                passwordService:
                                    controller.filteredPasswords[index],
                              );
                            },
                          )
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: controller.passwords.length,
                            itemBuilder: (context, index) {
                              return PasswordListTile(
                                passwordService: controller.passwords[index],
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          })
        ],
      ),
    );
  }
}
