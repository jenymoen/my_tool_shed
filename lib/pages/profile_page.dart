import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/community_member.dart';
import 'package:my_tool_shed/pages/settings_page.dart';
import 'package:my_tool_shed/services/auth_service.dart';
import 'package:my_tool_shed/services/community_service.dart';
import '../utils/ad_constants.dart';
import '../widgets/ad_banner_widget.dart';
import '../widgets/app_drawer.dart';
import '../widgets/member_avatar.dart';

class ProfilePage extends StatefulWidget {
  final Function(Locale) onLocaleChanged;
  const ProfilePage({super.key, required this.onLocaleChanged});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  final CommunityService _communityService = CommunityService();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  User? _currentUser;
  CommunityMember? _loadedMember;
  bool _isLoading = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _currentUser = _authService.currentUser;
    if (_currentUser != null) {
      _nameController.text = _currentUser!.displayName ?? '';
      _loadFirestoreProfile(_currentUser!.uid);
    }
  }

  Future<void> _loadFirestoreProfile(String uid) async {
    try {
      final member = await _communityService.getCommunityMember(uid);
      if (member != null && mounted) {
        setState(() {
          _loadedMember = member;
          if (_nameController.text.trim().isEmpty) {
            _nameController.text = member.name;
          }
          _phoneController.text = member.phone ?? '';
          _addressController.text = member.address ?? '';
          _bioController.text = member.bio ?? '';
        });
      }
    } catch (_) {}
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentUser == null) return;

    final l10n = AppLocalizations.of(context)!;
    final newName = _nameController.text.trim();
    final newPhone = _phoneController.text.trim();
    final newAddress = _addressController.text.trim();
    final newBio = _bioController.text.trim();

    setState(() => _isLoading = true);
    try {
      await _currentUser!.updateDisplayName(newName);

      final existingMember = _loadedMember ??
          await _communityService.getCommunityMember(_currentUser!.uid);
      final updatedMember = (existingMember ??
              CommunityMember(
                id: _currentUser!.uid,
                name: newName,
                email: _currentUser!.email,
                photoUrl: _currentUser!.photoURL,
              ))
          .copyWith(
        name: newName,
        email: _currentUser!.email,
        photoUrl: _currentUser!.photoURL,
        phone: newPhone.isEmpty ? null : newPhone,
        address: newAddress.isEmpty ? null : newAddress,
        bio: newBio.isEmpty ? null : newBio,
      );
      await _communityService.updateCommunityMember(updatedMember);
      _loadedMember = updatedMember;

      await _authService.refreshCurrentUser();
      _currentUser = _authService.currentUser;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileUpdatedSuccess)),
        );
        setState(() {
          _nameController.text = _currentUser?.displayName ?? newName;
        });
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.errorUpdatingProfile(e.message ?? e.code)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorUpdatingProfile('$e'))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final photoUrl = _currentUser?.photoURL;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(l10n.myProfile),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      SettingsPage(onLocaleChanged: widget.onLocaleChanged),
                ),
              );
            },
          ),
        ],
      ),
      drawer: AppDrawer(onLocaleChanged: widget.onLocaleChanged),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(
                          child: MemberAvatar(
                            photoUrl: photoUrl,
                            fallbackInitial: _nameController.text.isNotEmpty
                                ? _nameController.text
                                : _currentUser?.displayName,
                            radius: 48,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.emailValue(
                            _currentUser?.email ?? l10n.notAvailable,
                          ),
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: l10n.fullName,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.pleaseEnterFullName;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phoneController,
                          decoration: InputDecoration(
                            labelText: l10n.phone,
                            hintText: l10n.enterYourPhone,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.phone_outlined),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _addressController,
                          decoration: InputDecoration(
                            labelText: l10n.address,
                            hintText: l10n.enterYourAddress,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.location_on_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _bioController,
                          decoration: InputDecoration(
                            labelText: l10n.bio,
                            hintText: l10n.tellUsAboutYourself,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.info_outline),
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 24),
                        _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : FilledButton.icon(
                                icon: const Icon(Icons.save),
                                label: Text(l10n.saveProfile),
                                onPressed: _updateProfile,
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16.0),
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          AdBannerWidget(
            adUnitId: AdConstants.getAdUnitId(
              AdConstants.profileBannerAdUnitId,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    super.dispose();
  }
}
