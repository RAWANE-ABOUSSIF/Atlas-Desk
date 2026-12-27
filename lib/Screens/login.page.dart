import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key, required this.auth, required this.showRegister});
  final AuthService auth;
  final VoidCallback showRegister;

  @override
  Widget build(BuildContext context) =>
      AuthForm(auth: auth, toggle: showRegister);
}

String? validateEmail(String? value) {
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((value ?? '').trim())) {
    return 'Enter a valid email address.';
  }
  return null;
}

class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.auth,
    required this.toggle,
    this.register = false,
  });
  final AuthService auth;
  final VoidCallback toggle;
  final bool register;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidden = true;
  bool _busy = false;
  String? _feedback;
  bool _confirmation = false;

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _feedback = null;
      _confirmation = false;
    });
    try {
      if (widget.register) {
        final signedIn = await widget.auth.register(
          _email.text.trim(),
          _password.text,
          _name.text.trim(),
        );
        if (mounted && !signedIn) {
          setState(() {
            _confirmation = true;
            _feedback = 'Check your inbox to confirm your email, then sign in.';
          });
        }
      } else {
        await widget.auth.signIn(_email.text.trim(), _password.text);
      }
    } catch (error) {
      if (mounted) setState(() => _feedback = AuthService.message(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    for (final controller in [_email, _name, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final register = widget.register;
    return _AccessFrame(
      form: AutofillGroup(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                register ? 'Create your account' : 'Sign in to Atlas Desk',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                register
                    ? 'Save your conversations and work with your documents.'
                    : 'Sign in to pick up where you left off.',
              ),
              const SizedBox(height: 24),
              if (register) ...[
                TextFormField(
                  controller: _name,
                  enabled: !_busy,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    labelText: 'Display name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      (value ?? '').trim().isEmpty || value!.trim().length > 80
                      ? 'Enter a display name up to 80 characters.'
                      : null,
                ),
                const SizedBox(height: 14),
              ],
              TextFormField(
                controller: _email,
                enabled: !_busy,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: validateEmail,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _password,
                enabled: !_busy,
                obscureText: _hidden,
                autofillHints: [
                  register ? AutofillHints.newPassword : AutofillHints.password,
                ],
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _hidden ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ),
                textInputAction: register
                    ? TextInputAction.next
                    : TextInputAction.done,
                onFieldSubmitted: register ? null : (_) => _submit(),
                validator: (value) {
                  if ((value ?? '').isEmpty) {
                    return 'Enter your password.';
                  }
                  if (register && value!.length < 8) {
                    return 'Use at least 8 characters.';
                  }
                  return null;
                },
              ),
              if (register) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirm,
                  enabled: !_busy,
                  obscureText: _hidden,
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) => value != _password.text
                      ? 'The passwords do not match.'
                      : null,
                ),
              ],
              if (_feedback != null) ...[
                const SizedBox(height: 16),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _feedback!,
                    style: TextStyle(
                      color: _confirmation
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              FilledButton(
                onPressed: _busy || _confirmation ? null : _submit,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(register ? 'Create account' : 'Sign in'),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: _busy ? null : widget.toggle,
                child: Text(register ? 'Back to sign in' : 'Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccessFrame extends StatelessWidget {
  const _AccessFrame({required this.form});
  final Widget form;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, bounds) {
          final wide = bounds.maxWidth >= 820;
          final panel = _AccessPanel(wide: wide);
          final fields = Padding(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 42 : 24,
              vertical: 30,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: form,
              ),
            ),
          );
          if (!wide) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [panel, fields],
              ),
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: panel),
              Expanded(
                flex: 6,
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: bounds.maxHeight),
                    child: Center(child: fields),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _AccessPanel extends StatelessWidget {
  const _AccessPanel({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: atlasInk,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 64 : 24,
            vertical: wide ? 36 : 23,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AssistantMark(size: wide ? 64 : 42, onDark: true),
                SizedBox(height: wide ? 30 : 12),
                Text(
                  'Atlas Desk',
                  style: atlasHeading(
                    const TextStyle(color: atlasPaper),
                    size: wide ? 70 : 37,
                  ),
                ),
                if (wide) ...[
                  const SizedBox(height: 20),
                  const SizedBox(
                    width: 50,
                    child: Divider(color: Color(0xffed986f), thickness: 3),
                  ),
                  const SizedBox(height: 17),
                  const Text(
                    'A workspace for AI conversations and document research.',
                    style: TextStyle(
                      color: atlasPaper,
                      height: 1.55,
                      fontSize: 18,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
