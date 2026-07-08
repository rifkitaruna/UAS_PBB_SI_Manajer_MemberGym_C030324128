import 'package:flutter/material.dart';

import 'models/member.dart';
import 'services/member_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final MemberService _memberService = MemberService();
  List<Member> _members = [];
  Member? _currentUser;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final members = await _memberService.fetchMembers();
      if (!mounted) {
        return;
      }
      setState(() {
        _members = members;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _members = [];
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<Member?> _attemptLogin(String usernameOrEmail, String password) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final user = await _memberService.login(usernameOrEmail, password);
      if (!mounted) {
        return null;
      }
      if (user != null) {
        setState(() {
          _currentUser = user;
        });
        if (user.role == 'admin') {
          await _loadMembers();
        }
      }
      return user;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<Member?> _registerMember({
    required String username,
    required String name,
    required String address,
    required String email,
    required String phone,
    required String password,
  }) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final newMember = Member(
        id: '',
        username: username,
        name: name,
        address: address,
        email: email,
        phone: phone,
        password: password,
        role: 'pelanggan',
        tanggalDaftar: DateTime.now(),
        statusMembership: 'Nonaktif',
      );
      final created = await _memberService.register(newMember);
      if (created != null) {
        setState(() {
          _members.add(created);
          _currentUser = created;
        });
      }
      return created;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateMember(Member updatedMember) async {
    final isAdminEditing = _currentUser?.role == 'admin' && updatedMember.id != _currentUser?.id;
    if (isAdminEditing) {
      await _memberService.updateCustomer(
        updatedMember.id,
        {
          'name': updatedMember.name,
          'alamat': updatedMember.address,
          'no_hp': updatedMember.phone,
          'email': updatedMember.email,
          'status_membership': updatedMember.statusMembership,
          'jenis_paket': updatedMember.jenisPaket,
          'tanggal_kadaluarsa': updatedMember.tanggalKadaluarsa?.toIso8601String().substring(0, 10),
        },
      );
    } else {
      await _memberService.updateMe(
        name: updatedMember.name,
        address: updatedMember.address,
        phone: updatedMember.phone,
        email: updatedMember.email,
        password: updatedMember.password,
      );
    }
    setState(() {
      final index = _members.indexWhere((member) => member.id == updatedMember.id);
      if (index >= 0) {
        _members[index] = updatedMember;
      }
      if (_currentUser?.id == updatedMember.id) {
        _currentUser = updatedMember;
      }
    });
  }

  Future<void> _deleteMember(String memberId) async {
    await _memberService.deleteCustomer(memberId);
    setState(() {
      _members.removeWhere((member) => member.id == memberId);
      if (_currentUser?.id == memberId) {
        _currentUser = null;
      }
    });
  }

  Future<void> _addMemberByAdmin(Member member) async {
    final created = await _memberService.addCustomer(member);
    if (created != null) {
      setState(() {
        _members.add(created);
      });
    }
  }

  void _logout(BuildContext context) {
    setState(() {
      _currentUser = null;
    });
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => WelcomeScreen(
        onLoginPressed: () => navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => LoginScreen(
            onLogin: _attemptLogin,
            onBack: () => navigatorKey.currentState?.pop(),
            onLoginSuccess: (member) {
              setState(() {
                _currentUser = member;
              });
              navigatorKey.currentState?.pushReplacement(
                MaterialPageRoute(
                  builder: (_) => member.role == 'admin'
                      ? AdminDashboardScreen(
                          members: _members,
                          onDeleteMember: _deleteMember,
                          onAddMember: _addMemberByAdmin,
                          onUpdateMember: _updateMember,
                          onLogout: () => _logout(context),
                        )
                      : CustomerDashboardScreen(
                          member: member,
                          onLogout: () => _logout(context),
                          onUpdateProfile: _updateMember,
                        ),
                ),
              );
            },
          )),
        ),
        onRegisterPressed: () => navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => RegisterScreen(
            onRegister: _registerMember,
            onBack: () => navigatorKey.currentState?.pop(),
            onRegisterSuccess: (member) {
              navigatorKey.currentState?.pushReplacement(
                MaterialPageRoute(
                  builder: (_) => CustomerDashboardScreen(
                    member: member,
                    onLogout: () => _logout(context),
                    onUpdateProfile: _updateMember,
                  ),
                ),
              );
            },
          )),
        ),
      )),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Sistem Informasi Manajemen MemberGym',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3949AB)),
        useMaterial3: true,
      ),
      home: WelcomeScreen(
        onLoginPressed: () => navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => LoginScreen(
            onLogin: _attemptLogin,
            onBack: () => navigatorKey.currentState?.pop(),
            onLoginSuccess: (member) {
              setState(() {
                _currentUser = member;
              });
              navigatorKey.currentState?.pushReplacement(
                MaterialPageRoute(
                  builder: (_) => member.role == 'admin'
                      ? AdminDashboardScreen(
                          members: _members,
                          onDeleteMember: _deleteMember,
                          onAddMember: _addMemberByAdmin,
                          onUpdateMember: _updateMember,
                          onLogout: () => _logout(context),
                        )
                      : CustomerDashboardScreen(
                          member: member,
                          onLogout: () => _logout(context),
                          onUpdateProfile: _updateMember,
                        ),
                ),
              );
            },
          )),
        ),
        onRegisterPressed: () => navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => RegisterScreen(
            onRegister: _registerMember,
            onBack: () => navigatorKey.currentState?.pop(),
            onRegisterSuccess: (member) {
              navigatorKey.currentState?.pushReplacement(
                MaterialPageRoute(
                  builder: (_) => CustomerDashboardScreen(
                    member: member,
                    onLogout: () => _logout(context),
                    onUpdateProfile: _updateMember,
                  ),
                ),
              );
            },
          )),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onLoginPressed,
    required this.onRegisterPressed,
  });

  final VoidCallback onLoginPressed;
  final VoidCallback onRegisterPressed;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: isWide
                  ? Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF2FB),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.school, size: 56, color: Color(0xFF3949AB)),
                                SizedBox(height: 16),
                                Text(
                                  'Sistem Informasi Manajemen MemberGyn',
                                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF3949AB)),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Daftarkan member, Kelola Paket langganan bulanan, Dan pantau masa aktif anggota dari satu platform.',
                                  style: TextStyle(fontSize: 15, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: onLoginPressed,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF3949AB),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('Login', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: onRegisterPressed,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF3949AB),
                                    side: const BorderSide(color: Color(0xFF3949AB)),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('Daftar Akun Baru'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF2FB),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(Icons.school, size: 56, color: Color(0xFF3949AB)),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Sistem Informasi Manajemen MembberGym',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF3949AB)),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Daftarkan diri kamu, kelola keanggotaan UKM, dan pantau kegiatan dari satu platform terpadu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, color: Colors.grey),
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: onLoginPressed,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3949AB),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text('Login', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: onRegisterPressed,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF3949AB),
                              side: const BorderSide(color: Color(0xFF3949AB)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text('Daftar Akun Baru'),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onLogin,
    required this.onBack,
    required this.onLoginSuccess,
  });

  final Future<Member?> Function(String usernameOrEmail, String password) onLogin;
  final VoidCallback onBack;
  final ValueChanged<Member> onLoginSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF2FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF3949AB)),
          onPressed: widget.onBack,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.school, size: 64, color: Color(0xFF3949AB)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Sistem Informasi Manajemen MemberGym',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3949AB),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Masuk untuk mendaftar & mengelola keanggotaan UKM',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 15,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF3949AB)),
                          labelText: 'Email',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: Colors.grey),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: Color(0xFF3949AB), width: 2),
                          ),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Isi username atau email' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF3949AB)),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          labelText: 'Password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: Colors.grey),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: Color(0xFF3949AB), width: 2),
                          ),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Isi password' : null,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              final user = await widget.onLogin(
                                _usernameController.text,
                                _passwordController.text,
                              );
                              if (user != null) {
                                widget.onLoginSuccess(user);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Username/Email atau password salah')),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3949AB),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 2,
                          ),
                          child: const Text(
                            'MASUK',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: widget.onBack,
                        child: const Text(
                          'Belum punya akun? Daftar Sekarang',
                          style: TextStyle(
                            color: Color(0xFF3949AB),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onRegister,
    required this.onBack,
    required this.onRegisterSuccess,
  });

  final Future<Member?> Function({
    required String username,
    required String name,
    required String address,
    required String email,
    required String phone,
    required String password,
  }) onRegister;
  final VoidCallback onBack;
  final ValueChanged<Member> onRegisterSuccess;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email wajib diisi';
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi';
    }
    if (value.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'Username wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Alamat Lengkap', border: OutlineInputBorder()),
                maxLines: 2,
                validator: (value) => value == null || value.isEmpty ? 'Alamat wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                validator: _validateEmail,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'No. Handphone', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'No HP wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                validator: _validatePassword,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final created = await widget.onRegister(
                        username: _usernameController.text,
                        name: _nameController.text,
                        address: _addressController.text,
                        email: _emailController.text,
                        phone: _phoneController.text,
                        password: _passwordController.text,
                      );
                      if (created != null) {
                        widget.onRegisterSuccess(created);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Username atau email sudah terdaftar')),
                        );
                      }
                    }
                  },
                  child: const Text('Daftar Sekarang'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({
    super.key,
    required this.member,
    required this.onLogout,
    required this.onUpdateProfile,
  });

  final Member member;
  final VoidCallback onLogout;
  final Future<void> Function(Member) onUpdateProfile;

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.member.name);
    _addressController = TextEditingController(text: widget.member.address);
    _phoneController = TextEditingController(text: widget.member.phone);
    _emailController = TextEditingController(text: widget.member.email);
    _passwordController = TextEditingController(text: widget.member.password);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final updated = widget.member.copyWith(
      name: _nameController.text,
      address: _addressController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
    await widget.onUpdateProfile(updated);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Pelanggan'),
        actions: [
          IconButton(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Profil Saya', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _profileRow('Username', widget.member.username),
                    _profileRow('Nama', widget.member.name),
                    _profileRow('Alamat', widget.member.address),
                    _profileRow('Email', widget.member.email),
                    _profileRow('No HP', widget.member.phone),
                    _profileRow('Status', widget.member.statusMembership),
                    _profileRow('Paket', widget.member.jenisPaket ?? 'Belum Ambil Paket'),
                    _profileRow('Masa Aktif', widget.member.tanggalKadaluarsa != null 
                        ? '${widget.member.tanggalKadaluarsa!.year}-${widget.member.tanggalKadaluarsa!.month.toString().padLeft(2, '0')}-${widget.member.tanggalKadaluarsa!.day.toString().padLeft(2, '0')}' 
                        : '-'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Perbarui Data Profil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'Alamat', border: OutlineInputBorder()), maxLines: 2),
            const SizedBox(height: 12),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'No HP', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await _saveProfile();
                },
                child: const Text('Simpan Perubahan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.members,
    required this.onDeleteMember,
    required this.onAddMember,
    required this.onUpdateMember,
    required this.onLogout,
  });

  final List<Member> members;
  final Future<void> Function(String) onDeleteMember;
  final Future<void> Function(Member) onAddMember;
  final Future<void> Function(Member) onUpdateMember;
  final VoidCallback onLogout;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final TextEditingController _searchController;
  late List<Member> _filteredMembers;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredMembers = widget.members;
    _searchController.addListener(_filterMembers);
  }

  @override
  void didUpdateWidget(covariant AdminDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.members != widget.members) {
      _filterMembers();
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterMembers);
    _searchController.dispose();
    super.dispose();
  }

  void _filterMembers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMembers = widget.members.where((member) {
        final haystack = '${member.username} ${member.name}'.toLowerCase();
        return haystack.contains(query);
      }).toList();
    });
  }

  void _showMemberDialog({Member? existingMember}) {
    final usernameController = TextEditingController(text: existingMember?.username ?? '');
    final nameController = TextEditingController(text: existingMember?.name ?? '');
    final addressController = TextEditingController(text: existingMember?.address ?? '');
    final emailController = TextEditingController(text: existingMember?.email ?? '');
    final phoneController = TextEditingController(text: existingMember?.phone ?? '');
    final passwordController = TextEditingController(text: existingMember?.password ?? '');

    String selectedStatus = existingMember?.statusMembership ?? 'Nonaktif';
    String? selectedPaket = existingMember?.jenisPaket;

    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(existingMember == null ? 'Tambah Anggota' : 'Edit Anggota / Paket'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: usernameController, decoration: const InputDecoration(labelText: 'Username')),
                    TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama')),
                    TextField(controller: addressController, decoration: const InputDecoration(labelText: 'Alamat')),
                    TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
                    TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'No HP')),
                    TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'Password')),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: const InputDecoration(labelText: 'Status Keanggotaan', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                        DropdownMenuItem(value: 'Nonaktif', child: Text('Nonaktif')),
                        DropdownMenuItem(value: 'Expired', child: Text('Expired')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setStateDialog(() {
                            selectedStatus = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      value: selectedPaket,
                      decoration: const InputDecoration(labelText: 'Pilih Paket', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('Belum Ambil Paket')),
                        DropdownMenuItem(value: 'Harian', child: Text('Harian')),
                        DropdownMenuItem(value: 'Bulanan', child: Text('Bulanan (1 Bulan)')),
                        DropdownMenuItem(value: '3 Bulan', child: Text('Paket 3 Bulan')),
                        DropdownMenuItem(value: 'Tahunan', child: Text('Tahunan (12 Bulan)')),
                      ],
                      onChanged: (value) {
                        setStateDialog(() {
                          selectedPaket = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                ElevatedButton(
                  onPressed: () {
                    DateTime? hitungTanggalKadaluarsa;
                    if (selectedStatus == 'Aktif' && selectedPaket != null) {
                      final sekarang = DateTime.now();
                      if (selectedPaket == 'Harian') {
                        hitungTanggalKadaluarsa = sekarang.add(const Duration(days: 1));
                      } else if (selectedPaket == 'Bulanan') {
                        hitungTanggalKadaluarsa = DateTime(sekarang.year, sekarang.month + 1, sekarang.day);
                      } else if (selectedPaket == '3 Bulan') {
                        hitungTanggalKadaluarsa = DateTime(sekarang.year, sekarang.month + 3, sekarang.day);
                      } else if (selectedPaket == 'Tahunan') {
                        hitungTanggalKadaluarsa = DateTime(sekarang.year + 1, ClinicalOffsetMonth(sekarang.month), sekarang.day);
                      }
                    }

                    final member = existingMember?.copyWith(
                          username: usernameController.text,
                          name: nameController.text,
                          address: addressController.text,
                          email: emailController.text,
                          phone: phoneController.text,
                          password: passwordController.text,
                          statusMembership: selectedStatus,
                          jenisPaket: selectedPaket,
                          tanggalKadaluarsa: hitungTanggalKadaluarsa,
                        ) ??
                        Member(
                          id: 'M${(widget.members.length + 1).toString().padLeft(3, '0')}',
                          username: usernameController.text,
                          name: nameController.text,
                          address: addressController.text,
                          email: emailController.text,
                          phone: phoneController.text,
                          password: passwordController.text,
                          role: 'pelanggan',
                          tanggalDaftar: DateTime.now(),
                          statusMembership: selectedStatus,
                          jenisPaket: selectedPaket,
                          tanggalKadaluarsa: hitungTanggalKadaluarsa,
                        );
                    if (existingMember == null) {
                      widget.onAddMember(member);
                    } else {
                      widget.onUpdateMember(member);
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  int ClinicalOffsetMonth(int m) => m;

  Widget _memberInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Admin'),
        actions: [
          IconButton(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ringkasan Data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Total member terdaftar: ${widget.members.length}'),
                    Text('Member Aktif: ${widget.members.where((m) => m.statusMembership == 'Aktif').length}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Cari nama atau username',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(child: Text('ID', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(child: Text('Username', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(child: Text('Nama', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(child: Text('Paket', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(child: Text('Masa Aktif', style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width: 90, child: Text('Aksi', style: TextStyle(fontWeight: FontWeight.bold), textAlign: Center_Text())),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredMembers.length,
                itemBuilder: (context, index) {
                  final member = _filteredMembers[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 900;
                          final expStr = member.tanggalKadaluarsa != null 
                              ? '${member.tanggalKadaluarsa!.year}-${member.tanggalKadaluarsa!.month.toString().padLeft(2, '0')}-${member.tanggalKadaluarsa!.day.toString().padLeft(2, '0')}' 
                              : '-';
                          
                          return isNarrow
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _memberInfo('ID', member.id),
                                    _memberInfo('Username', member.username),
                                    _memberInfo('Nama', member.name),
                                    _memberInfo('Status', member.statusMembership),
                                    _memberInfo('Paket', member.jenisPaket ?? '-'),
                                    _memberInfo('Masa Aktif', expStr),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit, size: 18),
                                          onPressed: () => _showMemberDialog(existingMember: member),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                          onPressed: () => widget.onDeleteMember(member.id),
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                              : Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: Text(member.id)),
                                    Expanded(child: Text(member.username)),
                                    Expanded(child: Text(member.name)),
                                    Expanded(child: Text(member.statusMembership)),
                                    Expanded(child: Text(member.jenisPaket ?? '-')),
                                    Expanded(child: Text(expStr)),
                                    SizedBox(
                                      width: 90,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit, size: 18),
                                            onPressed: () => _showMemberDialog(existingMember: member),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                            onPressed: () => widget.onDeleteMember(member.id),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMemberDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
TextAlign Center_Text() => TextAlign.center;