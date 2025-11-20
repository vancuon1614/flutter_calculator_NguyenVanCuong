import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 2 Calculator',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF2D3142), // Màu nền Primary
        primarySwatch: Colors.blue,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // --- KHAI BÁO BIẾN ---
  String _display = '0';
  String _equation = '';
  double _num1 = 0;
  double _num2 = 0;
  String _operation = '';

  // --- MÀU SẮC ---
  final Color _primaryColor = const Color(0xFF2D3142);
  final Color _secondaryColor = const Color(0xFF4F5D75);
  final Color _accentColor = const Color(0xFFEF8354);

  // --- XỬ LÝ LOGIC ---
  void buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == "C") {
        _display = "0";
        _equation = "";
        _num1 = 0;
        _num2 = 0;
        _operation = "";
      } else if (buttonText == "CE") {
        if (_display.isNotEmpty && _display != "0") {
          _display = _display.substring(0, _display.length - 1);
          if (_display.isEmpty) _display = "0";
        }
      }
      // --- BỔ SUNG LOGIC ± (Yêu cầu Lab mục 58) ---
      else if (buttonText == "±") {
        if (_display != "0" && _display != "Error") {
          if (_display.startsWith("-")) {
            _display = _display.substring(1); // Xóa dấu trừ
          } else {
            _display = "-" + _display; // Thêm dấu trừ
          }
        }
      }
      // --- BỔ SUNG LOGIC % (Yêu cầu Lab mục 59) ---
      else if (buttonText == "%") {
        if (_display != "0" && _display != "Error") {
          double number = double.parse(_display);
          _display = (number / 100).toString();
          // Xóa đuôi .0 cho đẹp
          if (_display.endsWith(".0")) {
            _display = _display.substring(0, _display.length - 2);
          }
        }
      }
      // --- CÁC PHÉP TÍNH CƠ BẢN ---
      // --- SỬA LẠI LOGIC TÍNH TOÁN LIÊN TIẾP (CHAIN OPERATIONS) ---
      else if (buttonText == "+" || buttonText == "-" || buttonText == "x" || buttonText == "÷") {
        // Nếu đã có phép tính chờ sẵn (VD: đang có 5 + 3 mà bấm tiếp x)
        if (_operation.isNotEmpty) {
          // Thực hiện tính toán kết quả trung gian trước
          double val1 = _num1;
          double val2 = double.parse(_display);
          double result = 0;

          if (_operation == "+") result = val1 + val2;
          else if (_operation == "-") result = val1 - val2;
          else if (_operation == "x") result = val1 * val2;
          else if (_operation == "÷") {
            if (val2 == 0) {
              _display = "Error";
              _num1 = 0;
              _operation = "";
              return;
            }
            result = val1 / val2;
          }

          _num1 = result; // Lấy kết quả (8) làm số hạng đầu cho phép tính mới
        } else {
          // Nếu chưa có phép tính nào (lần đầu bấm)
          _num1 = double.parse(_display);
        }

        _operation = buttonText; // Lưu phép tính mới (x)
        _display = "0"; // Reset màn hình để nhập số tiếp theo

        // Cập nhật hiển thị phương trình cho đẹp (Xóa đuôi .0)
        String num1Text = _num1.toString();
        if (num1Text.endsWith(".0")) num1Text = num1Text.substring(0, num1Text.length - 2);
        _equation = "$num1Text $buttonText ";
      } else if (buttonText == "=") {
        _num2 = double.parse(_display);
        _equation += _display;

        if (_operation == "+") {
          _display = (_num1 + _num2).toString();
        } else if (_operation == "-") {
          _display = (_num1 - _num2).toString();
        } else if (_operation == "x") {
          _display = (_num1 * _num2).toString();
        } else if (_operation == "÷") {
          if (_num2 == 0) {
            _display = "Error"; // Xử lý chia cho 0 [cite: 62, 71]
          } else {
            _display = (_num1 / _num2).toString();
          }
        }

        // Xóa đuôi .0 (VD: 5.0 -> 5)
        if (_display.endsWith(".0")) {
          _display = _display.substring(0, _display.length - 2);
        }

        _operation = "";
      } else {
        // Nhập số
        if (_display == "0" || _display == "Error") {
          _display = buttonText;
        } else {
          // Chặn việc nhập 2 dấu chấm
          if (buttonText == "." && _display.contains(".")) return;
          _display = _display + buttonText;
        }
      }
    });
  }

  // --- WIDGET NÚT BẤM (ĐÃ SỬA ĐỔI) ---
  // Sử dụng Expanded để nút tự co giãn lấp đầy hàng ngang
  Widget buildButton(String buttonText, Color color, {Color textColor = Colors.white}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6.0), // Khoảng cách giữa các nút
        child: ElevatedButton(
          onPressed: () => buttonPressed(buttonText),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), // Bo góc 12px
            ),
            // Xóa padding cứng để nút tự căn giữa theo chiều cao mới
            padding: EdgeInsets.zero,
          ),
          child: FittedBox( // Tự thu nhỏ chữ nếu nút quá bé
            child: Text(
              buttonText,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea( // Đảm bảo không bị che bởi tai thỏ/camera
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: <Widget>[
              // --- PHẦN 1: MÀN HÌNH HIỂN THỊ (Chiếm 3 phần) ---
              Expanded(
                flex: 3,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _equation,
                        style: const TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 5),
                      FittedBox( // Tự thu nhỏ số nếu quá dài
                        child: Text(
                          _display,
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(color: Colors.grey),

              // --- PHẦN 2: BÀN PHÍM (Chiếm 7 phần) ---
              // Thay GridView bằng Column chứa các Row
              Expanded(
                flex: 7,
                child: Column(
                  children: [
                    // Hàng 1
                    Expanded(
                      child: Row(
                        children: [
                          buildButton("C", _secondaryColor, textColor: _accentColor),
                          buildButton("CE", _secondaryColor),
                          buildButton("%", _secondaryColor),
                          buildButton("÷", _accentColor),
                        ],
                      ),
                    ),
                    // Hàng 2
                    Expanded(
                      child: Row(
                        children: [
                          buildButton("7", _primaryColor),
                          buildButton("8", _primaryColor),
                          buildButton("9", _primaryColor),
                          buildButton("x", _accentColor),
                        ],
                      ),
                    ),
                    // Hàng 3
                    Expanded(
                      child: Row(
                        children: [
                          buildButton("4", _primaryColor),
                          buildButton("5", _primaryColor),
                          buildButton("6", _primaryColor),
                          buildButton("-", _accentColor),
                        ],
                      ),
                    ),
                    // Hàng 4
                    Expanded(
                      child: Row(
                        children: [
                          buildButton("1", _primaryColor),
                          buildButton("2", _primaryColor),
                          buildButton("3", _primaryColor),
                          buildButton("+", _accentColor),
                        ],
                      ),
                    ),
                    // Hàng 5
                    Expanded(
                      child: Row(
                        children: [
                          buildButton("±", _primaryColor),
                          buildButton("0", _primaryColor),
                          buildButton(".", _primaryColor),
                          buildButton("=", _accentColor),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}