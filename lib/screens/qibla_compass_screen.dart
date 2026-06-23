import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class QiblaCompassScreen extends StatefulWidget {
  const QiblaCompassScreen({super.key});

  @override
  State<QiblaCompassScreen> createState() => _QiblaCompassScreenState();
}

class _QiblaCompassScreenState extends State<QiblaCompassScreen>
    with TickerProviderStateMixin {
  double _heading = 0;
  double? _qiblaDirection;
  bool _hasCompass = false;
  bool _isAligned = false;
  bool _hasVibrated = false;
  bool _locationLoading = true;
  String? _locationError;
  double _smoothedHeading = 0;
  static const _emaAlpha = 0.3;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  static const double _kaabaLat = 21.4225;
  static const double _kaabaLng = 39.8262;

  @override
  void initState() {
    super.initState();
    _initCompass();
    _initLocation();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  double _normalizeAngle(double angle) {
    return (angle % 360 + 360) % 360;
  }

  double _angleDiff(double a, double b) {
    double diff = a - b;
    while (diff > 180) {
      diff -= 360;
    }
    while (diff < -180) {
      diff += 360;
    }
    return diff;
  }

  Future<void> _initCompass() async {
    try {
      final compassEvent = await FlutterCompass.events?.first;
      if (compassEvent != null && mounted) {
        final h = compassEvent.heading;
        if (h != null) {
          setState(() {
            _hasCompass = true;
            _smoothedHeading = _normalizeAngle(h);
            _heading = _smoothedHeading;
          });
        }
      }
    } catch (_) {}

    FlutterCompass.events?.listen((event) {
      if (mounted && event.heading != null) {
        final raw = _normalizeAngle(event.heading!);
        final diff = _angleDiff(raw, _smoothedHeading);
        setState(() {
          _smoothedHeading =
              _normalizeAngle(_smoothedHeading + _emaAlpha * diff);
          _heading = _smoothedHeading;
          _checkAlignment();
        });
      }
    });
  }

  Future<void> _initLocation() async {
    if (!mounted) return;
    setState(() {
      _locationLoading = true;
      _locationError = null;
    });

    try {
      final status = await Permission.locationWhenInUse.request();
      if (!status.isGranted) {
        if (mounted) {
          setState(() {
            _locationLoading = false;
            _locationError = 'Permission denied. Tap retry.';
          });
        }
        return;
      }

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await Geolocator.openLocationSettings().then((_) async {
          return await Geolocator.isLocationServiceEnabled();
        }).catchError((_) => false);
        if (!serviceEnabled && mounted) {
          setState(() {
            _locationLoading = false;
            _locationError = 'GPS is off. Please enable it.';
          });
          return;
        }
      }

      Position? position;

      position = await Geolocator.getLastKnownPosition();

      if (position == null) {
        try {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
            ),
          );
        } catch (_) {}
      }

      if (position != null && mounted) {
        final qibla = _calculateQiblaDirection(
          position.latitude,
          position.longitude,
        );
        setState(() {
          _qiblaDirection = qibla;
          _locationLoading = false;
        });
      } else if (mounted) {
        setState(() {
          _locationLoading = false;
          _locationError = 'No GPS signal. Go outdoors & tap retry.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _locationLoading = false;
          _locationError = 'Location error. Tap retry.';
        });
      }
    }
  }

  double _calculateQiblaDirection(double latitude, double longitude) {
    final lat1 = _toRadian(latitude);
    final lng1 = _toRadian(longitude);
    final lat2 = _toRadian(_kaabaLat);
    final lng2 = _toRadian(_kaabaLng);

    final dLng = lng2 - lng1;

    final y = sin(dLng) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLng);

    var bearing = atan2(y, x);
    bearing = _toDegree(bearing);
    bearing = (bearing + 360) % 360;

    return bearing;
  }

  double _toRadian(double degree) => degree * pi / 180;
  double _toDegree(double radian) => radian * 180 / pi;

  void _checkAlignment() {
    if (_qiblaDirection == null) return;

    final diff = (_heading - _qiblaDirection!).abs();
    final normalizedDiff = diff > 180 ? 360 - diff : diff;

    final nowAligned = normalizedDiff < 10;

    if (nowAligned && !_isAligned) {
      if (!_hasVibrated) {
        HapticFeedback.heavyImpact();
        _hasVibrated = true;
        _pulseController.repeat(reverse: true);
        _glowController.repeat(reverse: true);
      }
    } else if (!nowAligned && _isAligned) {
      _hasVibrated = false;
      _pulseController.stop();
      _pulseController.reset();
      _glowController.stop();
      _glowController.reset();
    }

    _isAligned = nowAligned;
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final qibla = _qiblaDirection ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Qibla Direction',
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, size: 22),
            onPressed: () => _showInfoSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildStatusChip(cs, theme),
            const Spacer(flex: 2),
            Center(
              child: SizedBox(
                width: 300,
                height: 300,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isAligned)
                      AnimatedBuilder(
                        animation: _glowAnimation,
                        builder: (context, child) {
                          return Container(
                            width: 300 + (_glowAnimation.value * 20),
                            height: 300 + (_glowAnimation.value * 20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: cs.primary
                                      .withValues(alpha: _glowAnimation.value * 0.4),
                                  blurRadius: 30,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    AnimatedBuilder(
                      animation: Listenable.merge(
                          [_pulseAnimation, _glowAnimation]),
                      builder: (context, child) {
                        final scale =
                            _isAligned ? _pulseAnimation.value : 1.0;
                        return Transform.scale(
                          scale: scale,
                          child: CustomPaint(
                            size: const Size(300, 300),
                            painter: _QiblaCompassPainter(
                              heading: _heading,
                              qiblaDirection: qibla,
                              primaryColor: cs.primary,
                              secondaryColor: cs.secondary,
                              isDark: isDark,
                              isAligned: _isAligned,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(flex: 2),
            _buildDirectionInfo(cs, theme, isDark),
            const SizedBox(height: 16),
            _buildTipCard(cs, theme),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(ColorScheme cs, ThemeData theme) {
    if (_locationError != null) {
      return GestureDetector(
        onTap: _initLocation,
        child: _statusChip(
          Icons.location_off_outlined,
          'Tap to retry',
          cs.error,
          cs.errorContainer,
        ),
      );
    }
    if (_locationLoading) {
      return _statusChip(
        Icons.hourglass_top_outlined,
        'Getting location...',
        cs.onSurfaceVariant,
        cs.surfaceContainerHighest,
      );
    }
    if (!_hasCompass) {
      return _statusChip(
        Icons.explore_off_outlined,
        'Compass not available',
        cs.error,
        cs.errorContainer,
      );
    }
    if (_isAligned) {
      return _statusChip(
        Icons.check_circle_outline,
        'Aligned with Qibla',
        cs.primary,
        cs.primaryContainer,
      );
    }
    return _statusChip(
      Icons.explore_outlined,
      'Rotate to find Qibla',
      cs.onSurfaceVariant,
      cs.surfaceContainerHighest,
    );
  }

  Widget _statusChip(IconData icon, String text, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionInfo(
      ColorScheme cs, ThemeData theme, bool isDark) {
    final qiblaStr =
        _qiblaDirection != null ? '${_qiblaDirection!.toStringAsFixed(0)}°' : '--';
    final headingStr = _heading.toStringAsFixed(0);

    String statusText;
    if (_locationError != null) {
      statusText = 'No GPS';
    } else if (_locationLoading) {
      statusText = 'Loading';
    } else if (_isAligned) {
      statusText = 'Found';
    } else {
      statusText = 'Searching';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111A16) : cs.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isAligned
                ? cs.primary.withValues(alpha: 0.5)
                : cs.outlineVariant.withValues(alpha: 0.3),
            width: _isAligned ? 2 : 1,
          ),
          boxShadow: _isAligned
              ? [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: 0.15),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Row(
              children: [
                _directionColumn(
                    'Heading', '$headingStr°', cs, theme),
                _divider(cs),
                _directionColumn('Qibla', qiblaStr, cs, theme),
                _divider(cs),
                _directionColumn(
                  'Status',
                  statusText,
                  cs,
                  theme,
                  isHighlighted: _isAligned,
                ),
              ],
            ),
            if (_locationError != null) ...[
              const SizedBox(height: 12),
              Text(
                _locationError!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: cs.error,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _directionColumn(String label, String value, ColorScheme cs,
      ThemeData theme,
      {bool isHighlighted = false}) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: theme.textTheme.bodySmall?.color,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isHighlighted
                  ? cs.primary
                  : theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(ColorScheme cs) {
    return Container(
      width: 1,
      height: 40,
      color: cs.outlineVariant.withValues(alpha: 0.3),
    );
  }

  Widget _buildTipCard(ColorScheme cs, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.secondaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(Icons.lightbulb_outline, color: cs.secondary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Hold phone flat. Rotate until the Kaaba icon reaches the top. Phone vibrates when aligned.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'About Qibla Compass',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This compass uses your device\'s magnetometer and GPS to determine the direction of the Kaaba in Mecca.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: theme.textTheme.bodyMedium?.color,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '• Keep away from magnetic objects\n'
              '• Hold phone flat for best accuracy\n'
              '• Calibrate compass by moving phone in a figure-8\n'
              '• Phone vibrates when aligned with Qibla',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: theme.textTheme.bodySmall?.color,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _QiblaCompassPainter extends CustomPainter {
  final double heading;
  final double qiblaDirection;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isDark;
  final bool isAligned;

  _QiblaCompassPainter({
    required this.heading,
    required this.qiblaDirection,
    required this.primaryColor,
    required this.secondaryColor,
    required this.isDark,
    required this.isAligned,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final headingRad = heading * pi / 180;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center + const Offset(0, 4), radius, shadowPaint);

    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: isDark
            ? [const Color(0xFF1A2420), const Color(0xFF0A0E0C)]
            : [const Color(0xFFFFFFFF), const Color(0xFFF5F7F5)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bgPaint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-headingRad);
    canvas.translate(-center.dx, -center.dy);

    final ringPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          primaryColor.withValues(alpha: 0.6),
          primaryColor.withValues(alpha: 0.2),
          primaryColor.withValues(alpha: 0.6),
          primaryColor.withValues(alpha: 0.2),
          primaryColor.withValues(alpha: 0.6),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius - 2));
    ringPaint.style = PaintingStyle.stroke;
    ringPaint.strokeWidth = 3;
    canvas.drawCircle(center, radius - 2, ringPaint);

    final innerRingPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius - 20, innerRingPaint);

    for (int i = 0; i < 360; i += 2) {
      final angle = (i * pi) / 180 - pi / 2;
      final isMajor = i % 30 == 0;
      final isCardinal = i % 90 == 0;
      final isMidCardinal = i % 45 == 0 && !isCardinal;

      final outerR = radius - 8;
      double innerR;
      Color markColor;
      double markWidth;

      if (isCardinal) {
        innerR = radius - 35;
        markColor = primaryColor;
        markWidth = 2.5;
      } else if (isMidCardinal) {
        innerR = radius - 28;
        markColor = primaryColor.withValues(alpha: 0.7);
        markWidth = 1.5;
      } else if (isMajor) {
        innerR = radius - 22;
        markColor = primaryColor.withValues(alpha: 0.5);
        markWidth = 1.2;
      } else {
        innerR = radius - 16;
        markColor = primaryColor.withValues(alpha: 0.25);
        markWidth = 0.8;
      }

      final outerPoint = Offset(
        center.dx + outerR * cos(angle),
        center.dy + outerR * sin(angle),
      );
      final innerPoint = Offset(
        center.dx + innerR * cos(angle),
        center.dy + innerR * sin(angle),
      );

      final markPaint = Paint()
        ..color = markColor
        ..strokeWidth = markWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(outerPoint, innerPoint, markPaint);
    }

    final cardinals = {
      'N': 0.0,
      'E': 90.0,
      'S': 180.0,
      'W': 270.0,
    };

    for (final entry in cardinals.entries) {
      final angle = (entry.value * pi) / 180 - pi / 2;
      final textR = radius - 48;
      final textCenter = Offset(
        center.dx + textR * cos(angle),
        center.dy + textR * sin(angle),
      );

      final isNorth = entry.key == 'N';
      final textStyle = TextStyle(
        color: isNorth ? secondaryColor : primaryColor,
        fontSize: isNorth ? 18 : 14,
        fontWeight: FontWeight.w800,
      );

      final textPainter = TextPainter(
        text: TextSpan(text: entry.key, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(textCenter.dx, textCenter.dy);
      canvas.rotate(headingRad);
      canvas.translate(-textCenter.dx, -textCenter.dy);
      textPainter.paint(
        canvas,
        Offset(
          textCenter.dx - textPainter.width / 2,
          textCenter.dy - textPainter.height / 2,
        ),
      );
      canvas.restore();
    }

    final qiblaAngle = (qiblaDirection * pi) / 180;
    final qiblaR = radius - 48;
    final qiblaPos = Offset(
      center.dx + qiblaR * cos(qiblaAngle - pi / 2),
      center.dy + qiblaR * sin(qiblaAngle - pi / 2),
    );

    if (isAligned) {
      final glowPaint = Paint()
        ..color = secondaryColor.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(qiblaPos, 16, glowPaint);
    }

    final qiblaCirclePaint = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(qiblaPos, 11, qiblaCirclePaint);

    _drawKaaba(canvas, qiblaPos, isDark);

    canvas.restore();

    final markerPaint = Paint()..color = secondaryColor;
    final markerTop = center.dy - radius + 3;
    final markerPath = Path()
      ..moveTo(center.dx, markerTop + 14)
      ..lineTo(center.dx - 7, markerTop)
      ..lineTo(center.dx + 7, markerTop)
      ..close();
    canvas.drawPath(markerPath, markerPaint);

    final centerBg = Paint()
      ..color = isDark ? const Color(0xFF0A0E0C) : Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 20, centerBg);

    final centerDot = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 6, centerDot);

    final centerDotInner = Paint()
      ..color = isDark ? const Color(0xFF0A0E0C) : Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 3, centerDotInner);
  }

  void _drawKaaba(Canvas canvas, Offset pos, bool isDark) {
    final s = 5.0;
    final d = 3.0;

    final frontPaint = Paint()
      ..color = isDark ? const Color(0xFFE0E0E0) : const Color(0xFF1A1A1A)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromCenter(center: pos, width: s * 2, height: s * 2),
      frontPaint,
    );

    final topPath = Path()
      ..moveTo(pos.dx - s, pos.dy - s)
      ..lineTo(pos.dx - s + d, pos.dy - s - d)
      ..lineTo(pos.dx + s + d, pos.dy - s - d)
      ..lineTo(pos.dx + s, pos.dy - s)
      ..close();
    final topPaint = Paint()
      ..color = isDark ? const Color(0xFF999999) : const Color(0xFF555555)
      ..style = PaintingStyle.fill;
    canvas.drawPath(topPath, topPaint);

    final sidePath = Path()
      ..moveTo(pos.dx + s, pos.dy - s)
      ..lineTo(pos.dx + s + d, pos.dy - s - d)
      ..lineTo(pos.dx + s + d, pos.dy + s - d)
      ..lineTo(pos.dx + s, pos.dy + s)
      ..close();
    final sidePaint = Paint()
      ..color = isDark ? const Color(0xFF777777) : const Color(0xFF333333)
      ..style = PaintingStyle.fill;
    canvas.drawPath(sidePath, sidePaint);

    final bandPaint = Paint()
      ..color = const Color(0xFFD4AF37)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(pos.dx - s, pos.dy - 1),
      Offset(pos.dx + s, pos.dy - 1),
      bandPaint,
    );
    canvas.drawLine(
      Offset(pos.dx - s, pos.dy + 1.5),
      Offset(pos.dx + s, pos.dy + 1.5),
      bandPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _QiblaCompassPainter oldDelegate) {
    return oldDelegate.heading != heading ||
        oldDelegate.qiblaDirection != qiblaDirection ||
        oldDelegate.isAligned != isAligned;
  }
}
