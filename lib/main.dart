import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora Minimalista',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: CalculatorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  @override
  _CalculatorScreenState createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  bool isDarkTheme = true;
  String displayText = '0';
  String expression = '';
  Uint8List? backgroundImage;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            image: backgroundImage != null
                ? DecorationImage(
                    image: MemoryImage(backgroundImage!),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      (isDarkTheme ? Colors.black : Colors.white).withOpacity(
                        0.3,
                      ),
                      BlendMode.overlay,
                    ),
                  )
                : null,
            color: backgroundImage == null
                ? (isDarkTheme ? Color(0xFF1C1C1E) : Color(0xFFFDEDF5))
                : null,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundImage != null
                  ? (isDarkTheme
                        ? Colors.black.withOpacity(0.4)
                        : Colors.white.withOpacity(0.4))
                  : Colors.transparent,
            ),
            child: Column(
              children: [
                // Header con opciones
                _buildHeader(),

                // Display
                _buildDisplay(),

                // Botones de la calculadora
                _buildButtonGrid(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Botón de menú (hamburguesa)
          GestureDetector(
            onTap: () {
              _showOptionsMenu();
            },
            child: Container(
              padding: EdgeInsets.all(8),
              child: Icon(
                Icons.menu,
                color: isDarkTheme ? Colors.white : Colors.black,
                size: 28,
              ),
            ),
          ),

          // Botones de opciones en el centro-derecha
          Row(
            children: [
              // Botón de imagen
              GestureDetector(
                onTap: _pickBackgroundImage,
                child: Container(
                  padding: EdgeInsets.all(8),
                  margin: EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: isDarkTheme ? Colors.grey[800] : Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.image,
                    color: isDarkTheme ? Colors.white : Colors.black,
                    size: 24,
                  ),
                ),
              ),

              // Botón de cambio de tema
              GestureDetector(
                onTap: () {
                  setState(() {
                    isDarkTheme = !isDarkTheme;
                  });
                },
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDarkTheme ? Colors.grey[800] : Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    isDarkTheme ? Icons.light_mode : Icons.dark_mode,
                    color: isDarkTheme ? Colors.white : Colors.black,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDisplay() {
    return Expanded(
      flex: 2,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Expresión matemática
            if (expression.isNotEmpty)
              Container(
                padding: backgroundImage != null
                    ? EdgeInsets.symmetric(horizontal: 12, vertical: 4)
                    : EdgeInsets.zero,
                decoration: backgroundImage != null
                    ? BoxDecoration(
                        color: (isDarkTheme ? Colors.black : Colors.white)
                            .withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      )
                    : null,
                child: Text(
                  expression,
                  style: TextStyle(
                    fontSize: 20,
                    color: isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                    shadows: backgroundImage != null
                        ? [
                            Shadow(
                              offset: Offset(1, 1),
                              blurRadius: 2,
                              color: isDarkTheme
                                  ? Colors.black.withOpacity(0.8)
                                  : Colors.white.withOpacity(0.8),
                            ),
                          ]
                        : null,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            SizedBox(height: 10),

            // Resultado principal
            Container(
              padding: backgroundImage != null
                  ? EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                  : EdgeInsets.zero,
              decoration: backgroundImage != null
                  ? BoxDecoration(
                      color: (isDarkTheme ? Colors.black : Colors.white)
                          .withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    )
                  : null,
              child: Text(
                displayText,
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w300,
                  color: isDarkTheme ? Colors.white : Colors.black,
                  shadows: backgroundImage != null
                      ? [
                          Shadow(
                            offset: Offset(2, 2),
                            blurRadius: 4,
                            color: isDarkTheme
                                ? Colors.black.withOpacity(0.8)
                                : Colors.white.withOpacity(0.8),
                          ),
                        ]
                      : null,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonGrid() {
    return Expanded(
      flex: 3,
      child: Container(
        padding: EdgeInsets.all(10),
        child: Column(
          children: [
            // Fila 1: AC, (), %, ÷
            Expanded(
              child: Row(
                children: [
                  _buildButton('AC', isFunction: true),
                  _buildButton('( )', isFunction: true),
                  _buildButton('%', isFunction: true),
                  _buildButton('÷', isOperator: true),
                ],
              ),
            ),

            // Fila 2: 7, 8, 9, ×
            Expanded(
              child: Row(
                children: [
                  _buildButton('7'),
                  _buildButton('8'),
                  _buildButton('9'),
                  _buildButton('×', isOperator: true),
                ],
              ),
            ),

            // Fila 3: 4, 5, 6, -
            Expanded(
              child: Row(
                children: [
                  _buildButton('4'),
                  _buildButton('5'),
                  _buildButton('6'),
                  _buildButton('−', isOperator: true),
                ],
              ),
            ),

            // Fila 4: 1, 2, 3, +
            Expanded(
              child: Row(
                children: [
                  _buildButton('1'),
                  _buildButton('2'),
                  _buildButton('3'),
                  _buildButton('+', isOperator: true),
                ],
              ),
            ),

            // Fila 5: mic, 0, ., =
            Expanded(
              child: Row(
                children: [
                  _buildButton('🎤', isSpecial: true),
                  _buildButton('0'),
                  _buildButton('.'),
                  _buildButton('=', isEquals: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(
    String text, {
    bool isOperator = false,
    bool isFunction = false,
    bool isEquals = false,
    bool isSpecial = false,
  }) {
    Color buttonColor;
    Color textColor;

    // Ajustar opacidad si hay imagen de fondo
    double opacity = backgroundImage != null ? 0.85 : 1.0;

    if (isDarkTheme) {
      if (isOperator || isEquals) {
        buttonColor = Color(0xFF7B68EE).withOpacity(opacity);
        textColor = Colors.white;
      } else if (isFunction) {
        buttonColor = Color(0xFF505050).withOpacity(opacity);
        textColor = Colors.white;
      } else if (isSpecial) {
        buttonColor = Color(0xFF7B68EE).withOpacity(opacity);
        textColor = Colors.white;
      } else {
        buttonColor = Color(0xFF333333).withOpacity(opacity);
        textColor = Colors.white;
      }
    } else {
      if (isOperator || isEquals) {
        buttonColor = Color(0xFF7B68EE).withOpacity(opacity);
        textColor = Colors.white;
      } else if (isFunction) {
        buttonColor = Color(0xFFE8E8E8).withOpacity(opacity);
        textColor = Colors.black;
      } else if (isSpecial) {
        buttonColor = Color(0xFF7B68EE).withOpacity(opacity);
        textColor = Colors.white;
      } else {
        buttonColor = Colors.white.withOpacity(opacity);
        textColor = Colors.black;
      }
    }

    return Expanded(
      child: Container(
        margin: EdgeInsets.all(6),
        height: 70,
        child: ElevatedButton(
          onPressed: () {
            _onButtonPressed(text);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: textColor,
            elevation: isDarkTheme ? 0 : 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: EdgeInsets.zero,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: text == '🎤' ? 20 : 24,
              fontWeight: FontWeight.w400,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  void _onButtonPressed(String value) {
    setState(() {
      // Por ahora solo mostramos el botón presionado
      // La lógica de la calculadora se implementará después
      if (value == 'AC') {
        displayText = '0';
        expression = '';
      } else if (value == '🎤') {
        // Aquí se implementará la funcionalidad de voz
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Funcionalidad de voz próximamente'),
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        if (displayText == '0') {
          displayText = value;
        } else {
          displayText += value;
        }
      }
    });
  }

  // Método para seleccionar imagen de fondo
  Future<void> _pickBackgroundImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70, // Reduce la calidad para mejor rendimiento
      );

      if (image != null) {
        final Uint8List imageBytes = await image.readAsBytes();
        setState(() {
          backgroundImage = imageBytes;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imagen de fondo aplicada'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al seleccionar imagen'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // Método para mostrar menú de opciones
  void _showOptionsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: isDarkTheme ? Color(0xFF2C2C2E) : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.only(top: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.image,
                  color: isDarkTheme ? Colors.white : Colors.black,
                ),
                title: Text(
                  'Cambiar fondo',
                  style: TextStyle(
                    color: isDarkTheme ? Colors.white : Colors.black,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickBackgroundImage();
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.image_not_supported,
                  color: isDarkTheme ? Colors.white : Colors.black,
                ),
                title: Text(
                  'Quitar fondo',
                  style: TextStyle(
                    color: isDarkTheme ? Colors.white : Colors.black,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    backgroundImage = null;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Fondo removido'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(
                  isDarkTheme ? Icons.light_mode : Icons.dark_mode,
                  color: isDarkTheme ? Colors.white : Colors.black,
                ),
                title: Text(
                  isDarkTheme ? 'Tema claro' : 'Tema oscuro',
                  style: TextStyle(
                    color: isDarkTheme ? Colors.white : Colors.black,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    isDarkTheme = !isDarkTheme;
                  });
                },
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
