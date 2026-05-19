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

  @override
  void initState() {
    super.initState();
    if (widget.taskType == 'shake') _startShakeDetection();
    if (widget.taskType == 'qr') {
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
        if (_shakeCount >= _requiredShakes) _goToPuzzle();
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
        _message = '✅ QR Scanned!';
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
        backgroundColor: Color(0xFFF8F9FF),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Header
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Color(0xFFFF6B6B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Color(0xFFFF6B6B).withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.alarm, color: Color(0xFFFF6B6B), size: 20),
                      SizedBox(width: 8),
                      Text('Alarm Ringing!',
                        style: TextStyle(
                          color: Color(0xFFFF6B6B),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        )),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Text('Step 1: Complete the Task',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  )),
                SizedBox(height: 40),

                // SHAKE TASK
                if (widget.taskType == 'shake') ...[
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Color(0xFF6C63FF).withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Color(0xFF6C63FF).withOpacity(0.3),
                        width: 2),
                    ),
                    child: Icon(Icons.vibration,
                      size: 60, color: Color(0xFF6C63FF)),
                  ),
                  SizedBox(height: 24),
                  Text('Shake your phone $_requiredShakes times!',
                    style: TextStyle(
                      color: Color(0xFF1A1A2E),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: _shakeCount / _requiredShakes,
                      backgroundColor: Colors.grey.shade200,
                      color: Color(0xFF6C63FF),
                      minHeight: 12,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    _message.isEmpty ? '0 / $_requiredShakes' : _message,
                    style: TextStyle(
                      color: Color(0xFF6C63FF),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    )),

                // TYPE TASK
                ] else if (widget.taskType == 'type') ...[
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Color(0xFF00BFA5).withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Color(0xFF00BFA5).withOpacity(0.3),
                        width: 2),
                    ),
                    child: Icon(Icons.keyboard,
                      size: 60, color: Color(0xFF00BFA5)),
                  ),
                  SizedBox(height: 24),
                  Text('Type the following phrase:',
                    style: TextStyle(color: Colors.grey, fontSize: 15)),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color(0xFF00BFA5).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Color(0xFF00BFA5).withOpacity(0.3)),
                    ),
                    child: Text('"$_requiredText"',
                      style: TextStyle(
                        color: Color(0xFF00BFA5),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      )),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: _textController,
                    style: TextStyle(
                      color: Color(0xFF1A1A2E),
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Type here...',
                      hintStyle: TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: Color(0xFF00BFA5), width: 2),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF00BFA5), Color(0xFF1DE9B6)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF00BFA5).withOpacity(0.4),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        minimumSize: Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _checkTyping,
                      child: Text('Submit ✅',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        )),
                    ),
                  ),
                  if (_message.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(_message,
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        )),
                    ),

                // QR TASK
                ] else if (widget.taskType == 'qr') ...[
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Color(0xFFFF6B6B).withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Color(0xFFFF6B6B).withOpacity(0.3),
                        width: 2),
                    ),
                    child: Icon(Icons.qr_code_scanner,
                      size: 60, color: Color(0xFFFF6B6B)),
                  ),
                  SizedBox(height: 16),
                  Text('Scan any QR Code!',
                    style: TextStyle(
                      color: Color(0xFF1A1A2E),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    )),
                  SizedBox(height: 4),
                  Text('Get up and find a QR code to scan 📱',
                    style: TextStyle(color: Colors.grey, fontSize: 13)),
                  SizedBox(height: 20),
                  if (!_qrScanned)
                    Container(
                      height: 260,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Color(0xFFFF6B6B), width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFFFF6B6B).withOpacity(0.2),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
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
                      height: 260,
                      decoration: BoxDecoration(
                        color: Color(0xFF69F0AE).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Color(0xFF69F0AE), width: 3),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle,
                              color: Color(0xFF00BFA5), size: 80),
                            SizedBox(height: 12),
                            Text('QR Scanned!',
                              style: TextStyle(
                                color: Color(0xFF00BFA5),
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              )),
                          ],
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