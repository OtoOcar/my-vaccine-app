import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:my_vaccine_app/config/theme/colors_my_vaccine_app.dart';
import 'package:my_vaccine_app/features/auth/domain/entities/register_user_request/register_user_request.dart';
import 'package:my_vaccine_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:my_vaccine_app/features/shared/shared.dart';
import 'package:my_vaccine_app/features/shared/widgets/custom_datepicker_form_field.dart';
import 'package:my_vaccine_app/features/auth/presentation/providers/registration_form_provider.dart';
import 'package:my_vaccine_app/features/shared/infrastructure/inputs/inputs.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scaffoldBackgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final textStyles = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        body: GeometricalBackground(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 80),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (!context.canPop()) return;
                        context.pop();
                      },
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(flex: 1),
                    Text(
                      'Crear cuenta',
                      style:
                          textStyles.titleLarge?.copyWith(color: Colors.white),
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
                const SizedBox(height: 50),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: scaffoldBackgroundColor,
                    borderRadius:
                        const BorderRadius.only(topLeft: Radius.circular(100)),
                  ),
                  child: const _RegisterForm(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterForm extends ConsumerWidget {
  const _RegisterForm();

  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 6),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registrationForm = ref.watch(registrationFormProvider);

    // ref.listen(registrationFormProvider, (previous, next) {
    //   if (next.isFormPosted && !next.isValid) {
    //     showSnackbar(context, 'Please fill out all fields correctly');
    //   }
    // });

    final textStyles = Theme.of(context).textTheme;

    ref.listen(authProvider, (previous, next) {
      final authenticated = previous?.authStatus != AuthStatus.authenticated &&
          next.authStatus == AuthStatus.authenticated;

      if (authenticated) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showSnackbar(context, 'Cuenta creada exitosamente');
          context.push('/login');
        });
      }
    });
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50),
      child: Column(
        children: [
          const SizedBox(height: 30),
          Text('Nueva cuenta', style: textStyles.titleMedium),
          const SizedBox(height: 30),
          CustomTextFormField(
            label: 'Nombres',
            keyboardType: TextInputType.name,
            onChanged:
                ref.read(registrationFormProvider.notifier).onFirstNameChanged,
            errorMessage: (registrationForm.isFormPosted ||
                    registrationForm.firstName.value.isNotEmpty)
                ? registrationForm.firstName.errorMessage
                : null,
          ),
          const SizedBox(height: 30),
          CustomTextFormField(
            label: 'Apellidos',
            keyboardType: TextInputType.name,
            onChanged:
                ref.read(registrationFormProvider.notifier).onLastNameChanged,
            errorMessage: (registrationForm.isFormPosted ||
                    registrationForm.lastName.value.isNotEmpty)
                ? registrationForm.lastName.errorMessage
                : null,
          ),
          const SizedBox(height: 30),
          CustomTextFormField(
            label: 'Correo',
            keyboardType: TextInputType.emailAddress,
            onChanged:
                ref.read(registrationFormProvider.notifier).onEmailChanged,
            errorMessage: (registrationForm.isFormPosted ||
                    registrationForm.email.value.isNotEmpty)
                ? registrationForm.email.errorMessage
                : null,
          ),
          const SizedBox(height: 30),
          CustomTextFormField(
            label: 'Contraseña',
            obscureText: true,
            onChanged:
                ref.read(registrationFormProvider.notifier).onPasswordChanged,
            onFieldSubmitted: (_) =>
                ref.read(registrationFormProvider.notifier).onFormSubmit(),
            errorMessage: (registrationForm.isFormPosted ||
                    registrationForm.password.value.isNotEmpty)
                ? registrationForm.password.errorMessage
                : null,
          ),
          const SizedBox(height: 30),
          CustomTextFormField(
            label: 'Repita la contraseña',
            obscureText: true,
            onChanged: ref
                .read(registrationFormProvider.notifier)
                .onConfirmPasswordChanged,
            onFieldSubmitted: (_) =>
                ref.read(registrationFormProvider.notifier).onFormSubmit(),
            errorMessage: (registrationForm.isFormPosted ||
                    registrationForm.confirmPassword.value.isNotEmpty)
                ? (!registrationForm.doPasswordsMatch
                    ? 'Las contraseñas deben coincidir'
                    : registrationForm.confirmPassword.errorMessage)
                : null,
          ),
          const SizedBox(height: 30),
          CustomDatePickerFormField(
            label: 'Fecha de nacimiento',
            onDateChanged: (date) => ref
                .read(registrationFormProvider.notifier)
                .onBirthdateChanged(date),
            errorMessage: (registrationForm.isFormPosted ||
                    registrationForm.birthdate.value != null)
                ? registrationForm.birthdate.errorMessage
                : null,
          ),
          const SizedBox(height: 30),
          // Botón Crear
          SizedBox(
            width: double.infinity,
            height: 60,
            child: CustomFilledButton(
              text: 'Crear',
              buttonColor: secondaryColor,
              onPressed: registrationForm.canSubmit
                  ? () async {
                      final success =
                          await ref.read(authProvider.notifier).registerUser(
                                RegisterUserRequest(
                                  username: registrationForm.email.value,
                                  password: registrationForm.password.value,
                                  firstName: registrationForm.firstName.value,
                                  lastName: registrationForm.lastName.value,
                                  birthdate: DateTime.parse(
                                      registrationForm.birthdate.value),
                                ),
                              );

                      if (success) {
                        showSnackbar(context, ' Cuenta creada exitosamente');
                        Future.delayed(const Duration(seconds: 2), () {
                          context.go('/login'); // redirige al login
                        });
                      }
                    }
                  : null, // deshabilitado si no cumple
            ),
          ),
          const SizedBox(height: 30),

          // Link a login

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('¿Ya tienes cuenta?'),
              TextButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.push('/login');
                  }
                },
                child: const Text('Ingresa aquí'),
              ),
            ],
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
