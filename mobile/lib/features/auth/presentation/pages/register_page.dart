import 'package:flutter/material.dart'; 
import '../../../../core/di/injection_container.dart'; 
import '../../../../core/errors/api_exception.dart'; 
import '../../data/models/register_request.dart'; 
import '../../data/repositories/auth_repository_impl.dart'; 
class RegisterPage extends StatefulWidget { 
const RegisterPage({super.key}); 
  @override 
  State<RegisterPage> createState() => _RegisterPageState(); 
} 
 
class _RegisterPageState extends State<RegisterPage> { 
  final _formKey = GlobalKey<FormState>(); 
 
  final _nameController = TextEditingController(); 
  final _emailController = TextEditingController(); 
  final _passwordController = TextEditingController(); 
  final _confirmPasswordController = TextEditingController(); 
 
  late final AuthRepositoryImpl authRepository; 
 
  bool _isSubmitting = false; 
  bool _obscurePassword = true; 
  bool _obscureConfirmPassword = true; 
 
  @override 
  void initState() { 
    super.initState(); 
 
    authRepository = getIt<AuthRepositoryImpl>(); 
  } 
 
  // Display registration feedback. 
  void _showMessage( 
    String message, { 
    bool success = false, 
  }) { 
    ScaffoldMessenger.of(context).showSnackBar( 
      SnackBar( 
        content: Text(message), 
        backgroundColor: success ? Colors.green : Colors.red, 
      ), 
    ); 
  } 
 
  // Submit registration information. 
  Future<void> _register() async { 
    if (!_formKey.currentState!.validate()) { 
      return; 
    } 
 
    setState(() { 
      _isSubmitting = true; 
    }); 
 
    try { 
      final request = RegisterRequest( 
        name: _nameController.text.trim(), 
        email: _emailController.text.trim().toLowerCase(), 
        password: _passwordController.text, 
      ); 
 
      final response = await authRepository.register(request); 
 
      if (!mounted) return; 
 
      _showMessage( 
        response.message, 
        success: response.success, 
      ); 
 
      if (response.success) { 
        Navigator.pushReplacementNamed( 
          context, 
          '/login', 
        ); 
      } 
    } on ApiException catch (error) { 
      if (!mounted) return; 
 
      _showMessage(error.message); 
    } catch (error) { 
      if (!mounted) return; 
 
      _showMessage( 
        'Unable to complete registration. Please try again.', 
      ); 
    } finally { 
      if (mounted) { 
        setState(() { 
          _isSubmitting = false; 
        }); 
      } 
    } 
  } 
 
  @override 
  void dispose() { 
    _nameController.dispose(); 
    _emailController.dispose(); 
    _passwordController.dispose(); 
    _confirmPasswordController.dispose(); 
 
    super.dispose(); 
  } 
 
