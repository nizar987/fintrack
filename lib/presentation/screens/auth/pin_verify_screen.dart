import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';

class PinVerifyScreen extends ConsumerStatefulWidget {
  const PinVerifyScreen({super.key});

  @override
  ConsumerState<PinVerifyScreen> createState() => _PinVerifyScreenState();
}

class _PinVerifyScreenState extends ConsumerState<PinVerifyScreen> {
  String _pin = '';
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _tryBiometric();
  }

  Future<void> _tryBiometric() async {
    final authUser = await ref.read(authStateProvider.future);
    if (authUser != null && authUser.biometricEnabled) {
      final success = await ref.read(authStateProvider.notifier).verifyBiometric();
      if (success && mounted) {
        context.go('/dashboard');
      }
    }
  }

  void _onKeypadPressed(String value) async {
    setState(() {
      if (_pin.length < 6) _pin += value;
    });

    if (_pin.length == 6) {
      final success = await ref.read(authStateProvider.notifier).verifyPin(_pin);
      if (success) {
        if (mounted) context.go('/dashboard');
      } else {
        setState(() {
          _isError = true;
          _pin = '';
        });
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) setState(() => _isError = false);
        });
      }
    }
  }

  void _onDeletePressed() {
    setState(() {
      if (_pin.isNotEmpty) {
        _pin = _pin.substring(0, _pin.length - 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Icon(
              Icons.lock_outline,
              size: 60,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Masukkan PIN',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Verifikasi PIN untuk membuka aplikasi',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                6,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < _pin.length
                        ? (_isError
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary)
                        : Colors.grey[300],
                  ),
                ),
              ),
            ),
            if (_isError)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  'PIN salah, coba lagi',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            const Spacer(),
            _buildKeypad(),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _tryBiometric,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.fingerprint, size: 20),
                  const SizedBox(width: 8),
                  const Text('Gunakan Biometrik'),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 3,
        childAspectRatio: 1.5,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 1; i <= 9; i++) _buildKeypadButton(i.toString()),
          const SizedBox(),
          _buildKeypadButton('0'),
          IconButton(
            onPressed: _onDeletePressed,
            icon: const Icon(Icons.backspace_outlined),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypadButton(String value) {
    return TextButton(
      onPressed: () => _onKeypadPressed(value),
      child: Text(
        value,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }
}
