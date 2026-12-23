import 'package:dalm/core/widgets/dalm_spinner.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class LoginAppleButton extends StatelessWidget {
  const LoginAppleButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(14 / (56 * 0.43))),
            child: SignInWithAppleButton(
              onPressed: isLoading ? null : onPressed,
              text: context.l10n.authLoginAppleButton,
              height: 56,
              style: SignInWithAppleButtonStyle.black,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
            ),
          ),
          if (isLoading)
            const Positioned.fill(
              child: ColoredBox(
                color: Colors.black,
                child: Center(child: DalmSpinner(color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}
