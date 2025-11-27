# My Vaccine App – Registro de Usuarios

## 🛠️ Instrucciones Iniciales

### 1. Error de compatibilidad: Instalar JDK 17

- Si el proyecto presenta errores relacionados con Java o Gradle, asegúrate de tener instalado JDK 17, que es la versión compatible para construir y ejecutar el proyecto.

### 🔧 2. Incompatibilidad al depurar: actualizar Flutter a 3.22.1

- Si al depurar aparecen errores como referencias no resueltas en archivos del SDK, actualiza Flutter a la versión estable 3.22.1, que corrige estos fallos.

### 🚀 3. FVM (Flutter Version Manager)

- Usa FVM para asegurarte de que el proyecto se ejecute con la versión 3.22.1, incluso si tienes versiones superiores instaladas.

1. Instalar FVM
dart pub global activate fvm

2. Instalar la versión requerida de Flutter
fvm install 3.22.1

3. Forzar el uso de la versión 3.22.1
fvm use 3.22.1 --force

4. Comandos recomendados después del cambio de versión
- fvm flutter clean
- fvm flutter pub get
- fvm flutter --version



## ✨ Cambios principales realizados

### 1. Manejo de registro sin token
- El backend crea usuarios pero no devuelve `token`.
- Se ajustó `AuthNotifier.registerUser` para **no depender del token** y evitar errores.
- Ahora el registro se considera exitoso si el usuario se crea en la BD.

### 2. Feedback al usuario
- Se agregó un **SnackBar** que confirma la creación de la cuenta.
- El `SnackBar` dura **6 segundos** para que el usuario pueda leerlo.
- Después de **2 segundos**, se redirige automáticamente al login.

### 3. Validación de contraseñas
- Se añadió validación en tiempo real para que el botón **“Crear”** se habilite solo si:
  - La contraseña cumple las reglas de formato (`Password`).
  - La confirmación de contraseña coincide con la contraseña (`doPasswordsMatch`).
- Se muestra un mensaje claro: **“Las contraseñas deben coincidir”** cuando no coinciden.

### 4. Botón “Crear” deshabilitado
- El botón se mantiene deshabilitado (`onPressed: null`) hasta que el formulario sea válido (`canSubmit`).
- Esto evita envíos incorrectos y mejora la experiencia de usuario.

### 5. Navegación controlada
- Se corrigió la redirección para que, tras el registro, el usuario vaya al **login** y no al **home**.
- Se usa `context.go('/login')` para reemplazar la ruta actual.

### 6. Botón de cerrar sesión
- Se corrigió la redirección del onPressed para que vaya a la ventana de login y no se quede en la Excepción del Go Router.


---

## 📂 Estructura relevante

- `auth_provider.dart`  
  Maneja el estado de autenticación y el registro de usuarios.

- `registration_form_provider.dart`  
  Contiene el `StateNotifier` y `RegistrationFormState` con validaciones de campos.

- `register_screen.dart`  
  Pantalla de registro con formulario, validaciones en tiempo real y botón “Crear”.

---

## 🧪 Flujo de registro

1. El usuario llena el formulario.  
2. El botón “Crear” se habilita solo si las contraseñas coinciden y son válidas.  
3. Al presionar “Crear”:  
   - Se registra el usuario en la BD.  
   - Se muestra un `SnackBar` confirmando el éxito.  
   - Tras 2 segundos, se redirige al login.  


