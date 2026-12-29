
import 'package:flutter/material.dart';

void main() {
  runApp(const SmartCalculatorApp());
}

class SmartCalculatorApp extends StatelessWidget {
  const SmartCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Calculator',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2457D6),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
      ),
      home: const CalculatorHome(),
    );
  }
}

class Course {
  final String code;
  final int units;
  final String grade;

  Course({
    required this.code,
    required this.units,
    required this.grade,
  });

  double get points {
    const grades = {
      'A': 5.0,
      'B': 4.0,
      'C': 3.0,
      'D': 2.0,
      'E': 1.0,
      'F': 0.0,
    };
    return grades[grade] ?? 0;
  }
}

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key});

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  int selectedTab = 0;
  String category = 'Length';
  String fromUnit = 'Meters';
  String toUnit = 'Kilometers';
  final valueController = TextEditingController();

  final codeController = TextEditingController();
  final unitsController = TextEditingController();
  String selectedGrade = 'A';

  final List<Course> courses = [];

  final Map<String, Map<String, double>> conversions = {
    'Length': {
      'Meters': 1,
      'Kilometers': 1000,
      'Centimeters': 0.01,
      'Miles': 1609.344,
      'Feet': 0.3048,
    },
    'Weight': {
      'Kilograms': 1,
      'Grams': 0.001,
      'Pounds': 0.453592,
      'Ounces': 0.0283495,
      'Tonnes': 1000,
    },
    'Temperature': {},
  };

  double get convertedValue {
    final value = double.tryParse(valueController.text) ?? 0;

    if (category == 'Temperature') {
      if (fromUnit == toUnit) return value;
      if (fromUnit == 'Celsius' && toUnit == 'Fahrenheit') {
        return value * 9 / 5 + 32;
      }
      if (fromUnit == 'Fahrenheit' && toUnit == 'Celsius') {
        return (value - 32) * 5 / 9;
      }
      if (fromUnit == 'Celsius' && toUnit == 'Kelvin') {
        return value + 273.15;
      }
      if (fromUnit == 'Kelvin' && toUnit == 'Celsius') {
        return value - 273.15;
      }
      if (fromUnit == 'Fahrenheit' && toUnit == 'Kelvin') {
        return (value - 32) * 5 / 9 + 273.15;
      }
      return (value - 273.15) * 9 / 5 + 32;
    }

    final units = conversions[category]!;
    return value * units[fromUnit]! / units[toUnit]!;
  }

  double get totalPoints =>
      courses.fold(0, (sum, course) => sum + course.points * course.units);

  int get totalUnits =>
      courses.fold(0, (sum, course) => sum + course.units);

  double get gpa => totalUnits == 0 ? 0 : totalPoints / totalUnits;

  List<String> get unitNames {
    if (category == 'Temperature') {
      return ['Celsius', 'Fahrenheit', 'Kelvin'];
    }
    return conversions[category]!.keys.toList();
  }

  void changeCategory(String? value) {
    if (value == null) return;
    setState(() {
      category = value;
      fromUnit = unitNames.first;
      toUnit = unitNames.last;
    });
  }

  void addCourse() {
    final code = codeController.text.trim().toUpperCase();
    final units = int.tryParse(unitsController.text.trim());

    if (code.isEmpty || units == null || units < 1 || units > 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a course code and credit units from 1 to 6.'),
        ),
      );
      return;
    }

    setState(() {
      courses.add(Course(
        code: code,
        units: units,
        grade: selectedGrade,
      ));
      codeController.clear();
      unitsController.clear();
      selectedGrade = 'A';
    });
  }

  @override
  void dispose() {
    valueController.dispose();
    codeController.dispose();
    unitsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Calculator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.calculate_outlined,
                color: Theme.of(context).colorScheme.primary),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Calculate smarter.',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Convert everyday units and track your academic performance.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _tabButton('Unit Converter', 0),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _tabButton('CGPA Calculator', 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  if (selectedTab == 0) _buildConverter(),
                  if (selectedTab == 1) _buildGpaCalculator(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabButton(String title, int index) {
    final active = selectedTab == index;
    return FilledButton.tonal(
      onPressed: () => setState(() => selectedTab = index),
      style: FilledButton.styleFrom(
        backgroundColor: active
            ? const Color(0xFF2457D6)
            : Colors.white,
        foregroundColor: active ? Colors.white : Colors.black87,
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
      child: Text(title),
    );
  }

  Widget _buildConverter() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Unit Conversion',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            const Text('Conversion category'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: ['Length', 'Weight', 'Temperature']
                  .map((item) =>
                      DropdownMenuItem(value: item, child: Text(item)))
                  .toList(),
              onChanged: changeCategory,
            ),
            const SizedBox(height: 18),
            const Text('Enter value'),
            const SizedBox(height: 8),
            TextField(
              controller: valueController,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              decoration: const InputDecoration(
                hintText: 'Enter a number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _unitDropdown(
                    'From',
                    fromUnit,
                    (value) => setState(() => fromUnit = value!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _unitDropdown(
                    'To',
                    toUnit,
                    (value) => setState(() => toUnit = value!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EEFF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CONVERTED RESULT',
                      style: TextStyle(
                          color: Color(0xFF2457D6),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1)),
                  const SizedBox(height: 10),
                  Text(
                    valueController.text.trim().isEmpty
                        ? '0.00'
                        : convertedValue.toStringAsFixed(4),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF153A91),
                    ),
                  ),
                  Text(toUnit,
                      style: const TextStyle(color: Color(0xFF2457D6))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _unitDropdown(
      String label, String selected, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selected,
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          ),
          items: unitNames
              .map((unit) =>
                  DropdownMenuItem(value: unit, child: Text(unit)))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildGpaCalculator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2457D6), Color(0xFF153A91)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('YOUR CURRENT GPA',
                  style: TextStyle(
                      color: Colors.white70,
                      letterSpacing: 1,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                gpa.toStringAsFixed(2),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                '$totalUnits credit units • ${courses.length} courses',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (gpa / 5).clamp(0.0, 1.0),
                backgroundColor: Colors.white24,
                color: Colors.white,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text('Add a course',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                TextField(
                  controller: codeController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Course code',
                    hintText: 'e.g. CSC 301',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: unitsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Credit units (1–6)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedGrade,
                  decoration: const InputDecoration(
                    labelText: 'Grade',
                    border: OutlineInputBorder(),
                  ),
                  items: ['A', 'B', 'C', 'D', 'E', 'F']
                      .map((grade) => DropdownMenuItem(
                          value: grade, child: Text(grade)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => selectedGrade = value!),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: addCourse,
                    icon: const Icon(Icons.add),
                    label: const Text('Add course'),
                    style: FilledButton.styleFrom(
                        padding: const EdgeInsets.all(15)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Your courses',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('${courses.length} added',
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 10),
        if (courses.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('No courses added yet. Add your first course.'),
              ),
            ),
          ),
        ...courses.asMap().entries.map((entry) {
          final index = entry.key;
          final course = entry.value;
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFE8EEFF),
                child: Text(course.grade,
                    style: const TextStyle(
                        color: Color(0xFF2457D6),
                        fontWeight: FontWeight.bold)),
              ),
              title: Text(course.code,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  '${course.units} credit units • ${course.points.toStringAsFixed(1)} grade points'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => setState(() => courses.removeAt(index)),
              ),
            ),
          );
        }),
      ],
    );
  }
}