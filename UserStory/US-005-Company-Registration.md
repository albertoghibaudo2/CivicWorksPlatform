# US-005: Registro de Empresa (Contratista)

**Estado**: Funcional ✅

## 📝 Descripción
Como representante de una empresa constructora o de servicios, quiero registrar mi organización para poder ofertar presupuestos en proyectos públicos y ejecutar obras.

## ⚙ Criterios de Aceptación
- [ ] La empresa debe proporcionar: Nombre de la Empresa, CUIT, Rubro (Industria), Cantidad de Empleados, Fecha de Fundación.
- [ ] El domicilio legal es obligatorio para la facturación y contratos.
- [ ] Tras el registro, el rol asignado debe ser `COMPANY`.

## 🛠 Desarrollo (Historia Técnica)
- **Frontend**: La pantalla de registro incluye un switch para cambiar entre "Soy Ciudadano" y "Soy Empresa", adaptando los campos del formulario.
- **Backend**: El `UserService` almacena campos específicos de empresa como `cuit` e `industry`.

## 🧪 Pruebas de QA
1. **CUIT Único**: Intentar registrar una empresa con un CUIT que ya exista en la base de datos.
2. **Perfil Especializado**: Verificar que una cuenta de empresa NO pueda proponer obras (solo ofertar).
