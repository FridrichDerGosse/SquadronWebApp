import 'package:material_ui/material_ui.dart';

import 'package:squadron_web_app/http_helper.dart';


class LoginPage extends StatefulWidget
{
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPage();
}

class _LoginPage extends State<LoginPage>
{
  bool _isRegister = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _passwordText = '';
  String _confirmPasswordText = '';

  void _loginUser() async {
    if (_formKey.currentState!.validate())
    {
      if (_isRegister)
      {
        final int success = await registerUser(
          _usernameController.text.trim(),
          _passwordController.text,
        );

        if (success == -2)
        {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Register failed: unhashable password')),
          );
          return;
        }
        if (success == -3)
        {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Register failed: User already exists')),
          );
          return;
        }

        if (success != 1)
        {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Register failed')),
          );
          return;
        }
      }

      final success = await loginUser(
        _usernameController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (success)
      {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login Success!')),
        );
      }
      else
      {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid username or password')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: false,
                      label: Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 20
                        )
                      )
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      label: Text(
                        'Register',
                        style: TextStyle(
                          fontSize: 20
                        )
                      )
                    ),
                  ],
                  selected: {_isRegister},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _isRegister = selection.first;
                    });
                  },
                ),
                const SizedBox(height: 32),
                Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _usernameController,
                        decoration: const InputDecoration(
                          labelText: 'Username',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter a username';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Enter a password';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _passwordText = value;
                          });
                        },
                      ),
                      if (_isRegister) Builder(
                        builder: (context)
                        {
                          final matches = _confirmPasswordText.isNotEmpty && _passwordText == _confirmPasswordText;
                          final color = matches ? Colors.green : Colors.red;
                          final label = matches ? 'Passwords match' : 'Passwords do not match';

                          OutlineInputBorder _matchBorder(Color color, {double width = 1.5}) {
                            return OutlineInputBorder(
                              borderSide: BorderSide(color: color, width: width),
                            );
                          }
                          return Column(
                            children: [
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _confirmPasswordController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  labelText: 'Confirm Password',
                                  enabledBorder: _matchBorder(color, width: 1.5),
                                  focusedBorder: _matchBorder(color, width: 2.0),
                                  errorBorder: _matchBorder(color, width: 1.5),
                                  focusedErrorBorder: _matchBorder(color, width: 2.0),
                                  border: _matchBorder(color, width: 1.5),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Enter a password';
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (String _) {_loginUser();},
                                onChanged: (value) {
                                  setState(() {
                                    _confirmPasswordText = value;
                                  });
                                },
                              ),
                              Row(
                                children: [
                                  Icon(
                                    matches ? Icons.check_circle : Icons.cancel,
                                    size: 16,
                                    color: color,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    label,
                                    style: TextStyle(color: color, fontSize: 13),
                                  ),
                                ]
                              )
                            ],
                          );
                        }
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _loginUser,
                        child: Text(
                          _isRegister ? 'Register' : 'Login',
                          style: TextStyle(
                            fontSize: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}