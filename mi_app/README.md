# Aplicación de Gestión Industrial

Una aplicación móvil desarrollada con Flutter para la gestión de productos, pedidos y control de producción industrial.

## Características

- **Pantalla de bienvenida**: Animación inicial con el logo de la aplicación.
- **Autenticación**: Sistema de login y registro de usuarios.
- **Gestión de productos**: Visualización, filtrado y gestión de productos industriales.
- **Panel de control**: Estadísticas y métricas de producción y ventas.
- **Gestión de pedidos**: Creación y seguimiento de pedidos.
- **Interfaz responsiva**: Diseñada para funcionar en diferentes tamaños de pantalla.
- **Tema personalizado**: Estilo visual consistente en toda la aplicación.

## Estructura del Proyecto

```
lib/
├── main.dart           # Punto de entrada de la aplicación
├── routes.dart         # Definición de rutas de navegación
├── models/            # Modelos de datos
│   └── producto.dart   # Modelo para productos
├── screens/           # Pantallas de la aplicación
│   ├── splash_screen.dart       # Pantalla de bienvenida
│   ├── login_screen.dart        # Pantalla de inicio de sesión
│   ├── registro_screen.dart     # Pantalla de registro
│   ├── productos_screen.dart    # Pantalla de productos
│   ├── nuevo_pedido_screen.dart # Pantalla de nuevo pedido
│   ├── detalle_pedido_screen.dart # Detalles de pedido
│   └── panel_control_screen.dart # Panel de control
├── widgets/           # Widgets reutilizables
│   ├── chart_bar.dart  # Componente de gráfico de barras
│   └── producto_item.dart # Componente de item de producto
└── styles/            # Estilos de la aplicación
    └── app_styles.dart # Definición centralizada de estilos
```

## Instalación

1. Asegúrate de tener Flutter instalado en tu sistema. Si no lo tienes, sigue las instrucciones en [flutter.dev](https://flutter.dev/docs/get-started/install).

2. Clona este repositorio o descarga el código fuente.

3. Navega al directorio del proyecto.

4. Instala las dependencias:
   ```
   flutter pub get
   ```

5. Ejecuta la aplicación:
   ```
   flutter run
   ```

## Uso

### Inicio de sesión

Para propósitos de demostración, puedes iniciar sesión con las siguientes credenciales:
- Usuario: `admin`
- Contraseña: `admin`

También puedes registrar un nuevo usuario desde la pantalla de registro.

### Navegación

La aplicación cuenta con una barra de navegación inferior que permite acceder a las principales secciones:
- Productos
- Pedidos
- Clientes
- Panel de control

Adicionalmente, hay un menú lateral (drawer) con opciones adicionales.

## Personalización

Los estilos visuales de la aplicación están centralizados en el archivo `styles/app_styles.dart`. Puedes modificar colores, tipografías y otros elementos visuales desde este archivo para mantener la consistencia en toda la aplicación.

## Mejoras Futuras

- Implementación de base de datos para persistencia de información
- Autenticación con Firebase
- Notificaciones push
- Modo oscuro
- Soporte para múltiples idiomas

## Recursos de Flutter

Para obtener ayuda con Flutter, consulta la [documentación en línea](https://docs.flutter.dev/), que ofrece tutoriales, ejemplos, orientación sobre desarrollo móvil y una referencia completa de la API.
