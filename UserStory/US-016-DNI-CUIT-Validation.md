# US-016 — Validación de Identidad Fiscal Argentina (DNI y CUIT)

**ID:** US-016  
**Épica:** Identidad y Registro de Ciudadanos  
**Prioridad:** 🔴 CRÍTICA  
**Estado:** ✅ Implementada (Sprint GST-8)  
**Estimación:** 3 Story Points  

---

## Historia de Usuario

**Como** administrador de la plataforma,  
**quiero** que el sistema valide el DNI y CUIT de los usuarios al registrarse,  
**para que** solo ciudadanos y empresas con identidad fiscal argentina válida puedan participar en decisiones sobre obras públicas.

---

## Criterios de Aceptación

### CA-1: Validación de DNI
```
DADO QUE un ciudadano ingresa su DNI en el registro
CUANDO el DNI tiene menos de 7 dígitos o más de 8 dígitos
O contiene caracteres no numéricos
ENTONCES el sistema devuelve HTTP 400 con mensaje "DNI inválido: debe tener 7 u 8 dígitos"
```

### CA-2: Validación de CUIT (Módulo 11 AFIP)
```
DADO QUE una empresa o persona ingresa su CUIT
CUANDO se aplica el algoritmo Módulo 11 de AFIP
Y el dígito verificador no coincide
ENTONCES el sistema devuelve HTTP 400 con mensaje "CUIT inválido: verifique el dígito verificador"
```

### CA-3: Formato CUIT aceptado
```
DADO QUE el usuario ingresa CUIT con guiones (XX-XXXXXXXX-X)
O sin guiones (XXXXXXXXXXX)
ENTONCES el sistema normaliza y valida correctamente en ambos casos
```

### CA-4: Prefijos CUIT válidos para personas físicas y empresas
```
Los prefijos válidos incluyen: 20, 23, 24, 27, 30, 33, 34
(según normativa AFIP / ARCA vigente)
```

---

## Algoritmo CUIT Módulo 11

```java
int[] multipliers = {5, 4, 3, 2, 7, 6, 5, 4, 3, 2};
int sum = 0;
for (int i = 0; i < 10; i++) {
    sum += digits[i] * multipliers[i];
}
int remainder = sum % 11;
int checkDigit = (remainder == 0) ? 0 : (remainder == 1) ? 9 : 11 - remainder;
return checkDigit == digits[10];
```

---

## Implementación Técnica

**Backend:** `AuthService.java`
- `isValidDni(String dni)` — regex `^\d{7,8}$`
- `isValidCuit(String cuit)` — algoritmo Módulo 11 completo
- Integrado en `register()` con HTTP 400 y mensajes en español
