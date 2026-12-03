# Court Record Management System

An Android Flutter starter using Model–View–Controller (MVC). The home screen
lets you search fictional court cases by case number or title. Sample records
are defined in `main.dart` and held in memory.

| Layer | Responsibility |
| --- | --- |
| [Model](lib/models/court_case.dart) | Defines the court case data. |
| [View](lib/views/case_list_view.dart) | Renders the search field and case list and forwards search input. |
| [Controller](lib/controllers/case_list_controller.dart) | Filters cases and notifies the view when the search changes. |

`lib/main.dart` starts the app, wires the layers together, and owns the controller
lifecycle.

With an Android emulator or device connected, run from the project root:

```sh
php artisan serve --host=127.0.0.1 --port=8000
flutter pub get
flutter run
```
