
import 'package:flutter/material.dart';

void main() {
  runApp(const StudentDigitalIdApp());
}

class StudentDigitalIdApp extends StatefulWidget {
  const StudentDigitalIdApp({super.key});

  @override
  State<StudentDigitalIdApp> createState() => _StudentDigitalIdAppState();
}

class _StudentDigitalIdAppState extends State<StudentDigitalIdApp> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Digital ID',
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2457D6),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF719AFF),
          brightness: Brightness.dark,
        ),
      ),
      home: StudentProfileScreen(
        isDarkMode: isDarkMode,
        onThemeChanged: (value) {
          setState(() {
            isDarkMode = value;
          });
        },
      ),
    );
  }
}

class StudentProfileScreen extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const StudentProfileScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  static const String studentName = 'Khalid Odeyinka';
  static const String matricNumber = '25/10MSC134';
  static const String department = 'Computer Science';
  static const String level = '300 Level';
  static const String email = 'odeyinkakhalid@gmail.com';
  static const String phone = '08162943420';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Student Digital ID',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'My Student Profile',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your academic identity, all in one place.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Student identity card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF2457D6),
                          Color(0xFF153A91),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 38,
                              backgroundColor: Colors.white,
                              child: Text(
                                'KO',
                                style: TextStyle(
                                  color: Color(0xFF2457D6),
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.verified_outlined,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'STUDENT',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          studentName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Computer Science Student',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(height: 1, color: Colors.white38),
                        const SizedBox(height: 18),
                        const Row(
                          children: [
                            Expanded(
                              child: _CardDetail(
                                label: 'MATRIC NUMBER',
                                value: matricNumber,
                              ),
                            ),
                            Expanded(
                              child: _CardDetail(
                                label: 'ACADEMIC LEVEL',
                                value: level,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),
                  const _SectionTitle(title: 'Academic Information'),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          _InfoRow(
                            icon: Icons.badge_outlined,
                            title: 'Matriculation Number',
                            value: matricNumber,
                          ),
                          const Divider(height: 26),
                          _InfoRow(
                            icon: Icons.school_outlined,
                            title: 'Department',
                            value: department,
                          ),
                          const Divider(height: 26),
                          _InfoRow(
                            icon: Icons.layers_outlined,
                            title: 'Current Level',
                            value: level,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),
                  const _SectionTitle(title: 'Contact Information'),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        _ContactTile(
                          icon: Icons.email_outlined,
                          title: 'Email Address',
                          value: email,
                        ),
                        const Divider(height: 1, indent: 65),
                        _ContactTile(
                          icon: Icons.phone_outlined,
                          title: 'Phone Number',
                          value: phone,
                        ),
                        const Divider(height: 1, indent: 65),
                        const _ContactTile(
                          icon: Icons.code,
                          title: 'GitHub Profile',
                          value: 'Add your GitHub username',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),
                  const _SectionTitle(title: 'About Me'),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.person_outline,
                            color: colors.primary,
                            size: 26,
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Text(
                              'I am a Computer Science student currently '
                              'in 300 Level, interested in technology, '
                              'programming and building practical digital '
                              'solutions.',
                              style: TextStyle(height: 1.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),
                  const _SectionTitle(title: 'App Settings'),
                  const SizedBox(height: 12),
                  Card(
                    child: SwitchListTile(
                      value: isDarkMode,
                      onChanged: onThemeChanged,
                      secondary: Icon(
                        isDarkMode ? Icons.dark_mode : Icons.light_mode,
                        color: colors.primary,
                      ),
                      title: const Text(
                        'Dark Mode',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        isDarkMode
                            ? 'Dark appearance is enabled'
                            : 'Light appearance is enabled',
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),
                  Center(
                    child: Text(
                      'STUDENT DIGITAL ID • 2026',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: colors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ContactTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 6,
      ),
      leading: CircleAvatar(
        backgroundColor: colors.primaryContainer,
        child: Icon(icon, color: colors.primary),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: SelectableText(value),
    );
  }
}

class _CardDetail extends StatelessWidget {
  final String label;
  final String value;

  const _CardDetail({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
