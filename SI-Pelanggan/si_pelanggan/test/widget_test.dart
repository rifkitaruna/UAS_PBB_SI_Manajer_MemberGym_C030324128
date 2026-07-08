import 'package:flutter/material.dart';

import 'models/member.dart';
import 'models/product.dart';
import 'models/order.dart';
import 'services/member_service.dart';
import 'services/product_service.dart';
import 'services/order_service.dart';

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
  final ProductService _productService = ProductService();
  final OrderService _orderService = OrderService();
  
  List<Member> _members = [];
  List<Product> _products = [];
  List<OrderItem> _cart = [];
  List<Order> _orders = [];
  Member? _currentUser;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final products = await _productService.fetchProducts();
      if (mounted) {
        setState(() {
          _products = products;
        });
      }
    } catch (_) {}
    finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadMembers() async {
    try {
      final members = await _memberService.fetchMembers();
      if (mounted) {
        setState(() {
          _members = members;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _members = [];
        });
      }
    }
  }

  Future<void> _loadCustomerOrders() async {
    if (_currentUser == null) return;
    try {
      final orders = await _orderService.fetchMyOrders();
      if (mounted) {
        setState(() {
          _orders = orders;
        });
      }
    } catch (_) {}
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
          _cart.clear();
        });
        if (user.role == 'admin') {
          await _loadMembers();
        } else {
          await _loadCustomerOrders();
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
      );
      final created = await _memberService.register(newMember);
      if (created != null) {
        setState(() {
          _members.add(created);
          _currentUser = created;
          _cart.clear();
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

  void _addToCart(Product product, int quantity) {
    setState(() {
      final existingIndex = _cart.indexWhere((item) => item.product.id == product.id);
      if (existingIndex >= 0) {
        _cart[existingIndex].quantity += quantity;
      } else {
        _cart.add(OrderItem(
          product: product,
          quantity: quantity,
          pricePerUnit: product.price,
        ));
      }
    });
  }

  void _removeFromCart(String productId) {
    setState(() {
      _cart.removeWhere((item) => item.product.id == productId);
    });
  }

  void _updateCartQuantity(String productId, int quantity) {
    setState(() {
      final item = _cart.firstWhere((item) => item.product.id == productId);
      if (quantity > 0) {
        item.quantity = quantity;
      }
    });
  }

  Future<void> _checkout(String deliveryAddress, String phoneNumber, String notes) async {
    if (_cart.isEmpty) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final items = _cart.map((item) => {
        'product_id': item.product.id,
        'quantity': item.quantity,
        'price_per_unit': item.pricePerUnit,
      }).toList();

      final order = await _orderService.createOrder(
        items: items,
        deliveryAddress: deliveryAddress,
        phoneNumber: phoneNumber,
        notes: notes,
      );

      if (!mounted) return;

      if (order != null) {
        setState(() {
          _orders.add(order);
          _cart.clear();
        });
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          const SnackBar(content: Text('Pesanan berhasil dibuat!')),
        );
        navigatorKey.currentState?.pop();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _logout(BuildContext context) {
    setState(() {
      _currentUser = null;
      _cart.clear();
      _orders.clear();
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
                          products: _products,
                          cart: _cart,
                          orders: _orders,
                          onLogout: () => _logout(context),
                          onUpdateProfile: _updateMember,
                          onAddToCart: _addToCart,
                          onRemoveFromCart: _removeFromCart,
                          onUpdateCartQuantity: _updateCartQuantity,
                          onCheckout: _checkout,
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
                    products: _products,
                    cart: _cart,
                    orders: _orders,
                    onLogout: () => _logout(context),
                    onUpdateProfile: _updateMember,
                    onAddToCart: _addToCart,
                    onRemoveFromCart: _removeFromCart,
                    onUpdateCartQuantity: _updateCartQuantity,
                    onCheckout: _checkout,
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
      title: 'ShopHub - Belanja Online',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF FF6B35)),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          elevation: 2,
          backgroundColor: Color(0xFFFF6B35),
          foregroundColor: Colors.white,
        ),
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
                          products: _products,
                          cart: _cart,
                          orders: _orders,
                          onLogout: () => _logout(context),
                          onUpdateProfile: _updateMember,
                          onAddToCart: _addToCart,
                          onRemoveFromCart: _removeFromCart,
                          onUpdateCartQuantity: _updateCartQuantity,
                          onCheckout: _checkout,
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
                    products: _products,
                    cart: _cart,
                    orders: _orders,
                    onLogout: () => _logout(context),
                    onUpdateProfile: _updateMember,
                    onAddToCart: _addToCart,
                    onRemoveFromCart: _removeFromCart,
                    onUpdateCartQuantity: _updateCartQuantity,
                    onCheckout: _checkout,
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

// ============ WELCOME SCREEN ============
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
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFFF6B35).withAlpha(50),
                                  Color(0xFFFFA500).withAlpha(30),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.shopping_bag, size: 64, color: Color(0xFFFF6B35)),
                                SizedBox(height: 24),
                                Text(
                                  'ShopHub',
                                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFFFF6B35)),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Belanja Online Terpercaya',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Temukan ribuan produk pilihan dengan harga terbaik. Belanja sekarang dan dapatkan penawaran menarik setiap hari!',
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
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    backgroundColor: const Color(0xFFFF6B35),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('Login', style: TextStyle(fontSize: 16, color: Colors.white)),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: onRegisterPressed,
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    side: const BorderSide(color: Color(0xFFFF6B35), width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('Daftar Sekarang', style: TextStyle(fontSize: 16, color: Color(0xFFFF6B35))),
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
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFFF6B35).withAlpha(50),
                                Color(0xFFFFA500).withAlpha(30),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(Icons.shopping_bag, size: 64, color: Color(0xFFFF6B35)),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'ShopHub',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFFF6B35)),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Belanja Online Terpercaya',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Temukan ribuan produk pilihan dengan harga terbaik. Belanja sekarang dan dapatkan penawaran menarik!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: onLoginPressed,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: const Color(0xFFFF6B35),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text('Login', style: TextStyle(fontSize: 16, color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: onRegisterPressed,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(color: Color(0xFFFF6B35), width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text('Daftar Sekarang', style: TextStyle(fontSize: 16, color: Color(0xFFFF6B35))),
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

