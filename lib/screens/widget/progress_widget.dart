import 'package:flutter/material.dart';

class ProgressCircule extends StatelessWidget {
  final String percentage;
  final String mode;
  final String level;
  final VoidCallback? onTap;
  final String rute;

  const ProgressCircule({
    super.key,
    required this.percentage,
    required this.mode,
    required this.level,
    this.onTap,
    required this.rute,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          () => {
            Navigator.pushNamed(context, rute),
          }, // Aquí recibe la función al hacer clic
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.translate(
                      offset: const Offset(-134, 0),
                      child: SizedBox(
                        width: 100,
                        height: 100,
                        child: CircularProgressIndicator(
                          value: double.parse("0.$percentage"),
                          strokeWidth: 5,
                          backgroundColor: const Color.fromRGBO(
                            49,
                            109,
                            135,
                            1.0,
                          ),
                          valueColor: AlwaysStoppedAnimation(
                            Colors.yellow[700],
                          ),
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(-130, 0),
                      child: Text(
                        "$percentage%",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  width: 200,
                  height: 85,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                    ),
                    border: const Border(
                      top: BorderSide(color: Color.fromRGBO(0, 163, 234, 1.0)),
                      bottom: BorderSide(
                        color: Color.fromRGBO(0, 163, 234, 1.0),
                      ),
                      right: BorderSide(
                        color: Color.fromRGBO(0, 163, 234, 1.0),
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 5,
                        ),
                        child: Text(
                          mode,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 35,
                          vertical: 5,
                        ),
                        child: Text(
                          level,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
