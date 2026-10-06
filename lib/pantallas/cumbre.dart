import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/Transmision_Live.dart';
import '../widgets/ministry_events_section.dart';
import '../widgets/swipe_back_wrapper.dart';

/// Pantalla de Cumbre Global CCI.
/// El arte (logo + lema) se arma sobre el fondo de la línea gráfica.
/// Los anuncios llegan por la misma API de eventos con categoría `cumbre`.
class Cumbre extends StatelessWidget {
  const Cumbre({super.key});

  static const Color naranja = Color(0xFFFF7A18);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final topInset = MediaQuery.of(context).padding.top;
    final sectionTitle = TextStyle(
      fontFamily: 'Montserrat',
      fontWeight: FontWeight.w600,
      color: blanco,
      fontSize: screenWidth < 360 ? 20 : 22,
      letterSpacing: 0.2,
      height: 1.2,
      decoration: TextDecoration.none,
    );

    return SwipeBackWrapper(
      child: ColoredBox(
        color: negro,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/fondocomple.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66000000),
                    Color(0x99000000),
                    Color(0xE6000000),
                    Color(0xFF000000),
                  ],
                  stops: [0.0, 0.28, 0.58, 0.82],
                ),
              ),
            ),
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(height: topInset + screenHeight * 0.06),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.12),
                    child: Image.asset(
                      'assets/images/Logo cumbre.png',
                      width: screenWidth * 0.62,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.028),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.07),
                    child: Image.asset(
                      'assets/images/Texto.png',
                      width: screenWidth * 0.86,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: getHorizontalPadding(screenWidth),
                    ),
                    child: MinistryEventsSection(
                      category: 'cumbre',
                      emptyLabel: 'No hay anuncios por ahora.',
                      titleStyle: sectionTitle,
                      centerTitle: true,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: getHorizontalPadding(screenWidth),
                    ),
                    child: Text(
                      'Tutorial',
                      textAlign: TextAlign.center,
                      style: sectionTitle,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  const TransmisionLive(
                    title: 'Tutorial',
                    cumbreStream: true,
                  ),
                  SizedBox(height: screenHeight * 0.08),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
