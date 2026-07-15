import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

const defaultAvatarPath = 'assets/default_avatar.jpg';

class AvatarImage extends StatelessWidget {
  const AvatarImage({
    super.key,
    this.avatar,
    this.radius = 24,
  });

  final String? avatar;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final value = avatar?.trim() ?? '';
    
    // Case 1: Empty or explicit default asset
    if (value.isEmpty || value == defaultAvatarPath) {
      return _buildCircleAvatar(
        Image.asset(
          defaultAvatarPath,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
        ),
      );
    }

    // Case 2: Base64 data (used for persistence on Web)
    if (value.startsWith('data:image')) {
      try {
        final base64String = value.split(',').last;
        final bytes = base64Decode(base64String);
        return _buildCircleAvatar(
          Image.memory(
            bytes,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
          ),
        );
      } catch (e) {
        return _AvatarPlaceholder(radius: radius);
      }
    }

    // Case 3: Web platform (standard URLs)
    if (kIsWeb) {
      return _buildCircleAvatar(
        Image.network(
          value,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
        ),
      );
    }

    // Case 4: Mobile/Desktop File paths
    if (value.startsWith('/') || value.contains(':\\') || value.contains(':/')) {
      final file = File(value);
      if (file.existsSync()) {
        return _buildCircleAvatar(
          Image.file(
            file,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
          ),
        );
      }
    }

    // Fallback for everything else
    return _AvatarPlaceholder(radius: radius);
  }

  Widget _buildCircleAvatar(Widget child) {
    return CircleAvatar(
      radius: radius,
      child: ClipOval(child: child),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      color: Theme.of(context).colorScheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        size: radius,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
