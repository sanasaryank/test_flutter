# Техническая документация - Навигация с Bottom Sheet и Popup

## Архитектура решения

### Проблема
В Flutter Web при открытии модальных окон (Bottom Sheet, Dialog) кнопка "Назад" браузера по умолчанию закрывает всё приложение, а не модальное окно.

### Решение
Использование невидимых записей в Navigator для перехвата кнопки "Назад".

## Схема работы навигационного стека

### Сценарий 1: Только Bottom Sheet открыт

```
Состояние навигации:
[MainPage] -> [InvisibleRoute для BottomSheet]

Действия при нажатии "Назад":
1. Navigator.pop() убирает InvisibleRoute
2. Это триггерит .then() колбэк
3. Колбэк закрывает ModalBottomSheet
4. MainPage остается активной
```

### Сценарий 2: Bottom Sheet + Popup открыты

```
Состояние навигации:
[MainPage] -> [InvisibleRoute для BottomSheet] -> [InvisibleRoute для Popup]

Действия при нажатии "Назад":
1. Navigator.pop() убирает InvisibleRoute для Popup
2. Это триггерит .then() колбэк для Popup
3. Колбэк закрывает Dialog (Popup)
4. Колбэк также вызывает Navigator.pop() для BottomSheet route
5. Это триггерит .then() колбэк для BottomSheet
6. Колбэк закрывает ModalBottomSheet
7. MainPage остается активной
```

## Ключевые компоненты

### 1. PageRouteBuilder для невидимых маршрутов

```dart
Navigator.of(context).push(
  PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => const SizedBox.shrink(),
    opaque: false,                    // Не блокирует вид ниже
    barrierDismissible: false,        // Нельзя закрыть кликом вне
    transitionDuration: Duration.zero, // Без анимации
  ),
)
```

- `SizedBox.shrink()` - минимальный невидимый виджет
- `opaque: false` - позволяет видеть содержимое под маршрутом
- `transitionDuration: Duration.zero` - мгновенная "навигация"

### 2. WillPopScope для блокировки стандартного поведения

```dart
WillPopScope(
  onWillPop: () async => false,  // Блокируем прямое закрытие
  child: AlertDialog(...)
)
```

Предотвращает закрытие модальных окон при клике на backdrop или по escape.

### 3. Флаги состояния

```dart
bool _isBottomSheetOpen = false;
bool _isPopupOpen = false;
```

Отслеживают, какие окна открыты, чтобы правильно обрабатывать закрытие.

## Последовательность событий

### Открытие Bottom Sheet

1. Проверка `if (_isBottomSheetOpen) return` - предотвращает дублирование
2. Установка флага `_isBottomSheetOpen = true`
3. Создание невидимого маршрута `Navigator.push(PageRouteBuilder(...))`
4. Показ `showModalBottomSheet(...)`
5. При закрытии (через .then() или .whenComplete()) сброс флагов

### Открытие Popup

1. Проверка `if (_isPopupOpen) return`
2. Установка флага `_isPopupOpen = true`
3. Создание невидимого маршрута для Popup
4. Показ `showDialog(...)`
5. В .then() колбэке дополнительно вызывается закрытие Bottom Sheet

### Закрытие по кнопке "Назад"

**Для Bottom Sheet без Popup:**
```
Нажатие "Назад"
  ↓
Navigator.pop() (автоматически)
  ↓
.then() колбэк InvisibleRoute
  ↓
Navigator.of(context, rootNavigator: true).pop()  // Закрывает ModalBottomSheet
  ↓
setState(() { _isBottomSheetOpen = false; })
```

**Для Popup + Bottom Sheet:**
```
Нажатие "Назад"
  ↓
Navigator.pop() (автоматически - убирает Popup route)
  ↓
.then() колбэк Popup InvisibleRoute
  ↓
Navigator.of(context, rootNavigator: true).pop()  // Закрывает Dialog
  ↓
Navigator.of(context).pop()  // Убирает BottomSheet route
  ↓
.then() колбэк BottomSheet InvisibleRoute
  ↓
Navigator.of(context, rootNavigator: true).pop()  // Закрывает ModalBottomSheet
  ↓
setState - сброс обоих флагов
```

## Важные замечания

1. **rootNavigator: true** используется при закрытии модальных окон, чтобы гарантировать, что мы закрываем именно модальное окно, а не обычный маршрут.

2. **Контексты:** Используются разные контексты (sheetContext, dialogContext) для правильного закрытия вложенных окон.

3. **Очистка состояния:** Флаги сбрасываются как в .then() так и в .whenComplete() для надежности.

4. **Предотвращение дублирования:** Проверки `if (_isBottomSheetOpen)` и `if (_isPopupOpen)` предотвращают открытие нескольких экземпляров.

## Альтернативные подходы

### 1. Использование named routes
Можно было бы использовать именованные маршруты, но это добавляет сложности для модальных окон.

### 2. Плагины для навигации
Существуют пакеты типа `go_router`, но для этой задачи они избыточны.

### 3. JavaScript interop
Можно напрямую работать с History API браузера, но это менее портируемо.

## Тестирование

### Ручное тестирование
1. Открыть приложение в Chrome
2. Открыть Bottom Sheet
3. Нажать Alt+Left (или кнопку "Назад" браузера)
4. Проверить, что Bottom Sheet закрылся, а страница осталась

### На мобильном устройстве
1. Собрать и развернуть приложение
2. Открыть на Android/iOS в браузере
3. Использовать аппаратную кнопку "Назад"
4. Проверить поведение

## Ограничения

1. Работает только в web (для мобильных приложений нужен другой подход)
2. Не сохраняет состояние при обновлении страницы
3. Не работает с deep linking из коробки
