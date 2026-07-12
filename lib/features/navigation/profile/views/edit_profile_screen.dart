import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/core/constants/app_colors.dart';
import 'package:learnova/features/navigation/profile/models/user_model.dart';
import 'package:learnova/features/navigation/profile/presentation/cubit/edit_profile_cubit.dart';
import 'package:learnova/features/navigation/profile/presentation/cubit/edit_profile_state.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/build_field.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/edit_profile_app_bar.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/gender_chip.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/save_changes_button.dart';
import 'package:learnova/features/navigation/profile/presentation/widgets/section_label.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {

  late TextEditingController nameController;
  late TextEditingController birthDateController;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  String gender = 'female';

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.user.name);
    birthDateController =
        TextEditingController(text: widget.user.birthDate ?? '');
    gender = widget.user.gender ?? 'female';

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    ));

    _animController.forward();
  }

  @override
  void dispose() {
    nameController.dispose();
    birthDateController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    context.read<EditProfileCubit>().updateProfile(
      name: nameController.text,
      birthDate: birthDateController.text,
      gender: gender,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: now,
    );

    if (picked != null) {
      birthDateController.text =
      '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditProfileCubit, EditProfileState>(
  listener: (context, state) {
    if (state.isSuccess) {
      Navigator.pop(context,true);
    }

    if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error!)),
      );
    }
  },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: CustomScrollView(
              slivers: [
                SliverAppBarHeader(user: widget.user),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionLabel('Personal Info'),
                        const SizedBox(height: 16),

                        buildField(
                          controller: nameController,
                          label: 'Full Name',
                          icon: Icons.person_outline_rounded,
                        ),

                        const SizedBox(height: 14),

                        GestureDetector(
                          onTap: _pickDate,
                          child: AbsorbPointer(
                            child: buildField(
                              controller: birthDateController,
                              label: 'Birth Date',
                              icon: Icons.cake_outlined,
                              hint: 'YYYY-MM-DD',
                              suffix: const Icon(Icons.calendar_month_outlined),
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        sectionLabel('Gender'),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            genderChip(
                              label: 'Male',
                              icon: Icons.male_rounded,
                              value: 'male',
                              gender: gender,
                              onTap: () => setState(() => gender = 'male'),
                            ),
                            const SizedBox(width: 12),
                            genderChip(
                              label: 'Female',
                              icon: Icons.female_rounded,
                              value: 'female',
                              gender: gender,
                              onTap: () => setState(() => gender = 'female'),
                            ),
                          ],
                        ),
                      SizedBox(height: 40,),
                      SaveChangesButton(
  onTap: _saveProfile,
),],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}