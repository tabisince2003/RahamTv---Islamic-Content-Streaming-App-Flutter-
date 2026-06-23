import 'package:flutter/material.dart';
import '../data/mock_data.dart';

/// ViewModel for donation progress animation
class DonationViewModel extends ChangeNotifier {
  double _animationProgress = 0.0;

  double get animationProgress => _animationProgress;

  DonationViewModel() {
    _startAnimation();
  }

  void _startAnimation() {
    _animationProgress = MockData.activeCampaign.percentage;
    notifyListeners();
  }

  void resetAnimation() {
    _animationProgress = 0.0;
    notifyListeners();
    _startAnimation();
  }
}

/// ViewModel for onboarding animations
class OnboardingViewModel extends ChangeNotifier {
  late AnimationController _logoAnimationController;
  late AnimationController _contentAnimationController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _titleSlide;
  late Animation<double> _subtitleSlide;
  late Animation<double> _buttonSlide;

  OnboardingViewModel(TickerProvider vsync) {
    _initializeAnimations(vsync);
  }

  void _initializeAnimations(TickerProvider vsync) {
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: vsync,
    );

    _contentAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: vsync,
    );

    // Logo animations
    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _logoAnimationController, curve: Curves.elasticOut),
    );

    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoAnimationController, curve: Curves.easeInOut),
    );

    // Content staggered animations
    _titleSlide = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(
        parent: _contentAnimationController,
        curve: const Interval(0.2, 0.5, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleSlide = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(
        parent: _contentAnimationController,
        curve: const Interval(0.4, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _buttonSlide = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(
        parent: _contentAnimationController,
        curve: const Interval(0.6, 0.9, curve: Curves.easeOutCubic),
      ),
    );

    _startAnimations();
  }

  void _startAnimations() {
    _logoAnimationController.forward();
    _contentAnimationController.forward();
  }

  Animation<double> get logoScale => _logoScale;
  Animation<double> get logoOpacity => _logoOpacity;
  Animation<double> get titleSlide => _titleSlide;
  Animation<double> get subtitleSlide => _subtitleSlide;
  Animation<double> get buttonSlide => _buttonSlide;

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _contentAnimationController.dispose();
    super.dispose();
  }
}