  @override 
  Widget build(BuildContext context) { 
    return Scaffold( 
      appBar: AppBar( 
        title: const Text('Create Account'), 
      ), 
      body: SafeArea( 
        child: SingleChildScrollView( 
          padding: const EdgeInsets.all(24), 
          child: Form( 
            key: _formKey, 
            child: Column( 
              crossAxisAlignment: CrossAxisAlignment.stretch, 
              children: [ 
                const SizedBox(height: 20), 
 
                const Text( 
                  'Welcome to TaskFlow', 
                  textAlign: TextAlign.center, 
                  style: TextStyle( 
                    fontSize: 26, 
                    fontWeight: FontWeight.bold, 
                  ), 
                ), 
 
                const SizedBox(height: 8), 
 
                const Text( 
                  'Create an account to organise your tasks.', 
                  textAlign: TextAlign.center, 
                ), 
 
                const SizedBox(height: 32), 
 
                // Full name. 
                TextFormField( 
                  controller: _nameController, 
                  keyboardType: TextInputType.name, 
                  textInputAction: TextInputAction.next, 
                  decoration: const InputDecoration( 
                    labelText: 'Full Name', 
                    prefixIcon: Icon(Icons.person), 
                    border: OutlineInputBorder(), 
                  ), 
                  validator: (value) { 
                    if (value == null || 
                        value.trim().isEmpty) { 
                      return 'Please enter your name.'; 
                    } 
 
                    return null; 
                  }, 
                ), 
 
                const SizedBox(height: 18), 
 
                // Email address. 
                TextFormField( 
                  controller: _emailController, 
                  keyboardType: TextInputType.emailAddress, 
                  textInputAction: TextInputAction.next, 
                  decoration: const InputDecoration( 
                    labelText: 'Email Address', 
                    prefixIcon: Icon(Icons.email), 
                    border: OutlineInputBorder(), 
                  ), 
                  validator: (value) { 
                    final email = value?.trim() ?? ''; 
 
                    if (email.isEmpty) { 
                      return 'Please enter your email address.'; 
                    } 
 
                    final emailPattern = 
                        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$'); 
 
                    if (!emailPattern.hasMatch(email)) { 
                      return 'Please enter a valid email address.'; 
                    } 
 
                    return null; 
                  }, 
                ), 
 
                const SizedBox(height: 18), 
 
                // Password. 
                TextFormField( 
                  controller: _passwordController, 
                  obscureText: _obscurePassword, 
                  textInputAction: TextInputAction.next, 
                  decoration: InputDecoration( 
                    labelText: 'Password', 
                    prefixIcon: const Icon(Icons.lock), 
                    border: const OutlineInputBorder(), 
                    suffixIcon: IconButton( 
                      onPressed: () { 
                        setState(() { 
                          _obscurePassword = 
                              !_obscurePassword; 
                        }); 
                      }, 
                      icon: Icon( 
                        _obscurePassword 
                            ? Icons.visibility 
                            : Icons.visibility_off, 
                      ), 
                    ), 
                  ), 
                  validator: (value) { 
                    if (value == null || value.isEmpty) { 
                      return 'Please enter a password.'; 
                    } 
 
                    if (value.length < 8) { 
                      return 'Password must contain at least 8 characters.'; 
                    } 
 
                    return null; 
                  }, 
                ), 
 
                const SizedBox(height: 18), 
 
                // Confirm password. 
                TextFormField( 
                  controller: _confirmPasswordController, 
                  obscureText: _obscureConfirmPassword, 
                  textInputAction: TextInputAction.done, 
                  decoration: InputDecoration( 
                    labelText: 'Confirm Password', 
                    prefixIcon: const Icon(Icons.lock_outline), 
                    border: const OutlineInputBorder(), 
                    suffixIcon: IconButton( 
                      onPressed: () { 
                        setState(() { 
                          _obscureConfirmPassword = 
                              !_obscureConfirmPassword; 
                        }); 
                      }, 
                      icon: Icon( 
                        _obscureConfirmPassword 
                            ? Icons.visibility 
                            : Icons.visibility_off, 
                      ), 
                    ), 
                  ), 
                  validator: (value) { 
                    if (value == null || value.isEmpty) { 
                      return 'Please confirm your password.'; 
                    } 
 
                    if (value != _passwordController.text) { 
                      return 'Passwords do not match.'; 
                    } 
 
                    return null; 
                  }, 
                  onFieldSubmitted: (_) { 
                    if (!_isSubmitting) { 
                      _register(); 
                    } 
                  }, 
                ), 
 
                const SizedBox(height: 28), 
 
                // Registration button. 
                ElevatedButton( 
                  onPressed: _isSubmitting ? null : _register, 
                  style: ElevatedButton.styleFrom( 
                    padding: const EdgeInsets.symmetric( 
                      vertical: 16, 
                    ), 
                  ), 
                  child: _isSubmitting 
                      ? const SizedBox( 
                          height: 20, 
                          width: 20, 
                          child: CircularProgressIndicator( 
                            strokeWidth: 2, 
                          ), 
                        ) 
                      : const Text('Create Account'), 
                ), 
 
                const SizedBox(height: 20), 
 
                // Navigate to login. 
                Row( 
                  mainAxisAlignment: MainAxisAlignment.center, 
                  children: [ 
                    const Text('Already have an account?'), 
 
                    TextButton( 
                      onPressed: () { 
                        Navigator.pushNamed( 
                          context, 
                          '/login', 
                        ); 
                      }, 
                      child: const Text('Log In'), 
                    ), 
                  ], 
                ), 
], 
), 
), 
), 
), 
); 
} 
} 