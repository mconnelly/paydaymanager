# PayDay Manager

A Flutter application for personal finance management, helping users track income, expenses, and forecast their financial future.

## Features

- **Income Management**: Track multiple income sources with various payment schedules (weekly, bi-weekly, monthly)
- **Expense Tracking**: Monitor recurring expenses and bills
- **Ad-hoc Transactions**: Record one-time income or expenses
- **Financial Forecasting**: View projected balance for up to 365 days
- **Overdraft Protection**: Set overdraft limits and track interest charges
- **Visual Analytics**: Charts and graphs to visualize financial trends
- **Multiple Currency Support**: Choose from various currency symbols

## Getting Started

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- An Android/iOS device or emulator

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/paydaymanager-flutter-project.git
cd paydaymanager-flutter-project
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # Application entry point
├── models/                   # Data models
│   ├── adhoc_transaction.dart
│   ├── employer.dart
│   ├── expense.dart
│   ├── forecast_entry.dart
│   └── payment_schedule.dart
├── providers/                # State management
│   ├── data_provider.dart
│   └── purchase_provider.dart
├── screens/                  # UI screens
│   ├── main_scaffold.dart    # Main navigation structure
│   ├── employer_list_screen.dart
│   ├── expense_list_screen.dart
│   ├── forecast_content.dart
│   ├── settings_screen.dart
│   └── test_data_screen.dart
├── services/                 # Business logic
│   └── database_service.dart
├── utils/                    # Utilities
│   └── test_data_generator.dart
└── widgets/                  # Reusable widgets
    ├── adhoc_transaction_dialog.dart
    └── depletion_warning.dart
```

## Key Features Detail

### Balance Forecasting
- Projects your balance for 30, 60, 90, 180, or 365 days
- Shows when balance will deplete or go into overdraft
- Visual warnings for low balance situations

### Overdraft Management
- Set overdraft limits for emergency buffer
- Configure annual interest rates (APR)
- Track accumulated interest charges
- Visual indicators when using overdraft

### Test Data
- Built-in test scenarios for development and demonstration
- Four pre-configured scenarios:
  - Many incomes, one expense
  - Many expenses, one income
  - Balanced income and expenses
  - Frequent ad-hoc transactions

## Technologies Used

- **Flutter**: Cross-platform UI framework
- **Provider**: State management
- **SQLite**: Local data persistence
- **FL Chart**: Data visualization
- **Material Design 3**: Modern UI components

## Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Flutter team for the amazing framework
- Material Design for UI guidelines
- All contributors and testers
