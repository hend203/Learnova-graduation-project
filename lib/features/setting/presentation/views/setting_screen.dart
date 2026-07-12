import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/core/di/service_locator.dart';
import 'package:learnova/core/services/auth_services.dart';
import 'package:learnova/core/utils/app_router.dart';
import 'package:learnova/features/navigation/profile/models/user_model.dart';
import 'package:learnova/features/setting/presentation/cubit/setting_cubit.dart';
import 'package:learnova/features/setting/presentation/views/about_screen.dart';
import 'package:learnova/features/setting/presentation/views/help_desk_screen.dart';
import 'package:learnova/features/setting/presentation/views/language_screen.dart';
import 'package:learnova/features/setting/presentation/widgets/setting_tile.dart';
import 'package:learnova/features/setting/presentation/widgets/user_card.dart';
class SettingsScreen extends StatelessWidget {
  final UserModel user;
  const SettingsScreen({super.key, required this.user});
Future<void> showLogoutDialog(BuildContext context) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Logout'),
      content: const Text('Are you sure you want to logout?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel', style: TextStyle(color: Colors.black)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'Logout',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );
  if (confirm != true) return;

  await getIt<AuthService>().logout();
  if (!context.mounted) return;

  context.go(AppRouter.kLoginView);
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            UserCard(user: user),

            const SizedBox(height: 24),

            SettingTile(
              icon: Icons.person_outline,
              title: "Account",
              subtitle: "Security and personal info",
              onTap: () {},
            ),

            SettingTile(
              icon: Icons.language,
              title: "Language",
              subtitle: "Change display language",
              onTap: () {
                Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => BlocProvider.value(
      value: context.read<SettingsCubit>(),
      child: const LanguageScreen(),
    ),
  ),
);
              },
            ),

            SettingTile(
              icon: Icons.help_outline,
              title: "Help Desk",
              subtitle: "FAQs and support",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HelpDeskScreen()),
                );
              },
            ),

            SettingTile(
              icon: Icons.info_outline,
              title: "About",
              subtitle: "Version 1.0.0",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                );
              },
            ),

            const SizedBox(height: 24),

           SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.red.withOpacity(0.1),
      elevation: 0,
    ),
    onPressed: () => showLogoutDialog(context),
    icon: const Icon(Icons.logout, color: Colors.red),
    label: const Text(
      'Log Out',
      style: TextStyle(
        fontSize: 16,
        color: Colors.red,
      ),
    ),
  ),
),
          ],
        ),
      ),
    );
  }
}
