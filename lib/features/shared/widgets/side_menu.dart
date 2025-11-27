import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_vaccine_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:my_vaccine_app/features/auth/presentation/providers/user_image_provider.dart';
import 'package:my_vaccine_app/features/shared/widgets/custom_filled_button.dart';

class SideMenu extends ConsumerStatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const SideMenu({super.key, required this.scaffoldKey});

  @override
  SideMenuState createState() => SideMenuState();
}

class SideMenuState extends ConsumerState<SideMenu> {
  int navDrawerIndex = 0;

  @override
  Widget build(BuildContext context) {
    final hasNotch = MediaQuery.of(context).viewPadding.top > 35;
    final textStyles = Theme.of(context).textTheme;
    final authState = ref.watch(authProvider);
    final userImage = ref.watch(userImageProvider);

    final profileImage = userImage != null
        ? FileImage(userImage) as ImageProvider
        : authState.userPhotoProfile?.image;

    final navItems = [
      {'label': 'Home', 'icon': Icons.home_outlined, 'path': '/home'},
      {
        'label': 'Dependents',
        'icon': Icons.child_care_outlined,
        'path': '/dependents-new'
      },
      {
        'label': 'Family Group',
        'icon': Icons.family_restroom,
        'path': '/family-groups'
      },
      {
        'label': 'Vaccination Records',
        'icon': Icons.vaccines_outlined,
        'path': '/vaccination-records'
      },
    ];

    return NavigationDrawer(
      elevation: 1,
      selectedIndex: navDrawerIndex,
      onDestinationSelected: (value) {
        // debug: muestra el índice que entrega el widget
        // puedes quitar el print después de verificar
        print('NavigationDrawer index: $value');

        setState(() {
          navDrawerIndex = value;
        });

        if (value >= 0 && value < navItems.length) {
          final path = navItems[value]['path'] as String;
          // navegar con GoRouter y luego cerrar drawer de forma segura
          context.go(path);
          Navigator.of(context).pop();
        } else {
          context.go('/home');
          Navigator.of(context).pop();
        }

        // ya no usamos el scaffoldKey para cerrar el drawer
        // widget.scaffoldKey.currentState?.closeDrawer();
      },
      children: [
        // encabezado (avatar y botón)
        Stack(
          children: [
            CircleAvatar(
              radius: 100,
              backgroundImage: profileImage != null
                  ? profileImage as ImageProvider
                  : AssetImage('assets/images/no-image.jpg') as ImageProvider,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: IconButton(
                icon: Icon(Icons.edit),
                onPressed: () async {
                  await _showImageSourceActionSheet(context);
                  await ref
                      .read(userImageProvider.notifier)
                      .uploadImage(authState.token ?? '');
                },
              ),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, hasNotch ? 0 : 20, 16, 0),
          child: Text('¡Hola!', style: textStyles.titleMedium),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 16, 10),
          child: Text(
              '${authState.user?.firstName ?? ''} ${authState.user?.lastName ?? ''}',
              style: textStyles.titleSmall),
        ),

        // destinos generados a partir de navItems -> asegura índices consistentes
        ...navItems.map((item) {
          return NavigationDrawerDestination(
            icon: Icon(item['icon'] as IconData),
            label: Text(item['label'] as String),
          );
        }).toList(),

        const Padding(
          padding: EdgeInsets.fromLTRB(28, 16, 28, 10),
          child: Divider(),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(28, 10, 16, 10),
          child: Text('Otras opciones'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CustomFilledButton(
            onPressed: () {
              // navegar de forma segura a login (evita Location cannot be empty)
              context.go('/login');
              // luego ejecutar el logout (evitar que logout haga go('') internamente)
              ref.read(authProvider.notifier).logout(null);
            },
            text: 'Cerrar sesión',
          ),
        ),
      ],
    );
  }

  Future<void> _showImageSourceActionSheet(BuildContext context) async {
    final result = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera),
              title: Text('Cámara'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: Icon(Icons.photo_album),
              title: Text('Galería'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      await ref.read(userImageProvider.notifier).pickImage(result);
    }
  }
}
