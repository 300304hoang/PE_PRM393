import 'package:flutter/material.dart';

import '../models/user.dart';
import '../widgets/avatar_image.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({
    super.key,
    required this.user,
  });

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Detail'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: AvatarImage(
                  key: const Key('detail_avatar'),
                  avatar: user.avatar,
                  radius: 80, // Larger avatar as seen in image
                ),
              ),
              const SizedBox(height: 40),
              
              const Text(
                'ID',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                '${user.id}',
                key: const Key('detail_id'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              const Text(
                'Fullname',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                user.fullName,
                key: const Key('detail_fullname'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              const Text(
                'Email',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                user.email,
                key: const Key('detail_email'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
