# BizLedger

BizLedger is a mobile-first bookkeeping and operations app built with Flutter for small businesses (campus vendors, mini-marts, salons, cafeterias, and similar operators). It helps owners keep daily records in one place so they can make better decisions faster.

## Overview

BizLedger currently focuses on three core operational workflows:

- **Product and inventory management** — track products, stock quantities, and low-stock status.
- **Sales recording** — capture transactions and monitor daily totals.
- **Expense tracking** — log business spending and monitor daily outflow.

The app uses a **local-first data approach** with Isar for on-device persistence, and Riverpod for scalable state management.

## Key Features

- Clean dashboard-style navigation with a shared app drawer.
- Product list with stock indicators (including low/out-of-stock visual cues).
- Sales view with:
  - "Today’s Sales" summary card.
  - Recent transactions list.
  - New sale flow.
- Expenses view with:
  - "Today’s Expenses" summary card.
  - Recent expenses list.
  - Add expense flow.
- Reusable theming and design system for consistent UX.

## Tech Stack

- **Framework:** Flutter (Dart)
- **State management:** flutter_riverpod
- **Local database:** Isar + isar_flutter_libs
- **Utility packages:** intl, uuid, path_provider, google_fonts
- **Backend readiness:** supabase_flutter dependency included for future remote sync/auth workflows

## Project Structure

```text
lib/
├── core/
│   └── theme/                 # App-wide colors, text styles, theme definitions
├── data/
│   ├── local/                 # Isar database service
│   ├── models/                # Product, Sale, Expense models (+ generated files)
│   └── repositories/          # Data access per feature
├── features/
│   ├── products/              # Product UI + providers
│   ├── sales/                 # Sales UI + providers
│   └── expenses/              # Expense UI + providers
├── shared/
│   └── widgets/               # Shared UI components (e.g., app drawer)
└── main.dart                  # App entry point
```

## Getting Started

### Prerequisites

- Flutter SDK (compatible with the project’s Dart/Flutter constraints in `pubspec.yaml`)
- A configured Flutter device/emulator (Android, iOS, macOS, Linux, Windows, or Web)

### Installation

1. Clone the repository:

   ```bash
   git clone <your-repo-url>
   cd BizLedger
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Generate Isar model adapters (if needed after model changes):

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Run the app:

   ```bash
   flutter run
   ```

## Development Commands

```bash
# Static analysis
flutter analyze

# Unit/widget tests
flutter test

# Re-generate code after model updates
dart run build_runner build --delete-conflicting-outputs
```

## Current Status

BizLedger is under active development. Current implementation emphasizes core record-keeping (products, sales, expenses), while modules such as dashboard analytics, debts, and reports are scaffolded in navigation and planned for future releases.

## Contributing

Contributions are welcome. For meaningful changes, please:

1. Open an issue describing the problem or enhancement.
2. Create a feature branch.
3. Add tests/validation where applicable.
4. Open a pull request with a clear summary of impact.

## License

No license file is currently included in this repository. Add a `LICENSE` file (for example MIT, Apache-2.0, or proprietary terms) before production distribution.
