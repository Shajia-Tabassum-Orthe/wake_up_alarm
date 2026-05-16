import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'puzzle_screen.dart';

class TaskScreen extends StatefulWidget {
  final int alarmId;
  final String taskType;
  final String difficulty;
  TaskScreen({
    required this.alarmId,
    required this.taskType,
    this.difficulty = 'medium',
  });

  @override
  _TaskScreenState createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  bool _taskDone = false;
  String _message = '';
  int _shakeCount = 0;
  final int _requiredShakes = 10;
  final TextEditingController _textController = TextEditingController();
  final String _requiredText = 'I am awake';
  double _lastX = 0, _lastY = 0, _lastZ = 0;
  MobileScannerController? _scannerController;
  bool _qrScanned = false;

  // এই QR code টা যেকোনো QR হলেই কাজ করবে
  // User যেকোনো QR scan করলেই task complete হবে
  @override
  void initState() {
    super.initState();
    if (widget.taskType == 'shake') {
      _startShakeDetection();
    } else if (widget.taskType == 'qr') {
      _scannerController = MobileScannerController();
    }
  }

  void _startShakeDetection() {
    accelerometerEventStream().listen((event) {
      double deltaX = (event.x - _lastX).abs();
      double deltaY = (event.y - _lastY).abs();
      double deltaZ = (event.z - _lastZ).abs();

      if (deltaX + deltaY + deltaZ > 15) {
        setState(() {
          _shakeCount++;
          _message = '$_shakeCount / $_requiredShakes shakes done';
        });
        if (_shakeCount >= _requiredShakes) {
          _goToPuzzle();
        }
      }

      _lastX = event.x;
      _lastY = event.y;
      _lastZ = event.z;
    });
  }

  void _checkTyping() {
    if (_textController.text.trim() == _requiredText) {
      _goToPuzzle();
    } else {
      setState(() => _message = '❌ Type it correctly!');
    }
  }

  void _onQRDetected(BarcodeCapture capture) {
    if (_qrScanned || _taskDone) return;
    final barcodes = capture.barcodes;
    if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
      setState(() {
        _qrScanned = true;
        _message = '✅ QR Scanned! Moving to puzzle...';
      });
      _scannerController?.stop();
      Future.delayed(Duration(milliseconds: 800), () => _goToPuzzle());
    }
  }

  void _goToPuzzle() {
    if (!_taskDone) {
      setState(() => _taskDone = true);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PuzzleScreen(
            alarmId: widget.alarmId,
            difficulty: widget.difficulty,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '⏰ Alarm Ringing!',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Step 1: Complete the Task',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                SizedBox(height: 30),

                // SHAKE TASK
                if (widget.taskType == 'shake') ...[
                  Icon(Icons.vibration, size: 80, color: Colors.deepPurple),
                  SizedBox(height: 20),
                  Text(
                    'Shake your phone $_requiredShakes times!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30),
                  LinearProgressIndicator(
                    value: _shakeCount / _requiredShakes,
                    backgroundColor: Colors.grey.shade800,
                    color: Colors.deepPurple,
                    minHeight: 15,
                  ),
                  SizedBox(height: 20),
                  Text(
                    _message.isEmpty ? '0 / $_requiredShakes' : _message,
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),

                // TYPE TASK
                ] else if (widget.taskType == 'type') ...[
                  Icon(Icons.keyboard, size: 80, color: Colors.deepPurple),
                  SizedBox(height: 20),
                  Text(
                    'Type the following phrase:',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  SizedBox(height: 10),
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '"$_requiredText"',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: _textController,
                    style: TextStyle(color: Colors.white, fontSize: 18),
                    decoration: InputDecoration(
                      hintText: 'Type here...',
                      hintStyle: TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey.shade900,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize: Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: _checkTyping,
                    child: Text(
                      'Submit ✅',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                  if (_message.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 15),
                      child: Text(
                        _message,
                        style: TextStyle(color: Colors.red, fontSize: 16),
                      ),
                    ),

                // QR SCAN TASK
                ] else if (widget.taskType == 'qr') ...[
                  Icon(Icons.qr_code_scanner, size: 60, color: Colors.deepPurple),
                  SizedBox(height: 10),
                  Text(
                    'Scan any QR Code to continue!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Get up and find a QR code to scan 📱',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  if (!_qrScanned)
                    Container(
                      height: 280,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.deepPurple, width: 3),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: MobileScanner(
                          controller: _scannerController,
                          onDetect: _onQRDetected,
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 280,
                      decoration: BoxDecoration(
                        color: Colors.green.shade900,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.green, width: 3),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle, color: Colors.green, size: 80),
                            SizedBox(height: 10),
                            Text('QR Scanned!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              )),
                          ],
                        ),
                      ),
                    ),
                  if (_message.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 15),
                      child: Text(
                        _message,
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }
}