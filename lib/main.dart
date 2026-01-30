import 'package:flutter/material.dart';
import 'package:demo_app/auth/supertokens_service.dart';
import 'package:supertokens_flutter/supertokens.dart';

void main() {
  // Initialize SuperTokens
  // TODO: Replace with your actual SuperTokens API domain
  SuperTokens.init(
    apiDomain: "https://supertokens-api-dev.ozqr.dev",
    apiBasePath: "/auth",
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SuperTokens Auth Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const SuperTokensAuthDemoPage(),
    );
  }
}

class SuperTokensAuthDemoPage extends StatefulWidget {
  const SuperTokensAuthDemoPage({super.key});

  @override
  State<SuperTokensAuthDemoPage> createState() =>
      _SuperTokensAuthDemoPageState();
}

class _SuperTokensAuthDemoPageState extends State<SuperTokensAuthDemoPage> {
  // Auth service now uses constants from AuthConstants
  // Update lib/auth/auth_constants.dart to change API domain
  final SuperTokensAuthService _authService = SuperTokensAuthService();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  bool _isLoading = false;
  String _message = '';
  bool _showPasskeyUI = true; // Set to true to always show passkey UI

  @override
  void initState() {
    super.initState();
  }

  Future<void> _handleSignUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _message = 'Please enter both email and password.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = 'Signing up...';
    });

    try {
      // Add additional fields if needed
      final additionalFields = name.isNotEmpty ? {'name': name} : null;

      final response = await _authService.signUp(
        email,
        password,
        additionalFields: additionalFields,
      );

      if (response.status == 'OK') {
        setState(() {
          _message = 'Sign up successful! User ID: ${response.user?['id']}';
        });
      } else if (response.status == 'FIELD_ERROR') {
        setState(() {
          _message = 'Sign up failed: ${response.message}';
        });
      } else {
        setState(() {
          _message = 'Sign up failed: ${response.message ?? response.reason}';
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Sign up error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _message = 'Please enter both email and password.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = 'Signing in...';
    });

    try {
      final response = await _authService.signIn(email, password);

      if (response.status == 'OK') {
        setState(() {
          _message = 'Sign in successful! User ID: ${response.user?['id']}';
        });
      } else if (response.status == 'FIELD_ERROR') {
        setState(() {
          _message = 'Sign in failed: ${response.message}';
        });
      } else {
        setState(() {
          _message = 'Sign in failed: ${response.message ?? response.reason}';
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Sign in error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleCheckEmail() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _message = 'Please enter an email.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = 'Checking email...';
    });

    try {
      final response = await _authService.checkEmailExists(email);

      if (response.status == 'OK') {
        setState(() {
          _message =
              'Email ${response.exists == true ? 'already exists' : 'is available'}';
        });
      } else {
        setState(() {
          _message = 'Email check failed: ${response.message}';
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Email check error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleRegisterPasskey() async {
    final email = _emailController.text.trim();
    final username = _usernameController.text.trim();

    if (email.isEmpty || username.isEmpty) {
      setState(() {
        _message = 'Please enter both email and username.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = 'Registering with Passkey...';
    });

    try {
      final response = await _authService.registerWithPasskey(email, username);
      setState(() {
        _message = response.message;
        if (response.success && response.userId != null) {
          _message += '\nUser ID: ${response.userId}';
        }
      });
    } catch (e) {
      setState(() {
        _message = 'Passkey registration error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLoginPasskey() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _message = 'Please enter your email.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = 'Logging in with Passkey...';
    });

    try {
      final response = await _authService.loginWithPasskey(email);
      setState(() {
        _message = response.message;
        if (response.success && response.userId != null) {
          _message += '\nUser ID: ${response.userId}';
        }
      });
    } catch (e) {
      setState(() {
        _message = 'Passkey login error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    setState(() {
      _isLoading = true;
      _message = 'Logging out...';
    });

    try {
      await _authService.logout();
      setState(() {
        _message = 'Logged out successfully.';
      });
    } catch (e) {
      setState(() {
        _message = 'Logout error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SuperTokens Auth Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_showPasskeyUI) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username (for Passkey)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              // Email/Password buttons
              ElevatedButton(
                onPressed: _isLoading ? null : _handleSignUp,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Sign Up with Email/Password'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleSignIn,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Sign In with Email/Password'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleCheckEmail,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Check if Email Exists'),
              ),
              if (_showPasskeyUI) ...[
                const SizedBox(height: 24),
                const Text(
                  'Passkey Authentication',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegisterPasskey,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Register with Passkey'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleLoginPasskey,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Login with Passkey'),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleLogout,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Logout'),
              ),
              const SizedBox(height: 24),
              Text(
                _message,
                style: TextStyle(
                  color:
                      _message.contains('error') || _message.contains('failed')
                      ? Colors.red
                      : Colors.green,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              const Text(
                'Note: Replace "https://your-api-domain.com" with your actual SuperTokens API domain in the code.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
