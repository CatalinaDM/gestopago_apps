import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';

class WebServiceLogoImage extends StatelessWidget {
  final String? dataUri;
  final String serviceName;
  final double size;

  const WebServiceLogoImage({
    super.key,
    this.dataUri,
    required this.serviceName,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    if (dataUri != null && dataUri!.contains(',')) {
      try {
        final b64 = dataUri!.split(',')[1];
        if (b64.isNotEmpty) {
          final bytes = base64Decode(b64);
          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.contain,
              errorBuilder: (ctx, err, stack) => _buildFallback(),
            ),
          );
        }
      } catch (_) {}
    }
    return _buildFallback();
  }

  Widget _buildFallback() {
    final initials = serviceName.trim().isNotEmpty
        ? serviceName.trim().substring(0, serviceName.trim().length >= 2 ? 2 : 1).toUpperCase()
        : 'GP';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.38,
        ),
      ),
    );
  }
}

