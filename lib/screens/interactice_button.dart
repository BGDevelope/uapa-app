import 'package:flutter/material.dart';

/// Un botón personalizado que usa InkWell para la animación de "ripple"
/// y AnimatedScale para reducir ligeramente su tamaño cuando se presiona.
class InteractiveButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const InteractiveButton({
    Key? key,
    required this.label,
    required this.onPressed,
  }) : super(key: key);

  @override
  State<InteractiveButton> createState() => _InteractiveButtonState();
}

class _InteractiveButtonState extends State<InteractiveButton> {
  bool _isPressed = false;

  /// Detectamos el inicio del toque
  void _onTapDown(TapDownDetails details) {
    setState(() {
      _isPressed = true;
    });
  }

  /// Detectamos el final del toque
  void _onTapUp(TapUpDetails details) {
    setState(() {
      _isPressed = false;
    });
    widget.onPressed();
  }

  /// Detectamos cuando el toque se cancela (por ejemplo, se arrastra fuera)
  void _onTapCancel() {
    setState(() {
      _isPressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      // Material para conservar el efecto de elevación y el sombreado
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      elevation: 5,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        // AnimatedScale ajusta el tamaño según el estado _isPressed
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            child: Text(
              widget.label,
              style: const TextStyle(fontSize: 18, color: Colors.black),
            ),
          ),
        ),
      ),
    );
  }
}
