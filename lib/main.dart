import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Main application entry point
/// Initializes the Temperature Converter App with Material Design theme
void main() {
  runApp(const TemperatureConverterApp());
}

/// Root application widget that sets up the app theme and navigation
/// Uses Material Design 3 for modern UI components and theming
class TemperatureConverterApp extends StatelessWidget {
  const TemperatureConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Temperature Converter',
      debugShowCheckedModeBanner: false, // Remove debug banner for cleaner look
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        // Custom theme for enhanced visual appeal
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        cardTheme: CardTheme(
          elevation: 6,
          shadowColor: Colors.blue.withOpacity(0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const TemperatureConverterScreen(),
    );
  }
}

/// Main screen widget that handles temperature conversion functionality
/// Implements StatefulWidget to manage conversion state, user input, and history
class TemperatureConverterScreen extends StatefulWidget {
  const TemperatureConverterScreen({super.key});

  @override
  State<TemperatureConverterScreen> createState() =>
      _TemperatureConverterScreenState();
}

/// State class for the temperature converter screen
/// Manages conversion logic, UI state, input validation, and conversion history
class _TemperatureConverterScreenState
    extends State<TemperatureConverterScreen>
    with TickerProviderStateMixin {

  // Controllers and state variables
  final TextEditingController _temperatureController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _conversionType = 'F to C'; // Default conversion type - ensures one is always selected
  double? _result; // Stores the calculated conversion result
  List<String> _history = []; // Maintains conversion history
  bool _isCalculating = false; // Loading state for conversion button

  // Animation controllers for enhanced UI feedback
  late AnimationController _resultAnimationController;
  late AnimationController _buttonAnimationController;
  late Animation<double> _resultScaleAnimation;
  late Animation<double> _buttonScaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  /// Initialize animation controllers for smooth UI transitions
  /// Creates scale animations for result display and button press feedback
  void _initializeAnimations() {
    _resultAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _resultScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _resultAnimationController,
      curve: Curves.elasticOut,
    ));

    _buttonScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _buttonAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  /// Core temperature conversion logic with comprehensive input validation
  /// Implements the specified formulas: °F = °C x 9/5 + 32 and °C = (°F - 32) x 5/9
  /// Provides user feedback through animations and error handling
  void _convertTemperature() async {
    // Validate form input using Flutter's built-in validation
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Button press animation for tactile feedback
    _buttonAnimationController.forward().then((_) {
      _buttonAnimationController.reverse();
    });

    setState(() {
      _isCalculating = true;
    });

    // Simulate brief calculation delay for better UX
    await Future.delayed(const Duration(milliseconds: 300));

    final String inputText = _temperatureController.text.trim();
    final double inputTemp = double.parse(inputText);

    double convertedTemp;
    String historyEntry;
    String conversionDescription;

    if (_conversionType == 'F to C') {
      // Fahrenheit to Celsius conversion: °C = (°F - 32) x 5/9
      convertedTemp = (inputTemp - 32) * 5 / 9;
      historyEntry = 'F to C: ${inputTemp.toStringAsFixed(1)} => ${convertedTemp.toStringAsFixed(2)}';
      conversionDescription = 'Fahrenheit to Celsius';
    } else {
      // Celsius to Fahrenheit conversion: °F = °C x 9/5 + 32
      convertedTemp = inputTemp * 9 / 5 + 32;
      historyEntry = 'C to F: ${inputTemp.toStringAsFixed(1)} => ${convertedTemp.toStringAsFixed(2)}';
      conversionDescription = 'Celsius to Fahrenheit';
    }

    setState(() {
      _result = convertedTemp;
      _history.insert(0, historyEntry); // Add to beginning for recent-first display
      _isCalculating = false;
    });

    // Trigger result animation for visual feedback
    _resultAnimationController.reset();
    _resultAnimationController.forward();

    // Haptic feedback for enhanced mobile experience
    HapticFeedback.lightImpact();

    // Show success snackbar with conversion details
    _showSuccessSnackBar(conversionDescription, convertedTemp);
  }

  /// Display success message with conversion result
  /// Provides immediate feedback to user about successful conversion
  void _showSuccessSnackBar(String conversionType, double result) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$conversionType: ${result.toStringAsFixed(2)}°${_conversionType == 'F to C' ? 'C' : 'F'}',
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  /// Input validation function for temperature values
  /// Ensures valid numeric input and provides clear error messages
  String? _validateTemperature(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a temperature value';
    }

    final double? temp = double.tryParse(value.trim());
    if (temp == null) {
      return 'Please enter a valid number';
    }

    // Additional validation for extreme temperatures
    if (_conversionType == 'F to C' && temp < -459.67) {
      return 'Temperature cannot be below absolute zero (-459.67°F)';
    } else if (_conversionType == 'C to F' && temp < -273.15) {
      return 'Temperature cannot be below absolute zero (-273.15°C)';
    }

    return null;
  }

  /// Clear conversion history with user confirmation
  /// Implements proper user experience patterns for destructive actions
  void _clearHistory() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear History'),
          content: const Text('Are you sure you want to clear all conversion history?'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _history.clear();
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('History cleared successfully'),
                    backgroundColor: Colors.orange,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );
  }

  /// Reset current conversion and clear input
  /// Provides quick way to start fresh conversion
  void _resetConversion() {
    setState(() {
      _temperatureController.clear();
      _result = null;
    });
    _resultAnimationController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Temperature Converter',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 2,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _resetConversion,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset conversion',
          ),
        ],
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          // Responsive design: different layouts for portrait and landscape
          if (orientation == Orientation.landscape) {
            return _buildLandscapeLayout();
          } else {
            return _buildPortraitLayout();
          }
        },
      ),
    );
  }

  /// Portrait orientation layout - vertical stacking of components
  /// Optimized for mobile phone usage in portrait mode
  Widget _buildPortraitLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildConverterCard(),
          const SizedBox(height: 20),
          _buildHistoryCard(),
        ],
      ),
    );
  }

  /// Landscape orientation layout - horizontal arrangement
  /// Maximizes screen real estate when device is rotated
  Widget _buildLandscapeLayout() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: _buildConverterCard(),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 1,
            child: _buildHistoryCard(),
          ),
        ],
      ),
    );
  }

  /// Main conversion interface card
  /// Contains conversion type selection, input field, convert button, and result display
  Widget _buildConverterCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with icon and title
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.thermostat,
                    size: 28,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Temperature Conversion',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Conversion type selection with enhanced styling
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Conversion Type:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('°F to °C'),
                            subtitle: const Text('Fahrenheit to Celsius'),
                            value: 'F to C',
                            groupValue: _conversionType,
                            onChanged: (String? value) {
                              setState(() {
                                _conversionType = value!;
                                _result = null;
                              });
                            },
                            activeColor: Theme.of(context).primaryColor,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('°C to °F'),
                            subtitle: const Text('Celsius to Fahrenheit'),
                            value: 'C to F',
                            groupValue: _conversionType,
                            onChanged: (String? value) {
                              setState(() {
                                _conversionType = value!;
                                _result = null;
                              });
                            },
                            activeColor: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Enhanced temperature input field with validation
              TextFormField(
                controller: _temperatureController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                validator: _validateTemperature,
                decoration: InputDecoration(
                  labelText: 'Enter temperature',
                  hintText: _conversionType == 'F to C'
                      ? 'e.g., 32.0'
                      : 'e.g., 0.0',
                  prefixIcon: Icon(
                    Icons.thermostat_outlined,
                    color: Theme.of(context).primaryColor,
                  ),
                  suffixText: _conversionType == 'F to C' ? '°F' : '°C',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Theme.of(context).primaryColor,
                      width: 2,
                    ),
                  ),
                ),
                onChanged: (value) {
                  // Clear result when input changes
                  if (_result != null) {
                    setState(() {
                      _result = null;
                    });
                  }
                },
              ),

              const SizedBox(height: 24),

              // Enhanced convert button with animation and loading state
              ScaleTransition(
                scale: _buttonScaleAnimation,
                child: ElevatedButton.icon(
                  onPressed: _isCalculating ? null : _convertTemperature,
                  icon: _isCalculating
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.calculate),
                  label: Text(
                    _isCalculating ? 'Converting...' : 'Convert Temperature',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Animated result display
              if (_result != null)
                ScaleTransition(
                  scale: _resultScaleAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).primaryColor.withOpacity(0.1),
                          Theme.of(context).primaryColor.withOpacity(0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Theme.of(context).primaryColor,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Conversion Result:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_result!.toStringAsFixed(2)}°${_conversionType == 'F to C' ? 'C' : 'F'}',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Conversion history display card
  /// Shows all past conversions with management options
  Widget _buildHistoryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // History header with management options
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.history,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Conversion History',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (_history.isNotEmpty)
                  Row(
                    children: [
                      Text(
                        '${_history.length} items',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _clearHistory,
                        icon: const Icon(Icons.clear_all),
                        tooltip: 'Clear all history',
                        iconSize: 20,
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // History content area
            if (_history.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.history_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No conversions yet',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Start converting temperatures to see your history here',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: MediaQuery.of(context).orientation == Orientation.landscape
                    ? MediaQuery.of(context).size.height - 240
                    : 350,
                child: ListView.builder(
                  itemCount: _history.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        elevation: 2,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          title: Text(
                            _history[index],
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Proper cleanup of controllers and animations
    _temperatureController.dispose();
    _resultAnimationController.dispose();
    _buttonAnimationController.dispose();
    super.dispose();
  }
}