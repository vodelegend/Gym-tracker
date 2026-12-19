# Gym Tracker

App web personal para registrar entrenamientos, peso corporal y calorías quemadas. Funciona en el navegador de iPhone y de PC, guarda datos en `localStorage` y, opcionalmente, sincroniza con Supabase (base de datos y login por email y contraseña).

## Archivos

- `index.html`: la aplicación completa (HTML, Tailwind, Chart.js y supabase-js por CDN).
- `schema.sql`: tablas, políticas RLS y triggers para pegar en Supabase.
- `README.md`: esta guía.

## Uso sin nube

1. Abre `index.html` en el navegador (doble clic o arrastrándolo a una pestaña).
2. Todo funciona sin conexión: los datos se guardan en `localStorage` del navegador.
3. Haz copias de seguridad con **Exportar JSON** y restáuralas con **Importar JSON**.

Nota: `localStorage` está ligado a un navegador y a un dispositivo. Si cambias de navegador o borras los datos del sitio, pierdes lo que no exportaste.

## Configurar Supabase

1. Crea un proyecto en [supabase.com](https://supabase.com).
2. Ve a **SQL Editor > New query**, pega todo el contenido de `schema.sql` y pulsa **Run**. Es seguro ejecutarlo varias veces.
3. Ve a **Authentication > Providers > Email** y verifica que esté activado.
4. Decide sobre la confirmación de email:
   - Recomendado para una app personal: desactiva **Confirm email**. Así entras con email y contraseña sin confirmar nada.
   - Alternativa: déjalo activado y confirma tu cuenta desde el enlace que llega al correo antes del primer login.
5. Ve a **Project Settings > API** (o **API Keys**) y copia:
   - **Project URL**
   - La clave pública **anon** (o **publishable**).
6. Abre `index.html` y rellena las constantes al inicio del bloque `<script>`:

   ```js
   const SUPABASE_URL = 'https://TU-PROYECTO.supabase.co';
   const SUPABASE_ANON_KEY = 'TU_CLAVE_ANON_PUBLICA';
   ```

7. Crea tu cuenta desde la propia app con email y contraseña, e inicia sesión.

Seguridad:

- La clave anon es pública por diseño. Su protección son las políticas RLS de `schema.sql`, que limitan cada fila a su usuario.
- **Nunca** pongas la clave `service_role` (ni ninguna clave secreta) en `index.html`. Esa clave salta RLS y da acceso total a la base de datos.
- Tampoco hace falta ocultar `schema.sql`: no contiene secretos.

## Publicar en GitHub Pages

1. Crea un repositorio en GitHub. Debe ser **público**, porque GitHub Pages gratuito solo funciona con repos públicos (salvo en planes de pago).
2. Sube `index.html`, `schema.sql` y `README.md` (desde la web con **Add file > Upload files**).
3. Ve a **Settings > Pages**, en **Build and deployment** elige **Deploy from a branch**, branch **main** y carpeta **/ (root)**, y pulsa **Save**.
4. Espera uno o dos minutos. La URL será `https://USUARIO.github.io/REPO/`.

Alternativa sin GitHub: entra en [app.netlify.com/drop](https://app.netlify.com/drop) y arrastra la carpeta del proyecto. Netlify te da una URL pública al instante.

Recuerda que cualquier cambio en `index.html` requiere volver a subir el archivo (o hacer commit) para que se actualice la web.

## Añadir a la pantalla de inicio (iPhone)

1. Abre la URL de la app en **Safari**.
2. Pulsa el botón **Compartir** (cuadrado con flecha hacia arriba).
3. Elige **Agregar a inicio** y confirma.

Importante:

- Las apps web instaladas en iOS tienen un almacenamiento separado del de Safari. Por eso, la primera vez dentro de la app instalada tendrás que **iniciar sesión de nuevo**.
- Los datos se sincronizan a través de Supabase, así que tus registros aparecerán en ambos lados una vez que hayas iniciado sesión.
- Exporta un JSON de vez en cuando como copia de seguridad extra.

## Indicador de sincronización

- **Sincronizado** (verde): último envío correcto y sin cambios pendientes.
- **Pendiente** (ámbar): hay cambios guardados en `localStorage` que aún no se subieron. Se suben solos (al guardar, al recuperar conexión, al iniciar sesión y cada 60 s).
- **Offline** (gris): sin conexión, sin constantes de Supabase o sin sesión iniciada. La app sigue funcionando en local.

## Solución de problemas

- **No sincroniza**: revisa que `SUPABASE_URL` y `SUPABASE_ANON_KEY` estén rellenas y sin espacios extra. Comprueba que has iniciado sesión.
- **Error de RLS (permission denied o similar)**: `schema.sql` no se ejecutó completo, o no hay sesión iniciada. Vuelve a ejecutar el SQL y entra de nuevo.
- **"Email not confirmed" al entrar**: confirma el correo desde el enlace recibido, o desactiva **Confirm email** en Authentication.
- **Los datos no aparecen en el iPhone**: inicia sesión dentro de la app instalada (ver sección anterior).
- **Cambios de código no se ven**: refresca con recarga forzada o espera a que GitHub Pages termine de publicar.
- **Perdiste datos locales**: importa tu último JSON exportado.
