# Parkeasy Flutter

Proyecto Flutter de ejemplo basado en tu diseño de Figma (usuario y administrador).

## Cómo usarlo

1. Asegúrate de tener Flutter instalado.
2. Descomprime este proyecto.
3. Desde la carpeta raíz, ejecuta:

```bash
flutter pub get
flutter run
```

Si tu entorno requiere crear los proyectos de Android / iOS / web, puedes ejecutar antes:

```bash
flutter create .
```

Esto generará las carpetas de cada plataforma usando este `pubspec.yaml` y el código en `lib/`.

## Conectar a una API

En las pantallas de inicio de sesión / registro verás comentarios donde puedes llamar a tu API
(`http.post`, etc.). Solo cambia esos comentarios por tu lógica de red.
