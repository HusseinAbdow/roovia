import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/house_service.dart';

class UserProfileScreen extends StatelessWidget {
  static const _darkGreen = Color(0xFF0B3D2E);
  static const _surfaceGreen = Color(0xFFE9F7EE);

  final String userId;

  const UserProfileScreen({super.key, required this.userId});

  /// Phase 2D.13H.4: display name from the public profile only. Valid name
  /// -> trimmed name; missing/invalid -> 'Member'. Never derived from email.
  @visibleForTesting
  static String resolveDisplayName(Map<String, dynamic>? data) {
    final name = data?['name'];
    if (name is String && name.trim().isNotEmpty) {
      return name.trim();
    }
    return HouseService.missingProfileDisplayName;
  }

  /// Phase 2D.13H.4: username badge from the public profile only. Returns
  /// '@username' when a valid, non-empty username exists, otherwise ''
  /// (badge hidden). Never fabricated; the unknown-placeholder badge is
  /// never rendered.
  @visibleForTesting
  static String resolveUsernameBadge(Map<String, dynamic>? data) {
    final username = data?['username'];
    if (username is String) {
      final cleaned = username.trim();
      if (cleaned.isNotEmpty &&
          !cleaned.contains(' ') &&
          !cleaned.contains('@')) {
        return '@$cleaned';
      }
    }
    return '';
  }

  /// Phase 2D.13H.4: avatar URL from the public profile only. Empty or
  /// non-string values fall back to the existing initials placeholder.
  @visibleForTesting
  static String resolveAvatarUrl(Map<String, dynamic>? data) {
    final url = data?['profileImageUrl'];
    if (url is String) {
      return url.trim();
    }
    return '';
  }

  /// Phase 2D.13H.4: bio from the public profile only. Empty or non-string
  /// values fall back to the existing empty state ('No bio yet').
  @visibleForTesting
  static String resolveBio(Map<String, dynamic>? data) {
    final bio = data?['bio'];
    if (bio is String) {
      return bio.trim();
    }
    return '';
  }

  String _toSafeString(dynamic value) {
    if (value is String) {
      return value.trim();
    }
    return '';
  }

  String _buildInitials(String name, String username, String fallback) {
    final source = name.isNotEmpty ? name : (username.isNotEmpty ? username : fallback);
    final parts = source
        .split(RegExp(r'\s+'))
        .where((part) => part.trim().isNotEmpty)
        .map((part) => part.trim())
        .toList();

    if (parts.isEmpty) {
      return 'U';
    }

    if (parts.length == 1) {
      final part = parts.first;
      return part.length >= 2 ? part.substring(0, 2).toUpperCase() : part[0].toUpperCase();
    }

    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Member Profile')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        // Phase 2D.13H.4: cross-user display data comes only from the public
        // user_profiles/{uid} projection; the private users/{uid} document
        // is never read and never used as a fallback.
        stream: FirebaseFirestore.instance
            .collection('user_profiles')
            .doc(userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: _darkGreen),
                  SizedBox(height: 12),
                  Text('Loading profile...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Could not load profile right now.', textAlign: TextAlign.center),
              ),
            );
          }

          final data = snapshot.data?.data();
          if (data == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('User profile not found.', textAlign: TextAlign.center),
              ),
            );
          }

          final name = _toSafeString(data['name']);
          final username = _toSafeString(data['username']);
          final displayName = resolveDisplayName(data);
          final usernameBadge = resolveUsernameBadge(data);
          final profileImageUrl = resolveAvatarUrl(data);
          final bio = resolveBio(data);
          final initials = _buildInitials(name, username, userId);
          final fallbackAvatar = CircleAvatar(
            radius: 52,
            backgroundColor: _surfaceGreen,
            child: Text(
              initials,
              style: const TextStyle(color: _darkGreen, fontWeight: FontWeight.w800, fontSize: 26),
            ),
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(color: Color(0x14000000), blurRadius: 22, offset: Offset(0, 12)),
                  ],
                ),
                child: Column(
                  children: [
                    profileImageUrl.isNotEmpty
                        ? CircleAvatar(
                            radius: 52,
                            backgroundColor: _surfaceGreen,
                            child: ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: profileImageUrl,
                                width: 104,
                                height: 104,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: _darkGreen,
                                  ),
                                ),
                                errorWidget: (context, url, error) => fallbackAvatar,
                              ),
                            ),
                          )
                        : fallbackAvatar,
                    const SizedBox(height: 14),
                    Text(
                      displayName,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: _darkGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (usernameBadge.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        usernameBadge,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _darkGreen.withValues(alpha: 0.62),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 10)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bio',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: _darkGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bio.isEmpty ? 'No bio yet' : bio,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: _darkGreen.withValues(alpha: 0.72),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
