import 'dart:io';
import 'package:est1/providers/user_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:est1/utils/constants/sizes.dart';

class AppProfileScreenConseiller extends StatefulWidget {
  const AppProfileScreenConseiller({super.key});

  @override
  _AppProfileScreenConseillerState createState() => _AppProfileScreenConseillerState();
}

class _AppProfileScreenConseillerState extends State<AppProfileScreenConseiller> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  File? _profileImage;
  late Future<Map<String, dynamic>> _profileData;
  bool _isPickingImage = false; // Variable to track if image picker is active

  @override
  void initState() {
    super.initState();
    _profileData = _loadProfile();
  }

  Future<Map<String, dynamic>> _loadProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final data = await UserService().getUser(token);
    _nameController.text = data['user']['name'] ?? '';
    _emailController.text = data['user']['email'] ?? '';
    _phoneNumberController.text = data['details']['phone_number'] ?? '';
    _genderController.text = data['details']['gender'] ?? '';
    _dobController.text = data['details']['date_of_birth'] ?? '';
    return data;
  }

  Future<void> _updateProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final data = {
      'name': _nameController.text,
      'email': _emailController.text,
      'phone_number': _phoneNumberController.text,
      'gender': _genderController.text,
      'date_of_birth': _dobController.text,
    };
    final success = await UserService().updateUser(token, data);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profile updated successfully')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update profile')));
    }
  }

  Future<void> _pickImage() async {
    if (_isPickingImage) return; // If already picking an image, return immediately
    setState(() {
      _isPickingImage = true; // Set the flag to true when starting image picking
    });
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile;
    try {
      pickedFile = await picker.pickImage(source: ImageSource.gallery);
    } catch (e) {
      print('Image picker error: $e');
      setState(() {
        _isPickingImage = false; // Reset the flag if picking image fails
      });
      return;
    }

    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile!.path);
      });

      try {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token') ?? '';

        if (token.isEmpty) {
          throw Exception('Token is missing');
        }

        bool success = await UserService().updateProfilePhoto(token, _profileImage!);

        if (success) {
          setState(() {
            _profileData = _loadProfile();
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Profile photo updated successfully'),
          ));
        } else {
          throw Exception('Failed to update profile photo on the server');
        }
      } catch (error) {
        print('Failed to update profile photo: $error'); // Debug statement
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to update profile photo'),
          backgroundColor: Colors.red,
        ));
      }
    } else {
      print('No image selected');
    }

    setState(() {
      _isPickingImage = false; // Reset the flag after picking image
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (selectedDate != null) {
      setState(() {
        _dobController.text = "${selectedDate.toLocal()}".split(' ')[0];
      });
    }
  }

  ImageProvider _getProfileImage(String? profilePhotoUrl) {
    if (_profileImage != null) {
      return FileImage(_profileImage!);
    } else if (profilePhotoUrl != null && profilePhotoUrl.isNotEmpty) {
      if (Uri.parse(profilePhotoUrl).isAbsolute) {
        return CachedNetworkImageProvider(profilePhotoUrl);
      } else {
        return AssetImage('assets/images/users-icon.jpg');
      }
    } else {
      return AssetImage('assets/images/users-icon.jpg');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profileData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return Center(child: Text('No profile data found'));
          } else {
            final profile = snapshot.data!;
            final profilePhotoUrl = profile['user']['profile_photo_url'] ?? '';
            final profileImage = _getProfileImage(profilePhotoUrl);

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.defaultSpace),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundImage: profileImage,
                            onBackgroundImageError: (_, __) {
                              setState(() {
                                _getProfileImage(profilePhotoUrl);
                              });
                            },
                          ),
                          TextButton(
                            onPressed: _pickImage,
                            child: const Text('Change Profile Picture'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    const Text('Profile Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    const Text('Personal Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    TextField(
                      controller: _phoneNumberController,
                      decoration: InputDecoration(labelText: 'Phone Number'),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    TextField(
                      controller: _genderController,
                      decoration: InputDecoration(labelText: 'Gender'),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    TextField(
                      controller: _dobController,
                      decoration: InputDecoration(
                        labelText: 'Date of Birth',
                        suffixIcon: IconButton(
                          icon: Icon(Icons.calendar_today),
                          onPressed: () => _selectDate(context),
                        ),
                      ),
                      readOnly: true,
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _updateProfile,
                        child: const Text('Update Profile'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
