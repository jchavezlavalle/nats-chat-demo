# NATS Chat Demo

<img src="https://github.com/cncf/artwork/blob/main/projects/nats/horizontal/color/nats-horizontal-color.png?raw=true" alt="NATS logo"/>

Mini proyecto para demostrar NATS: un chat en el navegador (WebSocket), un bot en Node y clientes
desde la terminal, todos comunicándose a través del mismo servidor.

![alt text](image-1.png)

## Componentes 
```
 Navegador A ─┐                         ┌─ Bot Node (historial + comandos)
 Navegador B ─┼──▶  [ Servidor NATS ] ◀─┼─ nats CLI (terminal)
 Navegador C ─┘                         └─ ...
```

## Qué demuestra

| Concepto | Dónde se ve |
|---|---|
| **Pub/Sub** | Mensajes del chat en `chat.<sala>` |
| **Subjects y wildcards** | `nats sub "chat.>"` ve todas las salas |
| **Request/Reply** | Al entrar a una sala, el navegador pide `history.<sala>` y el bot responde |
| **Presencia** | Heartbeats en `presence.<sala>` |
| **Varios tipos de cliente** | Navegador (WebSocket), Node (TCP) y CLI |

## Requisitos

- `nats-server` ([releases](https://github.com/nats-io/nats-server/releases)); en el PATH o en `bin\nats-server.exe`
- Node.js 18+ (solo para el bot)
- `nats` CLI (opcional, para probar desde la terminal)

## Cómo correrlo (En este ejemplo desde Ubuntu / Linux)

```bash
./scripts/install-ubuntu.sh    # una sola vez: baja nats-server a ./bin y revisa Node
./scripts/start-server.sh      # terminal 1 : inicializa el servidor considerando la configuracion en la carpeta /server
./scripts/start-bot.sh         # terminal 2: inicializa el bot
xdg-open web/index.html        # terminal 3 (o: python3 -m http.server 3000 --directory web) corre el client
```

Atajo con paneles: `sudo apt install tmux` y luego `./scripts/demo-tmux.sh`.
Si el servidor no es de la versión indicada: `NATS_VERSION=vX.Y.Z ./scripts/install-ubuntu.sh`.

## Cómo correrlo (Si estas en Windows / PowerShell)

Necesitas 3 paneles (en Windows Terminal: `Alt + Shift + D` para dividir):

```powershell
# Panel 1: servidor
.\scripts\start-server.ps1

# Panel 2: bot
.\scripts\start-bot.ps1

# Panel 3: abrir el chat
start web\index.html
```

Atajo: `.\scripts\demo-terminal.ps1` abre los paneles de una vez.

Con Docker, en vez del Panel 1: `docker compose up -d`.

## Demo

1. Abre `web/index.html` en **dos pestañas** con usuarios distintos y pulsa **Entrar**: ya hay dos clientes conversando. (ej. user30 y user35)
2. Escribe `!ayuda`, `!hora`, `!eco hola`: responde el bot (otro cliente más).
3. Cambia una pestaña a la sala `random`: aisla los mensajes por subject.
4. Abre una pestaña nueva en `general`: recibe el **historial** por request/reply.
5. En la terminal:
   ```powershell
   nats sub "chat.>"      # escucha todas las salas
   nats pub chat.general '{"id":"x1","user":"terminal","text":"hola desde la terminal"}'
   ```
   (el `id` debe ser único en cada mensaje)
6. Mira las conexiones en vivo: http://127.0.0.1:8222/connz

## Estructura

```
server/nats-server.conf   Config (TCP 4222, WebSocket 8080, monitoreo 8222)
web/index.html            Chat (sin build, usa nats.ws por CDN)
bot/bot.mjs               Bot: historial + comandos
scripts/*.ps1             Arranque en Windows
scripts/*.sh              Arranque en Ubuntu/Linux
docker-compose.yml        Alternativa con Docker
```

## Ideas para ampliar

- Persistencia real con **JetStream** en lugar del historial en memoria del bot.
- Mensajes privados: `dm.<usuario>`.
- Autenticación con usuarios y permisos por subject en `nats-server.conf`.
- Cluster de 3 servidores y ver cómo el chat sobrevive a la caída de uno.

## Problemas comunes

- **"no se pudo conectar"**: el servidor no está corriendo o el puerto 8080 está ocupado.
- **Sin historial**: el bot no está corriendo; el historial vive en su memoria y se pierde al reiniciarlo.
- **`nats` no se reconoce**: cierra y abre la terminal tras instalar el CLI.


## Contacto

Si tienes alguna duda o consulta sobre este tutorial, por favor envíame un mensaje a través de LinkedIn: https://www.linkedin.com/in/joanachavez. 
