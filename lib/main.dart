import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Bottom Sheet Navigation',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  bool _isBottomSheetOpen = false;
  bool _isPopupOpen = false;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  void _showBottomSheet() {
    if (_isBottomSheetOpen) return;

    setState(() {
      _isBottomSheetOpen = true;
    });

    // Add a navigation entry for the bottom sheet
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const SizedBox.shrink(),
        opaque: false,
        barrierDismissible: false,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    ).then((_) {
      // When the navigation entry is popped, close the bottom sheet
      if (_isBottomSheetOpen) {
        Navigator.of(context, rootNavigator: true).pop();
        setState(() {
          _isBottomSheetOpen = false;
          _isPopupOpen = false;
        });
      }
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return WillPopScope(
          onWillPop: () async {
            // Prevent the modal from being dismissed directly
            return false;
          },
          child: Container(
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Bottom Sheet',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Это Bottom Sheet. Нажмите кнопку "Назад" в браузере или на телефоне, чтобы закрыть его.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () => _showPopup(sheetContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  child: const Text(
                    'Открыть Popup',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Когда popup открыт, нажатие кнопки "Назад" закроет оба окна.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      setState(() {
        _isBottomSheetOpen = false;
        _isPopupOpen = false;
      });
    });
  }

  void _showPopup(BuildContext bottomSheetContext) {
    if (_isPopupOpen) return;

    setState(() {
      _isPopupOpen = true;
    });

    // Add a navigation entry for the popup
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const SizedBox.shrink(),
        opaque: false,
        barrierDismissible: false,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    ).then((_) {
      // When the navigation entry is popped, close the popup and bottom sheet
      if (_isPopupOpen) {
        Navigator.of(context, rootNavigator: true).pop(); // Close dialog
        setState(() {
          _isPopupOpen = false;
        });
      }
      // Also close the bottom sheet by popping its navigation entry
      if (_isBottomSheetOpen) {
        Navigator.of(context).pop(); // This will trigger bottom sheet closure
      }
    });

    showDialog(
      context: bottomSheetContext,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return WillPopScope(
          onWillPop: () async {
            // Prevent the dialog from being dismissed directly
            return false;
          },
          child: AlertDialog(
            title: const Text('Popup'),
            content: const Text(
              'Это popup поверх Bottom Sheet. Нажмите кнопку "Назад", чтобы закрыть popup и bottom sheet.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  // Manually close the popup
                  Navigator.of(dialogContext, rootNavigator: true).pop();
                  // Pop the navigation entry
                  Navigator.of(context).pop();
                  setState(() {
                    _isPopupOpen = false;
                  });
                },
                child: const Text('Закрыть вручную'),
              ),
            ],
          ),
        );
      },
    ).then((_) {
      setState(() {
        _isPopupOpen = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Flutter Bottom Sheet Demo'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Вы нажали кнопку столько раз:',
              style: TextStyle(fontSize: 18),
            ),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 40),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                'Используйте кнопки внизу экрана для открытия Bottom Sheet',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 20),
            if (_isBottomSheetOpen)
              const Text(
                '✓ Bottom Sheet открыт',
                style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
              ),
            if (_isPopupOpen)
              const Text(
                '✓ Popup открыт',
                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.menu),
              iconSize: 30,
              onPressed: _showBottomSheet,
              tooltip: 'Открыть меню',
            ),
            const SizedBox(width: 48), // Space for FAB
            IconButton(
              icon: const Icon(Icons.settings),
              iconSize: 30,
              onPressed: _showBottomSheet,
              tooltip: 'Открыть настройки',
            ),
          ],
        ),
      ),
    );
  }
}
