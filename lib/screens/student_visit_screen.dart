import 'package:flutter/material.dart';

import '../models/clinic_repository.dart';
import '../widgets/app_background.dart';
import '../widgets/visit_form.dart';
import 'nurse_queue_screen.dart';

class StudentVisitScreen extends StatelessWidget {
  const StudentVisitScreen({super.key, required this.repository});

  final ClinicRepository repository;

  void _openNurseView(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 550),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) =>
            NurseQueueScreen(repository: repository),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.12),
                end: Offset.zero,
              ).animate(curved),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _addVisit({
    required String name,
    required String id,
    required String symptom,
  }) {
    return repository.addVisit(
      studentName: name,
      studentId: id,
      symptom: symptom,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Clinic'),
        actions: [
          _SyringeButton(onPressed: () => _openNurseView(context)),
        ],
      ),
      body: AppBackground(
        child: VisitForm(
          firebaseReady: repository.firebaseReady,
          onSubmit: _addVisit,
        ),
      ),
    );
  }
}

/// Syringe button: squishes, then "injects" (tilts and pushes forward)
/// before opening the clinic queue.
class _SyringeButton extends StatefulWidget {
  const _SyringeButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_SyringeButton> createState() => _SyringeButtonState();
}

class _SyringeButtonState extends State<_SyringeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.75), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 0.75, end: 1.3), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 35),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  late final Animation<double> _turn = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.35), weight: 40),
    TweenSequenceItem(tween: Tween(begin: -0.35, end: 0.0), weight: 60),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  late final Animation<Offset> _push = TweenSequence<Offset>([
    TweenSequenceItem(
      tween: Tween(begin: Offset.zero, end: const Offset(0.12, -0.12)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(begin: const Offset(0.12, -0.12), end: Offset.zero),
      weight: 60,
    ),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _tap() async {
    if (_busy) return;
    _busy = true;
    await _controller.forward(from: 0);
    if (!mounted) return;
    _busy = false;
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Nurse view',
      onPressed: _tap,
      icon: SlideTransition(
        position: _push,
        child: RotationTransition(
          turns: _turn,
          child: ScaleTransition(
            scale: _scale,
            child: const Icon(Icons.vaccines_outlined),
          ),
        ),
      ),
    );
  }
}
