import 'package:flutter/material.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HeightInputPage(),
    );
  }
}

class HeightInputPage extends StatefulWidget {
  const HeightInputPage({super.key});

  @override
  _HeightInputPageState createState() => _HeightInputPageState();
}

class _HeightInputPageState extends State<HeightInputPage> {
  double _height = 6.5; // Default height in feet (6ft 6in)
  bool isFeet = true; // Toggle between feet and cm
  double _scalePosition = 150.0; // Scale position (0 to 300)

  @override
  void initState() {
    super.initState();
    // Set initial scale position based on default height (6.5ft)
    _scalePosition = heightToScalePosition(_height);
  }

  // Convert height to scale position (0 to 300 maps to 4ft to 8ft)
  double heightToScalePosition(double height) {
    const double minHeight = 4.0;
    const double maxHeight = 8.0;
    const double minPosition = 0.0;
    const double maxPosition = 300.0;
    // Normalize height to scale position
    return minPosition +
        (maxPosition - minPosition) * (1 - (height - minHeight) / (maxHeight - minHeight));
  }

  // Convert scale position to height
  double scalePositionToHeight(double scalePosition) {
    const double minHeight = 4.0;
    const double maxHeight = 8.0;
    const double minPosition = 0.0;
    const double maxPosition = 300.0;
    // Normalize scale position to height
    double scaleRatio = (maxPosition - scalePosition) / (maxPosition - minPosition);
    return minHeight + (maxHeight - minHeight) * scaleRatio;
  }

  // Format height for display
  String getHeight() {
    if (isFeet) {
      int feet = _height.floor();
      int inches = ((_height - feet) * 9).round();
      return '$feet ft $inches in';
    } else {
      // Convert to cm (1 ft = 30.48 cm)
      double cm = _height * 30.48;
      return '${cm.toStringAsFixed(0)} cm';
    }
  }

  // Update height based on scale position
  void updateHeight(double scalePosition) {
    setState(() {
      _scalePosition = scalePosition.clamp(0.0, 300.0);
      _height = scalePositionToHeight(_scalePosition);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Height Input'),
        actions: [
          ToggleButtons(
            constraints: const BoxConstraints(minWidth: 60, minHeight: 36),
            children: const [Text('cm'), Text('ft')],
            isSelected: [!isFeet, isFeet],
            onPressed: (index) {
              setState(() {
                isFeet = index == 1;
              });
            },
            color: Colors.white,
            selectedColor: Colors.black,
            fillColor: Colors.white,
            borderColor: Colors.white,
            selectedBorderColor: Colors.white,
            borderWidth: 1.5,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              getHeight(),
              style: const TextStyle(color: Colors.white, fontSize: 36),
            ),
            const SizedBox(height: 30),
            GestureDetector(
              onVerticalDragUpdate: (details) {
                double newScalePosition = _scalePosition + details.primaryDelta!;
                updateHeight(newScalePosition);
              },
              child: Container(
                width: 60,
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Stack(
                  children: [
                    // Scale lines
                    Positioned.fill(
                      child: CustomPaint(
                        painter: ScalePainter(isFeet: isFeet),
                      ),
                    ),
                    // Slider indicator
                    Positioned(
                      top: _scalePosition,
                      left: 0,
                      child: Container(
                        width: 60,
                        height: 6,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScalePainter extends CustomPainter {
  final bool isFeet;

  ScalePainter({required this.isFeet});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;

    const double minHeight = 4.0;
    const double maxHeight = 8.0;
    const int majorTicks = 5; // 4ft, 5ft, 6ft, 7ft, 8ft
    const int minorTicksPerMajor = 9; // 9 minor ticks between each foot (0.1ft increments)
    const int totalTicks = (majorTicks - 1) * minorTicksPerMajor; // 4ft to 8ft -> 9 ticks each for 5ft, 6ft, etc.

    double tickSpacing = size.height / (majorTicks - 1); // Space between major ticks
    double minorTickSpacing = tickSpacing / minorTicksPerMajor; // Space between minor ticks

    // Draw ticks
    for (int i = 0; i < totalTicks; i++) {
      double yPosition = (i * minorTickSpacing);
      bool isHalfTick = (i % minorTicksPerMajor == minorTicksPerMajor ~/ 2); // Identify .5ft ticks
      bool isMajorTick = i % minorTicksPerMajor == 0; // Identify major ticks

      // If it's a .5ft increment, make the tick line longer than normal, but not as long as major ticks
      double tickLength = isMajorTick
          ? size.width * 0.6
          : isHalfTick
          ? size.width * 0.4 // .5ft tick
          : size.width * 0.3; // Regular minor tick

      canvas.drawLine(
        Offset(0, yPosition),
        Offset(tickLength, yPosition),
        paint,
      );
    }

    // Draw labels
    TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < majorTicks; i++) {
      double yPosition = i * tickSpacing;
      double heightValue = maxHeight - (i * (maxHeight - minHeight) / (majorTicks - 1));

      String label;
      if (isFeet) {
        int feet = heightValue.floor();
        int inches = ((heightValue - feet) * 12).round();
        label = '$feet\'${inches == 0 ? '' : '$inches"'}';
      } else {
        double cm = heightValue * 30.48;
        label = '${cm.toStringAsFixed(0)}';
      }

      textPainter.text = TextSpan(
        text: label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      );
      textPainter.layout();
      double xPosition = size.width * 0.80;
      double yOffset = yPosition - textPainter.height / 2;
      textPainter.paint(canvas, Offset(xPosition, yOffset));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
