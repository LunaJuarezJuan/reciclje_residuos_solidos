# Configuración de Firebase - Pasos Críticos

## ⚠️ ERROR ACTUAL: "configuration-not-found"

Este error ocurre porque Firebase Authentication no está habilitado en la consola de Firebase.

## 🔧 Solución - Pasos Obligatorios

### 1. Habilitar Firebase Authentication

1. Ve a https://console.firebase.google.com/
2. Selecciona el proyecto **bdevm3u**
3. En el menú lateral, haz clic en **Authentication** (Autenticación)
4. Haz clic en **Get Started** o **Comenzar**
5. En la pestaña **Sign-in method** (Métodos de inicio de sesión):
   - Haz clic en **Email/Password**
   - **Habilita** el toggle
   - Haz clic en **Guardar**

### 2. Configurar Firestore Database

1. En el menú lateral de Firebase Console, haz clic en **Firestore Database**
2. Haz clic en **Create database** (Crear base de datos)
3. Selecciona la ubicación: **us-central** o la más cercana
4. Modo de inicio: **Test mode** (para desarrollo)
5. Haz clic en **Enable**

### 3. Configurar Reglas de Seguridad de Firestore

Una vez creada la base de datos:

1. Ve a la pestaña **Rules** (Reglas)
2. Reemplaza las reglas con el siguiente código:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Permitir lectura/escritura de usuarios autenticados a su propio documento
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Puntos de reciclaje - lectura para todos autenticados, escritura solo admin
    match /recycling_points/{pointId} {
      allow read: if request.auth != null;
      allow create, update, delete: if request.auth != null && 
        exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Rutas de recolección - lectura para todos autenticados, escritura solo admin
    match /collection_routes/{routeId} {
      allow read: if request.auth != null;
      allow create, update, delete: if request.auth != null && 
        exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Registros de recolección - lectura para todos, escritura para admin y collector
    match /collection_records/{recordId} {
      allow read: if request.auth != null;
      allow create, update, delete: if request.auth != null && 
        exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'collector'];
    }
  }
}
```

3. Haz clic en **Publish** (Publicar)

### 4. Habilitar Firebase Storage (Opcional - para imágenes)

1. En el menú lateral, haz clic en **Storage**
2. Haz clic en **Get Started**
3. Acepta las reglas predeterminadas
4. Selecciona la ubicación
5. Haz clic en **Done**

#### Reglas de Storage recomendadas:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /recycling_points/{pointId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        firestore.get(/databases/(default)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    match /collection_records/{recordId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        firestore.get(/databases/(default)/documents/users/$(request.auth.uid)).data.role in ['admin', 'collector'];
    }
  }
}
```

## 📋 Verificación Post-Configuración

Después de configurar todo:

1. **Refresca la aplicación** en Chrome (F5)
2. Intenta **registrar una cuenta**
3. Verifica en Firebase Console > Authentication que se creó el usuario
4. Verifica en Firebase Console > Firestore que se creó el documento en `users`

## 🐛 Solución de Problemas

### Error: "configuration-not-found"
- **Causa**: Authentication no habilitado
- **Solución**: Completar Paso 1

### Error: "Permission denied"
- **Causa**: Reglas de Firestore muy restrictivas
- **Solución**: Aplicar las reglas del Paso 3

### El usuario se crea pero no aparece en Firestore
- **Causa**: Error en la creación del documento de usuario
- **Solución**: Verificar que las reglas permitan escritura en `/users/{userId}`

### Error: "Missing or insufficient permissions"
- **Causa**: Las reglas de Firestore no permiten la operación
- **Solución**: Revisar las reglas en Firestore Console

## 🔄 Reglas Temporales para Desarrollo (Solo Testing)

Si quieres probar rápidamente sin restricciones (⚠️ **NO USAR EN PRODUCCIÓN**):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

**Recuerda cambiar a las reglas de producción antes de desplegar!**

## ✅ Checklist de Configuración

- [ ] Authentication habilitado
- [ ] Email/Password habilitado en Authentication
- [ ] Firestore Database creado
- [ ] Reglas de Firestore configuradas
- [ ] Storage habilitado (opcional)
- [ ] Reglas de Storage configuradas (opcional)
- [ ] Aplicación refrescada en el navegador
- [ ] Registro de usuario probado
- [ ] Usuario visible en Firebase Console > Authentication
- [ ] Documento de usuario creado en Firestore > users

## 🚀 Próximo Paso

Una vez completada esta configuración, la aplicación debería funcionar correctamente y permitir:
- ✅ Registro de usuarios
- ✅ Inicio de sesión
- ✅ Creación de documentos en Firestore
- ✅ Lectura/Escritura según permisos del rol

---

**Proyecto**: Residuos Sólidos UPT  
**Firebase Project ID**: bdevm3u  
**Fecha**: Diciembre 2025
