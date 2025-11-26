Architecture Documentation
1. Overview

    Ứng dụng sử dụng mô hình Provider State Management kết hợp với:
        Service Layer (SharedPreferences)
        Utility Layer (Expression Parser)
        UI Layer (Screens & Widgets)

2. Component Diagram
   Provider Layer  <----->  Service Layer
   │                         │
   ▼                         ▼
   Utility Layer  <----->  UI Layer

3. Providers

    calculator_provider.dart
        Chịu trách nhiệm:
            Quản lý biểu thức
            Tính toán scientific
            Tính toán programmer
            Memory registers
            History persistence

    theme_provider.dart
        Lưu/trả theme
        Lưu vào SharedPreferences

4. Services
   
    storage_service.dart
        Gọi SharedPreferences
        Lưu các dữ liệu:
            History
            Theme mode
            Precision
            Angle mode

5. Utilities

    expression_parser.dart
         Parse expression string
         Implicit multiplication
         Constant mapping (π, e)
         DEG/RAD conversion

6. Screens

    CalculatorScreen → giao diện chính
    SettingsScreen → tuỳ chỉnh
    HistoryScreen → lịch sử