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

## Cómo correrlo (Con Kubernetes)

Esta guía asume un entorno Linux (Ubuntu/Debian) con acceso a internet. Si ya tienes un clúster de Kubernetes funcionando, puedes saltar al paso 3.
### Requisitos previos

- Linux (probado en Ubuntu)
- `kubectl` y `helm` instalados
- Docker instalado (para construir la imagen del bot)
- Puerto 8080 libre (para el port-forward de WebSocket)

### Paso 1: Instalar K3s (clúster de Kubernetes ligero)

```bash
curl -sfL https://get.k3s.io | sh -
```

Configura `kubectl` para tu usuario:

```bash
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown $(id -u):$(id -g) ~/.kube/config
chmod 600 ~/.kube/config
```

Verifica que el cluster este listo:

```bash
kubectl get nodes
```

Deberias ver un nodo en estado `Ready`.

### Paso 2: Instalar Helm y agregar el repo de NATS

En esta parte ejecuta los siguientes comandos

```bash
# Instalar Helm (si no lo tienes)
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Agregar el repo oficial de NATS
helm repo add nats https://nats-io.github.io/k8s/helm/charts/
helm repo update
```

### Paso 3: Desplegar NATS en el cluster

```bash
helm install nats nats/nats
```
Espera a que los Pods estén en estado `Running` (la primera vez puede que tarde algunos minutos por la descarga de imagenes):

Puedes ir monitoreando con:

```bash
kubectl get pods -w
```

Luego de un poco debes ver:

```bash
nats-0                      2/2     Running
nats-box-xxxxxxxxx-xxxxx    1/1     Running
```

### Paso 4: Construir la imagen del bot e importarla a K3s

En el root del proyecto, colocate en el directorio bot para recrear la imagen del bot:

```bash
cd bot
docker build -t nats-chat-bot:latest .
docker save nats-chat-bot:latest -o /tmp/bot.tar
sudo k3s ctr -n k8s.io images import /tmp/bot.tar
```

### Importante:
 El parámetro -n k8s.io es obligatorio. Si lo omites, la imagen se importa a otro namespace y Kubernetes no podrá encontrarla (ErrImageNeverPull).

### Paso 5: Desplegar el bot

Considerar que el Dockerfile del bot se encuentra en la carpeta `/bot`. Primero recuerda antes de buildear el bot que debes correr los siguientes comandos:

```bash
cd ~/nats-chat-demo/bot
npm init -y
npm install nats
```
una vez creados los archivos `package.json` y `package-lock.json` asi como `/node-modules` (no se sube al repo pero funciona localmente)

construye la imagen con:

```
docker build -t nats-chat-bot:latest
```

Luego exportar e importar a k3s:
```bash
docker save nats-chat-bot:latest -o /tmp/bot.tar
sudo k3s ctr -n k8s.io images import /tmp/bot.tar
```

Finalmente:

```bash
kubectl apply -f k8s/bot-deployment.yaml
kubectl get pods -w
```

Espera a que el Pod del bot esté `Running`. Verifica los logs con:

```bash
kubectl logs deployment/nats-chat-bot
```

Debes ver que el bot se conectó a NATS (`Connected to NATS` o similar).

### Paso 6: Habilitar WebSocket en NATS

```bash
helm upgrade nats nats/nats \
  --set config.websocket.enabled=true \
  --set service.ports.websocket.enabled=true
```

Espera a que `nats-0` se reinicie y vuelva a estado `Running`:

```bash
kubectl get pods -w
```

### Paso 7: Exponer el WebSocket al navegador

En una terminal, deja corriendo el port-forward:

```bash
kubectl port-forward svc/nats 8080:8080
```

Si prefieres exponerlo como NodePort tambien puedes hacerlo para hacerlo disponible en otras máquinas. Usa:

```bash
kubectl patch svc nats -p '{"spec":{"type":"NodePort","ports":[{"name":"websocket","port":8080,"targetPort":8080,"nodePort":30080}]}}'
```

Y en el frontend cambia la dirección a `ws://<IP-del-nodo>:30080`.


### Paso 8: Servir el frontend

En la otra terminal:

```bash
python3 -m http.server 3000 --directory web
```

Abre en el navegador:

```bash
http://localhost:3000/index.html
```


## Demo (Local)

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


## Demo (con K8s)

1. Abre dos pestañas en el browser con usuarios distintos (ej. user30 y user35) y pulsa Entrar.
2. Escribe !ayuda, !hora, !eco hola — el bot responde.
3. Abre una pestaña nueva en general — recibe el historial (Request/Reply).
4. Cambia una pestaña a la sala random — aislamiento por subject.
5. Desde la terminal, prueba el CLI dentro del clúster:

```bash
kubectl exec -it deployment/nats-box -- nats sub "chat.>"
kubectl exec -it deployment/nats-box -- nats pub chat.general '{"id":"x1","user":"terminal","text":"hola desde k8s"}'
```

## Para hacer limpieza con k8s:

```bash
kubectl delete -f k8s/bot-deployment.yaml
helm uninstall nats
```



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