// ============ LOGIN SCREEN ============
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Masuk ke ShopHub'),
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
              const SizedBox(height: 20),
              const Icon(Icons.shopping_bag, size: 64, color: Color(0xFFFF6B35)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _usernameController,
                decoration: InputDecoration(
                  labelText: 'Username / Email',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Isi username atau email' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Isi password' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: const Color(0xFFFF6B35),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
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
                  child: const Text('Masuk', style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============ REGISTER SCREEN ============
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
        title: const Text('Daftar Akun Baru'),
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
              const SizedBox(height: 12),
              const Icon(Icons.shopping_bag, size: 48, color: Color(0xFFFF6B35)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _usernameController,
                decoration: InputDecoration(
                  labelText: 'Username',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Username wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Alamat Lengkap',
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                maxLines: 2,
                validator: (value) => value == null || value.isEmpty ? 'Alamat wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: _validateEmail,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'No. Handphone',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'No HP wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: _validatePassword,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: const Color(0xFFFF6B35),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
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
                  child: const Text('Daftar Sekarang', style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============ CUSTOMER DASHBOARD SCREEN (E-COMMERCE) ============
class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({
    super.key,
    required this.member,
    required this.products,
    required this.cart,
    required this.orders,
    required this.onLogout,
    required this.onUpdateProfile,
    required this.onAddToCart,
    required this.onRemoveFromCart,
    required this.onUpdateCartQuantity,
    required this.onCheckout,
  });

  final Member member;
  final List<Product> products;
  final List<OrderItem> cart;
  final List<Order> orders;
  final VoidCallback onLogout;
  final Future<void> Function(Member) onUpdateProfile;
  final Function(Product, int) onAddToCart;
  final Function(String) onRemoveFromCart;
  final Function(String, int) onUpdateCartQuantity;
  final Future<void> Function(String, String, String) onCheckout;

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  final List<String> _categories = ['Semua', 'Elektronik', 'Pakaian', 'Makanan', 'Buku'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Product> _getFilteredProducts() {
    var filtered = widget.products;
    
    if (_selectedCategory != 'Semua') {
      filtered = filtered.where((p) => p.category == _selectedCategory).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) => 
        p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        p.description.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    return filtered;
  }

  double _getCartTotal() {
    return widget.cart.fold(0, (sum, item) => sum + item.subtotal);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ShopHub'),
        centerTitle: false,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => _tabController.animateTo(1),
              ),
              if (widget.cart.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${widget.cart.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Berbelanja
          _buildShoppingTab(),
          // Tab 2: Keranjang
          _buildCartTab(),
          // Tab 3: Profil & Riwayat
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          children: [
            Expanded(
              child: TabBar(
                controller: _tabController,
                labelColor: const Color(0xFFFF6B35),
                unselectedLabelColor: Colors.grey,
                indicatorColor: const Color(0xFFFF6B35),
                tabs: const [
                  Tab(icon: Icon(Icons.store), text: 'Toko'),
                  Tab(icon: Icon(Icons.shopping_cart), text: 'Keranjang'),
                  Tab(icon: Icon(Icons.person), text: 'Profil'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShoppingTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Cari produk...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = _selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                        backgroundColor: Colors.grey[200],
                        selectedColor: const Color(0xFFFF6B35),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _getFilteredProducts().isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_bag, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text('Produk tidak ditemukan', style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: _getFilteredProducts().length,
                  itemBuilder: (context, index) {
                    final product = _getFilteredProducts()[index];
                    return _buildProductCard(product);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildProductCard(Product product) {
    return GestureDetector(
      onTap: () => _showProductDetail(product),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  image: product.imageUrl.isNotEmpty
                      ? DecorationImage(image: NetworkImage(product.imageUrl), fit: BoxFit.cover)
                      : null,
                ),
                child: product.imageUrl.isEmpty
                    ? Center(
                        child: Icon(Icons.image, size: 48, color: Colors.grey[400]),
                      )
                    : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFFFF6B35),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: product.stock > 0
                          ? () {
                              widget.onAddToCart(product, 1);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${product.name} ditambahkan ke keranjang'),
                                  duration: const Duration(milliseconds: 800),
                                ),
                              );
                            }
                          : null,
                      child: Text(
                        product.stock > 0 ? 'Beli' : 'Stok Habis',
                        style: const TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProductDetail(Product product) {
    showDialog(
      context: context,
      builder: (context) => ProductDetailDialog(
        product: product,
        onAddToCart: (quantity) {
          widget.onAddToCart(product, quantity);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${product.name} ditambahkan ke keranjang ($quantity item)')),
          );
        },
      ),
    );
  }

  Widget _buildCartTab() {
    if (widget.cart.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Keranjang kosong', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.store),
              label: const Text('Mulai Belanja'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B35),
                foregroundColor: Colors.white,
              ),
              onPressed: () => _tabController.animateTo(0),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.cart.length,
            itemBuilder: (context, index) {
              final item = widget.cart[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                          image: item.product.imageUrl.isNotEmpty
                              ? DecorationImage(image: NetworkImage(item.product.imageUrl), fit: BoxFit.cover)
                              : null,
                        ),
                        child: item.product.imageUrl.isEmpty
                            ? Icon(Icons.image, color: Colors.grey[400])
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rp ${item.pricePerUnit.toStringAsFixed(0)}',
                              style: const TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  iconSize: 20,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: item.quantity > 1
                                      ? () => widget.onUpdateCartQuantity(item.product.id, item.quantity - 1)
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  iconSize: 20,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () => widget.onUpdateCartQuantity(item.product.id, item.quantity + 1),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  iconSize: 20,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () => widget.onRemoveFromCart(item.product.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            border: Border(top: BorderSide(color: Colors.grey[300]!)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal:'),
                  Text(
                    'Rp ${_getCartTotal().toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B35),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => _showCheckoutDialog(),
                  child: const Text('Lanjut ke Checkout', style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showCheckoutDialog() {
    final addressController = TextEditingController(text: widget.member.address);
    final phoneController = TextEditingController(text: widget.member.phone);
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Checkout'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total: Rp ${_getCartTotal().toStringAsFixed(0)}', 
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFFF6B35)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Alamat Pengiriman',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'No. Handphone',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B35)),
            onPressed: () {
              widget.onCheckout(
                addressController.text,
                phoneController.text,
                notesController.text,
              );
              Navigator.pop(context);
              _tabController.animateTo(2);
            },
            child: const Text('Pesan Sekarang', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Profil Saya', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _profileRow('Username', widget.member.username),
                  _profileRow('Nama', widget.member.name),
                  _profileRow('Email', widget.member.email),
                  _profileRow('No HP', widget.member.phone),
                  _profileRow('Alamat', widget.member.address),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Riwayat Pesanan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (widget.orders.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.receipt_long, size: 48, color: Colors.grey[300]),
                    const SizedBox(height: 12),
                    Text('Belum ada pesanan', style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.orders.length,
              itemBuilder: (context, index) {
                final order = widget.orders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Pesanan #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(order.status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                order.status,
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Tanggal: ${order.orderDate.toString().split(' ')[0]}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                        const SizedBox(height: 8),
                        Text('${order.items.length} item | Rp ${order.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF6B35))),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _profileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// ============ PRODUCT DETAIL DIALOG ============
class ProductDetailDialog extends StatefulWidget {
  const ProductDetailDialog({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  final Product product;
  final Function(int) onAddToCart;

  @override
  State<ProductDetailDialog> createState() => _ProductDetailDialogState();
}

class _ProductDetailDialogState extends State<ProductDetailDialog> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    image: widget.product.imageUrl.isNotEmpty
                        ? DecorationImage(image: NetworkImage(widget.product.imageUrl), fit: BoxFit.cover)
                        : null,
                  ),
                  child: widget.product.imageUrl.isEmpty
                      ? Icon(Icons.image, size: 80, color: Colors.grey[400])
                      : null,
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.product.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(widget.product.category, style: TextStyle(color: Colors.grey[700], fontSize: 12)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Rp ${widget.product.price.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFFF6B35)),
                  ),
                  const SizedBox(height: 12),
                  const Text('Deskripsi:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(widget.product.description, style: TextStyle(color: Colors.grey[700], height: 1.5)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Stok:'),
                      Text(
                        '${widget.product.stock} tersedia',
                        style: TextStyle(
                          color: widget.product.stock > 0 ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Jumlah:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                      ),
                      Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: _quantity < widget.product.stock ? () => setState(() => _quantity++) : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: widget.product.stock > 0
                          ? () => widget.onAddToCart(_quantity)
                          : null,
                      child: const Text('Tambah ke Keranjang', style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============ ADMIN DASHBOARD SCREEN ============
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

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  late List<Member> _filteredMembers;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    _tabController.dispose();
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

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existingMember == null ? 'Tambah Pelanggan' : 'Edit Pelanggan'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: usernameController, decoration: const InputDecoration(labelText: 'Username')),
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama')),
                TextField(controller: addressController, decoration: const InputDecoration(labelText: 'Alamat')),
                TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
                TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'No HP')),
                TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'Password')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                final member = existingMember?.copyWith(
                      username: usernameController.text,
                      name: nameController.text,
                      address: addressController.text,
                      email: emailController.text,
                      phone: phoneController.text,
                      password: passwordController.text,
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
  }

  Widget _memberInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Admin - ShopHub'),
        actions: [
          IconButton(onPressed: widget.onLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Pelanggan
          Padding(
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
                        Text('Total pelanggan terdaftar: ${widget.members.length}'),
                        Text('Admin aktif: ${widget.members.where((member) => member.role == 'admin').length}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Cari nama atau username',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: _filteredMembers.length,
                    itemBuilder: (context, index) {
                      final member = _filteredMembers[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _memberInfo('ID', member.id),
                              _memberInfo('Username', member.username),
                              _memberInfo('Nama', member.name),
                              _memberInfo('Email', member.email),
                              _memberInfo('No HP', member.phone),
                              _memberInfo('Alamat', member.address),
                              _memberInfo('Terdaftar', '${member.tanggalDaftar.year}-${member.tanggalDaftar.month.toString().padLeft(2, '0')}-${member.tanggalDaftar.day.toString().padLeft(2, '0')}'),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.edit, size: 18),
                                    label: const Text('Edit'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                                    onPressed: () => _showMemberDialog(existingMember: member),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.delete, size: 18),
                                    label: const Text('Hapus'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                    onPressed: () => widget.onDeleteMember(member.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Tab 2: Pesanan
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('Fitur pesanan akan segera tersedia', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFFF6B35),
              onPressed: () => _showMemberDialog(),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomAppBar(
        child: Row(
          children: [
            Expanded(
              child: TabBar(
                controller: _tabController,
                labelColor: const Color(0xFFFF6B35),
                unselectedLabelColor: Colors.grey,
                indicatorColor: const Color(0xFFFF6B35),
                tabs: const [
                  Tab(icon: Icon(Icons.people), text: 'Pelanggan'),
                  Tab(icon: Icon(Icons.shopping_cart), text: 'Pesanan'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
