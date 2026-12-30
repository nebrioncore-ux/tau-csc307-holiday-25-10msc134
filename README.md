# TAU CSC 307 – Flutter Holiday Assignment

**Student Name:** Khalid Olalekan Odeyinka  
**Matric Number:** 25/10MSC134  
**Department:** Computer Science  
**Level:** 300 Level  
**Institution:** Thomas Adewumi University  
**Course:** CSC 307 – Flutter Application Development

## Project Overview

This repository contains four independent Flutter applications developed as part of the CSC 307 holiday assignment. Each application demonstrates different Flutter development concepts, interactive user interfaces, state management and application functionality.

## Applications

### 1. Student Digital ID & Profile Card
A digital student profile application displaying student information in a clean interface.

**Features:**
- Student name, matric number, department and level.
- Email, phone number and GitHub profile.
- Student biography.
- Light and dark mode switching.

**Screenshots:**

![Student Profile](app1_profile_card/screenshots/profile.png)

![Dark Mode](app1_profile_card/screenshots/dark_mode.png)

### 2. Smart Unit Converter & CGPA Calculator
An application combining unit conversion tools with an academic CGPA calculator.

**Features:**
- Length, weight and temperature conversion.
- Course code and credit unit entry.
- Grade selection from A to F.
- Automatic GPA calculation.
- Course removal and input validation.

**Screenshots:**

![Unit Converter](app2_unit_converter/screenshots/converter.png)

![CGPA Calculator](app2_unit_converter/screenshots/cgpa.png)

### 3. Expense & Budget Tracker
A personal finance application for monitoring income, expenses and available balance.

**Features:**
- Income and expense tracking.
- Automatic balance calculations.
- Transaction categories and date selection.
- Transaction filtering.
- Swipe-to-delete with Undo.
- Local transaction persistence.

**Screenshots:**

![Expense Dashboard](app3_expense_tracker/screenshots/dashboard.png)

![Add Transaction](app3_expense_tracker/screenshots/add_transaction.png)

### 4. Offline Notes & Task Manager
A notes application that allows users to create, organise and manage notes offline.

**Features:**
- Create, edit and delete notes.
- Search notes in real time.
- Pin and unpin notes.
- Mark notes as completed.
- Save notes locally using shared_preferences.

**Screenshots:**

![Notes Dashboard](app4_notes_app/screenshots/notes.png)

![Edit Note](app4_notes_app/screenshots/edit_note.png)

## Technologies Used

- Flutter
- Dart
- Material Design 3
- shared_preferences
- intl
- Git and GitHub

## Project Structure

```text
tau-csc307-holiday-25-10msc134/
├── README.md
├── app1_profile_card/
├── app2_unit_converter/
├── app3_expense_tracker/
└── app4_notes_app/
```

## How to Run the Applications

Install Flutter and Chrome, clone this repository, then open the repository directory in your terminal.

Run each application independently:

```bash
cd app1_profile_card
flutter pub get
flutter run -d chrome
```

For the other applications, return to the repository root and replace the folder name with `app2_unit_converter`, `app3_expense_tracker`, or `app4_notes_app`.

## Repository

[GitHub – TAU CSC 307 Flutter Holiday Assignment](https://github.com/nebrioncore-ux/tau-csc307-holiday-25-10msc134)

---

Developed by **Khalid Olelakan Odeyinka**
Matric NO: **25/10MSC134**
Thomas Adewumi University | Computer Science