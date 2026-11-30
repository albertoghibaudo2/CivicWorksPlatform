# US-004: Registro de Usuario (Ciudadano)

**Estado**: Funcional ✅

## 📝 Descripción
Como vecino preocupado por mi comunidad, quiero registrarme en CivicWorks para poder proponer mejoras en mi barrio y participar en la validación de obras públicas.

## ⚙ Criterios de Aceptación
- [ ] El usuario debe proporcionar: Email, Contraseña, Nombre Completo, DNI, Fecha de Nacimiento.
- [ ] La ubicación (País, Provincia, Localidad) debe seleccionarse de listas dinámicas basadas en datos demográficos oficiales.
- [ ] Debe ingresar un domicilio real para habilitar el Geofencing local.
- [ ] Tras el registro, el rol asignado debe ser `CITIZEN`.

## 🛠 Desarrollo (Historia Técnica)
- **Frontend**: `lib/screens/register_screen.dart` maneja la captura de datos y validación de formularios.
- **Backend**: `com.civicworks.controller.AuthController` procesa el registro y persiste al usuario con `walletBalance` inicial de 0.

## 🧪 Pruebas de QA
1. **Validación de Datos**: Intentar registrarse sin DNI o con un formato de email inválido.
2. **Localidad Dinámica**: Verificar que las localidades mostradas correspondan a la provincia seleccionada (Uso de `LocalityDemographics`).
3. **Persistencia**: Confirmar que el usuario puede hacer login inmediatamente después del registro.
