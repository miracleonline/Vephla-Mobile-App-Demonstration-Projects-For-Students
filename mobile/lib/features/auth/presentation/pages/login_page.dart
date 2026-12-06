import 'package:flutter/material.dart'; 
import '../../../../core/di/injection_container.dart'; 
import '../../../../core/errors/api_exception.dart'; 
import '../../data/models/login_request.dart'; 
import '../../data/repositories/auth_repository_impl.dart'; 
class LoginPage extends StatefulWidget { 
const LoginPage({super.key}); 
@override 
State<LoginPage> createState() => _LoginPageState(); 
} 
class _LoginPageState extends State<LoginPage> { 
final _formKey = GlobalKey<FormState>(); 
final _emailController = TextEditingController(); 
final _passwordController = TextEditingController(); 
late final AuthRepositoryImpl authRepository; 
bool _isSubmitting = false; 
bool _obscurePassword = true; 
@override 
void initState() { 
super.initState(); 
authRepository = getIt<AuthRepositoryImpl>(); 
} 
// Display login feedback. 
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
  // Submit login information. 
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final request = LoginRequest(
        email: _emailController.text.trim().toLowerCase(),
        password: _passwordController.text,
      );

      final response = await authRepository.login(request);

      if (!mounted) return;

      if (
        response.success &&
        response.accessToken != null &&
        response.refreshToken != null
      ) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/dashboard',
          (route) => false,
        );
      } else {
        _showMessage(
          response.message,
          success: false,
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;

      _showMessage(error.message);
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        'Unable to log in. Please try again.',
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
    _emailController.dispose(); 
    _passwordController.dispose(); 
 
    super.dispose(); 
  } 
 
  @override 
  Widget build(BuildContext context) { 
    return Scaffold( 
      appBar: AppBar( 
        title: const Text('Login'), 
      ), 
      body: SafeArea( 
        child: SingleChildScrollView( 
          padding: const EdgeInsets.all(24), 
          child: Form( 
            key: _formKey, 
            child: Column( 
              crossAxisAlignment: CrossAxisAlignment.stretch, 
              children: [ 
                const SizedBox(height: 40), 
 
                const Text( 
                  'Welcome Back', 
                  textAlign: TextAlign.center, 
                  style: TextStyle( 
                    fontSize: 28, 
                    fontWeight: FontWeight.bold, 
                  ), 
                ), 
 
                const SizedBox(height: 8), 
 
                const Text( 
                  'Log in to continue using TaskFlow.', 
                  textAlign: TextAlign.center, 
                ), 
 
                const SizedBox(height: 36), 
 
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
 
                const SizedBox(height: 20), 
 
                // Password. 
                TextFormField( 
                  controller: _passwordController, 
                  obscureText: _obscurePassword, 
                  textInputAction: TextInputAction.done, 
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
                      return 'Please enter your password.'; 
                    } 
 
                    return null; 
                  }, 
                  onFieldSubmitted: (_) { 
                    if (!_isSubmitting) { 
                      _login(); 
                    } 
                  }, 
                ), 
 
                const SizedBox(height: 28), 
 
                // Login button. 
                ElevatedButton( 
                  onPressed: _isSubmitting ? null : _login, 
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
                      : const Text('Log In'), 
                ), 
 
                const SizedBox(height: 20), 
 
                // Navigate to registration. 
                Row( 
                  mainAxisAlignment: MainAxisAlignment.center, 
                  children: [ 
                    const Text("Don't have an account?"), 
TextButton( 
onPressed: () { 
Navigator.pushNamed( 
context, 
'/register', 
); 
}, 
child: const Text('Create Account'), 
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