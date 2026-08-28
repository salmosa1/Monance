# App de Finanzas Personales y Familiares — iOS

Código fuente Swift/SwiftUI + SwiftData del **Hito 1 (Núcleo financiero)**, generado a partir del
análisis funcional (`analisis_funcional_app_finanzas_ios.md`) y el roadmap de producto.

> ⚠️ Este código se ha escrito en un entorno sin Xcode/simulador, por lo que **no ha sido
> compilado ni ejecutado**. Es muy probable que al abrirlo en Xcode aparezcan pequeños errores
> de compilación (nombres de propiedades, `Predicate` de SwiftData, algún `import` de más).
> Son ajustes normales de "primer build" — pégame el error exacto y lo corregimos.

## 1. Qué incluye este paquete (Hito 1 del roadmap)

- **Modelos SwiftData** (`Models/`): `Profile`, `Account`, `Subcategory`, `IncomeCategory`,
  `Tag`, `Transaction` (unifica gasto/ingreso/transferencia) y los `Enums` del dominio.
- **Catálogo inicial** de las 5 categorías fijas y sus subcategorías por defecto
  (`Utilities/DefaultCatalog.swift`).
- **Onboarding** de primera apertura (sección 6.1 del análisis).
- **Navegación principal** con las 5 áreas (Inicio, Movimientos, Alta, Planificación, Más).
- **Pantallas funcionales**: Inicio, Cuentas (alta/edición/archivado), Perfiles
  (alta/edición/archivado/eliminación), Alta rápida de gasto, Alta de ingreso, Alta de
  transferencia (con comisión enlazada), Listado de movimientos con filtros, Gestión de
  categorías/subcategorías.
- **Multidivisa manual** básica (tipo de cambio introducido a mano, sin llamadas a Internet).
- Persistencia local + sincronización **CloudKit** vía SwiftData.

## 2. Qué falta (siguientes hitos, ver Roadmap)

Presupuestos, recurrentes/previsiones, periodificaciones, objetivos de ahorro, inversiones,
Siri/App Intents, importación/exportación CSV, informes avanzados, seguridad (Face ID/Touch
ID), accesibilidad fina, notificaciones. Todo el modelo de datos está pensado para poder
añadir estas piezas sin romper lo ya construido (p. ej. `Transaction.isPeriodified` ya reservado).

## 3. Cómo montar el proyecto en Xcode

1. Abre Xcode → **File > New > Project… > iOS > App**.
   - Product Name: `FinanzasApp` (o el nombre que prefieras).
   - Interface: **SwiftUI**. Language: **Swift**. Storage: elige **SwiftData** si Xcode te lo
     ofrece (si no, no pasa nada, ya está todo montado a mano).
   - Minimum Deployment: **iOS 17.0**.
2. Borra el `ContentView.swift` y el archivo `@main` que genera Xcode por defecto (los
   sustituimos por los nuestros).
3. Arrastra todas las carpetas de este paquete (`App/`, `Models/`, `Utilities/`, `Views/`)
   dentro del navegador de proyecto de Xcode, marcando "Copy items if needed" y añadiéndolas
   al target de la app.
4. **Activa iCloud + CloudKit**:
   - Selecciona el proyecto → target → pestaña **Signing & Capabilities**.
   - `+ Capability` → **iCloud** → marca **CloudKit**.
   - Crea/selecciona un contenedor, por ejemplo `iCloud.com.tuempresa.finanzasapp`.
   - Abre `App/FinanzasApp.swift` y sustituye el string `"iCloud.com.tuempresa.finanzasapp"`
     por el identificador real de tu contenedor.
   - Añade también la capability **Background Modes** → marca **Remote notifications** (lo
     pedirá CloudKit para sincronizar en segundo plano).
5. Compila (⌘B). Corrige los errores que aparezcan (normalmente pequeños, de tipos o de
   `Predicate`) y ejecuta en el simulador (⌘R).
6. La primera vez verás el Onboarding → crea un perfil → llegarás a la pantalla Inicio.

## 4. Notas de diseño relevantes

- `Transaction` es una única entidad SwiftData para gasto/ingreso/transferencia, siguiendo la
  regla del análisis de que una transferencia se edita "como una unidad" (sección 9.6).
- Las 5 categorías de gasto son un `enum` fijo (`ExpenseCategory`), **no** se guardan como
  datos, porque el análisis prohíbe crearlas, renombrarlas o eliminarlas (sección 6.2/10.2).
- El saldo de cuentas se calcula bajo demanda (`Account.currentBalance(in:)`) en lugar de
  guardarse desnormalizado, para evitar inconsistencias; si el rendimiento lo exige más
  adelante, se puede cachear.
- El aislamiento entre perfiles (sección 7.4) se aplica filtrando siempre por `profile` en las
  vistas; no hay ninguna consulta global entre perfiles todavía (correcto para el alcance v1).

## 5. Próximo paso sugerido

Cuando tengas esto compilando en tu Mac, seguimos con el **Hito 2 (Planificación)**:
Presupuestos múltiples + presupuesto activo, recurrentes/previsiones y periodificaciones —
son las piezas que dependen directamente de lo ya construido aquí.
