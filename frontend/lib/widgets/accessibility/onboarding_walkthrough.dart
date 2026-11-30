import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Widget principal de walkthrough interactivo para onboarding
class OnboardingWalkthrough extends StatefulWidget {
  final VoidCallback onSave;
  
  const OnboardingWalkthrough({
    super.key,
    required this.onSave,
  });

  @override
  State<OnboardingWalkthrough> createState() => _OnboardingWalkthroughState();
}

class _OnboardingWalkthroughState extends State<OnboardingWalkthrough> 
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  PageController? _pageController;
  bool? _cachedOnboardingStatus;
  static const String _onboardingCompleteKey = 'onboarding_complete';

  // Pasos de walkthrough en español
  final List<OnboardingStep> steps = const [
    OnboardingStep(
      title: 'Bienvenido/a a CivicWorks',
      description: 'Es una plataforma colaborativa donde podrás participar en discusiones locales, compartir información y contribuir al bienestar de tu comunidad.',
    ),
    OnboardingStep(
      title: 'Navegación simple',
      description: 'Explora proyectos locales, provinciales y nacionales con mapa interactivo y foros de discusión.',
    ),
    OnboardingStep(
      title: 'Participación Activa',
      description: 'Vota propuestas, financia proyectos mediante MercadoPago y valida el avance de obras en tu localidad.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _initApp().then((_) {
      if (mounted) setState(() {});
    });
  }

  /// Inicializa la app con carga única de onboarding status
  Future<void> _initApp() async {
    final prefs = await SharedPreferences.getInstance();
    _cachedOnboardingStatus ??= prefs.getBool(_onboardingCompleteKey);
    
    if (_cachedOnboardingStatus == true) {
      widget.onSave();
    } else {
      waitAndShowSnackbar();
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  Future<void> waitAndShowSnackbar() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted && _cachedOnboardingStatus != true) {
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Iniciando tour de onboarding...'),
            duration: Duration(seconds: 2),
          ),
        );
      } catch (_) {
        // Fail fast gracefully if snackbar fails
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Stack(
      children: [
        // Fondo con el contenido actual del usuario semitransparente
        Opacity(
          opacity: 0.8,
          child: Builder(
            builder: (context) => AnimatedScale(
              scale: _getScale(),
              duration: const Duration(milliseconds: 400),
              child: Container(
                color: Colors.black26,
                child: GestureDetector(
                  onTap: () => currentIndex < steps.length ? 
                     Navigator.of(context).pop() : null,
                  behavior: HitTestBehavior.opaque,
                  child: _buildPageContent(screenWidth, screenHeight),
                ),
              ),
            ),
          ),
        ),

        // Barra inferior de navegación (puntos)
        Positioned(
          bottom: screenHeight * 0.15,
          left: screenWidth * 0.5 - 20,
          child: _buildIndicator(),
        ),

        // Controles de navegación laterales
        Positioned(
          left: 24,
          top: screenHeight * 0.6,
          child: FloatingActionButton.extended(
            elevation: 0,
            backgroundColor: Colors.grey.shade800,
            onPressed: currentIndex > 0 ? () => _previous() : null,
            icon: const Icon(Icons.skip_previous),
            label: const Text('Anterior'),
          ),
        ),

        Positioned(
          right: 24,
          top: screenHeight * 0.6,
          child: FloatingActionButton.extended(
            elevation: 0,
            backgroundColor: Colors.indigoAccent,
            onPressed: currentIndex < steps.length - 1 ? () => _next() : null,
            icon: const Icon(Icons.skip_next),
            label: const Text('Siguiente'),
          ),
        ),

        if (currentIndex == steps.length - 1)
          Positioned(
            right: 24,
            top: screenHeight * 0.58,
            child: FloatingActionButton.extended(
              elevation: 0,
              backgroundColor: Colors.indigo,
              onPressed: () => _complete(),
              heroTag: 'finish',
              icon: const Icon(Icons.check_circle, size: 24),
              label: const Text('FINALIZAR'),
            ),
          ),

        // Skip button top right
        Positioned(
          right: 20,
          top: screenHeight * 0.65,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black38,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextButton(
              onPressed: currentIndex < steps.length - 1 ? () => _skip() : null,
              style: TextButton.styleFrom(foregroundColor: Colors.grey.shade400),
              child: const Text('Saltar'),
            ),
          ),
        ),
      ],
    );
  }

  /// Escala de fondo para efecto fade-through
  double _getScale() {
    return currentIndex == 0 ? 1.0 : 1.2;
  }

  /// Construye el contenido de la página actual del paso
  Widget _buildPageContent(double screenWidth, double screenHeight) {
    if (currentIndex >= steps.length) {
      // Pantalla final completada
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.check_circle_outline, size: 100, color: Colors.green),
            SizedBox(height: 24),
            Text(
              '¡Onboarding completado!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    // Pantalla del paso actual
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            steps[currentIndex].title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              steps[currentIndex].description.isNotEmpty ? steps[currentIndex].description : _getStepText(),
              style: TextStyle(fontSize: 16, color: Colors.grey.shade300),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  /// Obtiene el texto para el paso actual
  String _getStepText() {
    switch (currentIndex) {
      case 0:
        return '''CivicWork es una plataforma colaborativa donde podrás participar en discusiones comunitarias, compartir información y colaborar con otros ciudadanos.''';
      case 1:
        return '''Puedes navegar libremente por la aplicación, pero si te pierdes o necesitas ayuda, puedes buscar el asistente virtual disponible para guiarte.''';
      case 2:
        return '''¡Ya exploraste! Ahora podrás usar todas las funcionalidades sin más explicaciones.''';
      default:
        return '';
    }
  }

  /// Construye los indicadores de navegación (puntos)
  Widget _buildIndicator() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(steps.length + 1, (index) {
        if (index >= steps.length) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                width: 26,
                decoration: BoxDecoration(
                  color: Colors.blue.shade700,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              if (_cachedOnboardingStatus == true) ...[
                const SizedBox(height: 4),
                const Icon(Icons.check, size: 14, color: Colors.greenAccent),
              ],
            ],
          );
        }
        
        final isCompletedStep = index <= currentIndex;
        final double width = isCompletedStep ? 18.0 : 8.0;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: width,
          height: 8.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: isCompletedStep ? Colors.indigoAccent : Colors.grey.shade500.withValues(alpha: 0.4),
          ),
        );
      }),
    );
  }

  /// Navega al siguiente paso
  void _next() {
    if (currentIndex < steps.length - 1) {
      setState(() => currentIndex++);
      _pageController?.jumpToPage(currentIndex);
    }
  }

  /// Navega al paso anterior
  void _previous() {
    if (currentIndex > 0) {
      setState(() => currentIndex--);
      _pageController?.jumpToPage(currentIndex);
    }
  }

  /// Salta el walkthrough
  void _skip() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompleteKey, false);
    _skipOnboarding();
  }

  /// Completa el walkthrough exitosamente
  Future<void> _complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompleteKey, true);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Tour de onboarding completado con éxito!'),
          duration: Duration(seconds: 3),
        ),
      );
    }

    widget.onSave();
  }

  /// Desactiva la pantalla superpuesta
  void _skipOnboarding() {
    setState(() => currentIndex = steps.length);
    widget.onSave();
  }
}

/// Model para cada paso del walkthrough
class OnboardingStep {
  final String title;
  final String description;
  
  const OnboardingStep({
    required this.title,
    this.description = '',
  });
}
