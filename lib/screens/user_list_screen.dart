import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user.dart';
import '../viewmodels/user_view_model.dart';
import '../widgets/avatar_image.dart';
import 'user_detail_screen.dart';

class UserListScreen extends ConsumerStatefulWidget {
  const UserListScreen({super.key});

  @override
  ConsumerState<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends ConsumerState<UserListScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _avatarController = TextEditingController();

  UserModel? _editingUser;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _cancelEdit, // Resets form for new entry
            tooltip: 'Thêm mới',
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape = constraints.maxWidth >= constraints.maxHeight;

            return Padding(
              padding: const EdgeInsets.all(12),
              child: isLandscape
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 4,
                          child: SingleChildScrollView(
                            child: _buildForm(),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 6,
                          child: _buildUserList(
                            users: state.items,
                            isLandscape: isLandscape,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: <Widget>[
                        _buildForm(),
                        const SizedBox(height: 12),
                        Expanded(
                          child: _buildUserList(
                            users: state.items,
                            isLandscape: isLandscape,
                          ),
                        ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextFormField(
            key: const Key('input_fullname'),
            controller: _fullNameController,
            decoration: const InputDecoration(
              labelText: 'Họ và tên',
              hintText: 'Nhập họ và tên',
              border: OutlineInputBorder(),
            ),
            validator: _validateFullName,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('input_email'),
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'example@gmail.com',
              border: OutlineInputBorder(),
            ),
            validator: _validateEmail,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('input_avatar'),
            controller: _avatarController,
            readOnly: true,
            decoration: InputDecoration(
              labelText: 'Avatar',
              hintText: 'Chọn ảnh',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                key: const Key('btn_pick_avatar'),
                onPressed: _showAvatarPicker,
                icon: const Icon(Icons.image_search),
                tooltip: 'Chọn ảnh',
              ),
            ),
            validator: _validateAvatar,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            key: const Key('btn_add_user'),
            onPressed: _handleSubmit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(_editingUser == null ? 'ADD USER' : 'UPDATE USER'),
          ),
          if (_editingUser != null) ...<Widget>[
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('btn_cancel_edit'),
              onPressed: _cancelEdit,
              child: const Text('CANCEL'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUserList({
    required List<UserModel> users,
    required bool isLandscape,
  }) {
    return GridView.builder(
      key: const Key('user_list'),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isLandscape ? 2 : 1,
        mainAxisExtent: 90,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          child: InkWell(
            key: Key('user_item_${user.id}'),
            onTap: () => _openDetail(user),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: <Widget>[
                  AvatarImage(
                    key: Key('user_item_avatar_${user.id}'),
                    avatar: user.avatar,
                    radius: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          user.fullName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          user.email,
                          style: TextStyle(color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('user_item_edit_${user.id}'),
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _startEdit(user),
                    tooltip: 'Sửa',
                  ),
                  IconButton(
                    key: Key('user_item_delete_${user.id}'),
                    icon: const Icon(Icons.delete, size: 20),
                    onPressed: () => _confirmDelete(user),
                    tooltip: 'Xoá',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Họ và tên không được để trống';
    }
    if (value.trim().length < 2) {
      return 'Họ và tên tối thiểu 2 ký tự';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email không đúng định dạng';
    }
    final emailRegExp =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegExp.hasMatch(value.trim())) {
      return 'Email không đúng định dạng';
    }
    return null;
  }

  String? _validateAvatar(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng chọn ảnh đại diện';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      if (_editingUser != null) {
        _fullNameController.clear();
        _avatarController.clear();
        setState(() {});
      }
      return;
    }

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final avatar = _avatarController.text.trim();

    final notifier = ref.read(userViewModelProvider.notifier);

    if (_editingUser == null) {
      await notifier.addUser(
        fullName: fullName,
        email: email,
        avatar: avatar,
      );
    } else {
      final updatedUser = _editingUser!.copyWith(
        fullName: fullName,
        email: email,
        avatar: avatar,
      );
      await notifier.updateUser(updatedUser);
    }

    _cancelEdit();
  }

  void _showAvatarPicker() async {
    final picker = ImagePicker();

    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const ListTile(
                title: Text('Chọn ảnh đại diện',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Chọn từ thư viện'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 512,
                    maxHeight: 512,
                  );
                  if (image != null) {
                    if (kIsWeb) {
                      final bytes = await image.readAsBytes();
                      final base64String = base64Encode(bytes);
                      final dataUrl = 'data:image/${image.name.split('.').last};base64,$base64String';
                      setState(() {
                        _avatarController.text = dataUrl;
                      });
                    } else {
                      setState(() {
                        _avatarController.text = image.path;
                      });
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Chụp ảnh mới'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                    maxWidth: 512,
                    maxHeight: 512,
                  );
                  if (image != null) {
                    if (kIsWeb) {
                      final bytes = await image.readAsBytes();
                      final base64String = base64Encode(bytes);
                      final dataUrl = 'data:image/${image.name.split('.').last};base64,$base64String';
                      setState(() {
                        _avatarController.text = dataUrl;
                      });
                    } else {
                      setState(() {
                        _avatarController.text = image.path;
                      });
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.image),
                title: const Text('Ảnh mặc định'),
                onTap: () {
                  setState(() {
                    _avatarController.text = defaultAvatarPath;
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _startEdit(UserModel user) {
    setState(() {
      _editingUser = user;
      _fullNameController.text = user.fullName;
      _emailController.text = user.email;
      _avatarController.text = user.avatar;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingUser = null;
      _fullNameController.clear();
      _emailController.clear();
      _avatarController.clear();
      _formKey.currentState?.reset();
    });
  }

  Future<void> _confirmDelete(UserModel user) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          key: const Key('delete_confirm_dialog'),
          title: const Text('Xác nhận xóa'),
          content: Text('Bạn có chắc chắn muốn xóa ${user.fullName}?'),
          actions: <Widget>[
            TextButton(
              key: const Key('btn_cancel_delete'),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Huỷ'),
            ),
            TextButton(
              key: const Key('btn_confirm_delete'),
              onPressed: () async {
                await ref
                    .read(userViewModelProvider.notifier)
                    .deleteUser(user.id);
                if (mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Xoá'),
            ),
          ],
        );
      },
    );
  }

  void _openDetail(UserModel user) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserDetailScreen(user: user),
      ),
    );
  }
}
