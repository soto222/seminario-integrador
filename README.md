# 🌿 Moodi App 🐨💙

**Moodi** es una aplicación móvil pensada para acompañar emocionalmente a personas con depresión o que buscan mejorar su bienestar mental.  
Ofrece un espacio seguro para expresarse, registrar emociones, organizar metas y sentirse acompañado día a día.

---

## ✨ Funcionalidades

- 📔 **Diario emocional**: registra tu estado de ánimo, pensamientos, clima, carta al futuro y caja de gritos.
- 🎯 **Desafíos y metas**: completa objetivos diarios y lleva un historial con tu progreso y nivel.
- 📅 **Calendario con recordatorios**: agenda eventos importantes y recibe notificaciones.
- 💬 **Chat motivacional con IA**: interactúa con "Moodi", una IA amable y motivadora (OpenAI API).
- 💊 **Gestión de medicamentos**: anota dosis, horarios y recibe recordatorios.
- 👤 **Perfil de usuario**: edita datos, apodo y foto (soporte para foto de Google).
- 📶 **Soporte offline y online**: guarda datos en SQLite y sincroniza con Firebase cuando tengas conexión.

---

## 🛠 Tecnologías utilizadas

- **Frontend:** Flutter (Dart)
- **Base de datos local:** SQLite (`sqflite`)
- **Base de datos en la nube:** Firebase Realtime Database
- **Autenticación:** Firebase Auth (Email y Google Sign-In)
- **Notificaciones:** `flutter_local_notifications`
- **Animaciones:** Lottie, Flutter Animate
- **Otros paquetes:** Connectivity Plus, Google Sign-In

---

## 🚀 Instalación y ejecución

1. **Clonar el repositorio**
   ```bash
   git clone https://github.com/TU_USUARIO/TU_REPO.git
   cd TU_REPO
   ```

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Configurar Firebase**
   - Descarga `google-services.json` (Android) y `GoogleService-Info.plist` (iOS) desde [Firebase Console](https://console.firebase.google.com/).
   - Colócalos en:
     - `android/app/google-services.json`
     - `ios/Runner/GoogleService-Info.plist`

4. **Ejecutar la app**
   ```bash
   flutter run
   ```

---

## 📂 Estructura del proyecto

```
lib/
 ├── main.dart                # Punto de entrada
 ├── database/                # Configuración de SQLite
 ├── screens/                 # Pantallas principales
 ├── widgets/                 # Componentes reutilizables
 └── utils/                   # Funciones y helpers
```

---

## 📸 Capturas de pantalla *(opcional)*

> Aquí puedes agregar imágenes de la app para mostrar su diseño y funcionalidades.

---

## 📄 Licencia

Este proyecto está bajo la licencia **MIT**.  
Puedes usarlo, modificarlo y compartirlo libremente.

---

**💙 Desarrollado con cariño para acompañar y motivar cada día.**
