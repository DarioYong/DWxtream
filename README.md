# DWxtream — Reproductor IPTV Xtream Codes para Roku (Interfaz Kodi Estuary)

**DWxtream** es una aplicación nativa para **Roku y Roku TV** escrita en **BrightScript + SceneGraph**, con interfaz oscura inspirada en **Kodi (Estuary)** y conexión directa a servidores locales o remotos de **Xtream Codes API**.

---

## Características

- **Conexión Xtream Codes (Local o Remota):** Inicia sesión con la **URL de tu servidor** (ej. `http://192.168.1.50:8080`), **usuario** y **contraseña**. Las credenciales se guardan de forma persistente en el dispositivo (`roRegistrySection`).
- **Interfaz estilo Kodi (Estuary):** Menú lateral oscuro con acentos cian, barra superior con reloj y estado de conexión, tarjetas con pósters y navegación fluida con control remoto.
- **TV en Vivo + Guía EPG:** Vista de 3 columnas (Categorías, Canales y panel de vista previa con programación **Ahora / A continuación** decodificada desde Base64).
- **Películas (VOD):** Muro de pósters por categoría, calificaciones y pantalla de detalles (sinopsis, género, director, elenco, duración y reproducción).
- **Series:** Navegación por categorías, detalles de serie y selector de **Temporadas y Episodios**.
- **Reproductor con OSD estilo Kodi:**
  - Soporte para **HLS (`.m3u8`)** y **MPEG-TS (`.ts`)** en TV en Vivo con **cambio automático de respaldo** si un formato falla.
  - Cambio rápido de canal (*zapping*) con `▲ / ▼` sin salir del video.
  - Barra de progreso y adelanto/retroceso de 30s (`◄ / ►`) para Películas y Series.
- **Favoritos y Vistos Recientemente:** Presiona `*` (Opciones) en cualquier canal, película o serie para guardarlo en Favoritos.
- **Búsqueda Global:** Busca por nombre en TV en Vivo, Películas y Series al mismo tiempo.

---

## Instalación en tu Roku / Roku TV (Modo Desarrollador)

### 1. Activar el Modo Desarrollador en tu Roku
Con el control remoto de tu Roku, presiona esta secuencia de botones:

```text
Home (x3) → Arriba (x2) → Derecha → Izquierda → Derecha → Izquierda → Derecha
```

1. En la pantalla **Configuración de desarrollador**, anota la **IP de tu Roku** (ej. `http://192.168.1.45`).
2. Selecciona **Activar instalador y reiniciar** (*Enable installer and restart*).
3. Acepta los términos y crea una contraseña para el usuario `rokudev`. Tu Roku se reiniciará.

### 2. Subir `DWxtream.zip` a tu Roku

#### Opción A: Desde el navegador (la más rápida)
1. Asegúrate de que tu PC y tu Roku estén en la **misma red Wi-Fi / LAN**.
2. Abre en tu navegador: `http://<IP-DE-TU-ROKU>`
3. Inicia sesión con:
   - **Usuario:** `rokudev`
   - **Contraseña:** la que creaste en el paso anterior.
4. En **Development Application Installer**, selecciona **`dist/DWxtream.zip`** y haz clic en **Install**.
5. **DWxtream** se abrirá automáticamente en tu televisor.

#### Opción B: Desde la terminal con `deploy.sh`
```bash
chmod +x scripts/package.sh scripts/deploy.sh
./scripts/deploy.sh 192.168.1.45 TU_CONTRASENA_ROKU
```

---

## Conectar tu servidor local Xtream Codes

1. Al abrir **DWxtream** por primera vez, verás la pantalla de configuración.
2. Ingresa:
   - **URL del Servidor:** `http://<IP-LOCAL-DEL-SERVIDOR>:<PUERTO>` (por ejemplo `http://192.168.1.100:8080`). No hace falta agregar `/player_api.php` al final.
   - **Usuario:** tu usuario Xtream.
   - **Contraseña:** tu contraseña Xtream.
   - **Formato TV en Vivo:** deja **HLS (`.m3u8`)** (recomendado para Roku) o cámbialo a **MPEG-TS (`.ts`)** si tu servidor local sirve únicamente TS.
3. Presiona **CONECTAR AL SERVIDOR**.

> **Consejo:** Puedes usar la app móvil oficial de **Roku** en tu teléfono para escribir o pegar la URL y contraseña mucho más rápido en el teclado del televisor.

---

## Controles del Mando Roku

| Botón | En menús / listas | En el Reproductor |
|---|---|---|
| `OK` | Seleccionar / Reproducir | Mostrar u ocultar OSD Kodi / Reintentar si hay error |
| `◄ / ►` | Moverse entre Menú lateral, Categorías y Contenido | TV en Vivo: cambiar canal · VOD/Series: -30s / +30s |
| `▲ / ▼` | Navegar listas y cuadrículas | TV en Vivo: zapping de canal anterior / siguiente |
| `Play / Pause` | — | Pausar o reanudar |
| `*` (Opciones) | Agregar o quitar de **Favoritos** | TV en Vivo: alternar formato `.m3u8` / `.ts` en caliente |
| `Back` | Volver a la columna o pantalla anterior | Salir del reproductor |

---

## Estructura del Proyecto

```text
DWxtream/
├── bsconfig.json                 # Configuración de BrighterScript (validación y empaquetado)
├── dist/DWxtream.zip             # Paquete listo para instalar en Roku
├── scripts/
│   ├── generate_assets.py        # Generador de íconos, splash y fondo estilo Kodi Estuary
│   ├── package.sh                # Empaquetador portable a dist/DWxtream.zip
│   └── deploy.sh                 # Despliegue directo por HTTP a tu Roku
└── src/
    ├── manifest                  # Manifiesto oficial del canal Roku (FHD 1080p)
    ├── images/                   # Arte gráfico, íconos y placeholders
    ├── source/
    │   ├── Main.brs              # Punto de entrada del canal
    │   └── utils/
    │       ├── FormatUtils.brs   # URLs Xtream, Base64 EPG, fechas y reloj
    │       └── Registry.brs      # Persistencia de credenciales, favoritos y recientes
    └── components/
        ├── MainScene.xml/.brs    # Shell Kodi Estuary, menú lateral y enrutador
        ├── tasks/
        │   └── XtreamTask.xml/.brs # Cliente HTTP asíncrono para Xtream Codes API
        ├── views/                # Login, Home, LiveTV, Catalog, Detail, Favorites, Search, Settings, Player
        └── widgets/              # SidebarItem, CategoryItem, ChannelItem, PosterCard, EpisodeItem, SimpleCard
```

---

## Compilar y Validar (Desarrollo)

```bash
# Regenerar gráficos PNG (requiere Python 3 + Pillow)
python3 scripts/generate_assets.py

# Validar sintaxis BrightScript + SceneGraph y generar dist/DWxtream.zip
npx brighterscript --project bsconfig.json

# O empaquetar sin Node.js
./scripts/package.sh
```
