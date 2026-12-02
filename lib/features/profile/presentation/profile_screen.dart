import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  String? _selectedDistrict;
  String _selectedRole = 'Extension Officer';
  String _selectedLanguage = 'English';
  late Box _box;

  static const _districts = [
    'CENTRAL', 'CHOBE', 'GHANZI', 'KGALAGADI', 'KGATLENG',
    'KWENENG', 'NORTH EAST', 'NORTH WEST', 'SOUTH EAST', 'SOUTHERN',
  ];
  static const _roles = [
    'Farmer', 'Livestock Keeper', 'Extension Officer', 'Researcher',
  ];

  @override
  void initState() {
    super.initState();
    _box = Hive.box('profile');
    _nameController.text = _box.get('name', defaultValue: '');
    _selectedDistrict = _box.get('district');
    _selectedRole = _box.get('role', defaultValue: 'Extension Officer');
    _selectedLanguage = _box.get('language', defaultValue: 'English');
  }

  void _save() {
    _box.put('name', _nameController.text.trim());
    _box.put('district', _selectedDistrict);
    _box.put('role', _selectedRole);
    _box.put('language', _selectedLanguage);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Profile saved')),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDeep,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Profile'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('SAVE', style: TextStyle(color: AppColors.accentCyan, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Center(
            child: Container(
              width: 96, height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.accentGradient,
                border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 2),
                boxShadow: [
                  BoxShadow(color: AppColors.accentCyan.withValues(alpha: 0.3), blurRadius: 20),
                ],
              ),
              child: const Icon(Icons.person, size: 56, color: AppColors.primaryDeep),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          _label('NAME'),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration('Your name'),
          ),

          const SizedBox(height: AppSpacing.md),
          _label('HOME DISTRICT'),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _selectedDistrict,
            dropdownColor: AppColors.surface,
            decoration: _inputDecoration('Select district'),
            items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(color: Colors.white)))).toList(),
            onChanged: (v) => setState(() => _selectedDistrict = v),
          ),

          const SizedBox(height: AppSpacing.md),
          _label('ROLE'),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _selectedRole,
            dropdownColor: AppColors.surface,
            decoration: _inputDecoration('Select role'),
            items: _roles.map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(color: Colors.white)))).toList(),
            onChanged: (v) => setState(() => _selectedRole = v ?? _selectedRole),
          ),

          const SizedBox(height: AppSpacing.md),
          _label('LANGUAGE'),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _langButton('English', 'EN')),
              const SizedBox(width: 8),
              Expanded(child: _langButton('Setswana', 'TN')),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () {
              _save();
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accentCyan,
              foregroundColor: AppColors.primaryDeep,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('SAVE & RETURN', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.0)),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(text, style: const TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5));
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accentCyan),
      ),
    );
  }

  Widget _langButton(String lang, String code) {
    final selected = _selectedLanguage == lang;
    return GestureDetector(
      onTap: () => setState(() => _selectedLanguage = lang),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentCyan : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? AppColors.accentCyan : Colors.white.withValues(alpha: 0.1)),
        ),
        child: Center(
          child: Text(
            '$code · $lang',
            style: TextStyle(
              color: selected ? AppColors.primaryDeep : Colors.white.withValues(alpha: 0.7),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
