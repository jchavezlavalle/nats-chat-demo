// Bot de la demo. Hace dos cosas:
//  1) Servicio de historial (request/reply): responde a "history.<sala>"
//  2) Responde a comandos que empiezan con "!" en cualquier sala
import { connect, StringCodec } from "nats";

const sc = StringCodec();
const nc = await connect({ servers: process.env.NATS_URL ?? "nats://127.0.0.1:4222" });
console.log("🤖 bot conectado a", nc.getServer());

const MAX = 50;
const history = new Map(); // sala -> [mensajes]

const say = (room, text) =>
  nc.publish(`chat.${room}`, sc.encode(JSON.stringify({
    id: crypto.randomUUID(), user: "🤖 bot", text, ts: Date.now(),
  })));

const commands = {
  "!ayuda": () => "Comandos: !hora, !ping, !eco <texto>, !salas",
  "!hora": () => new Date().toLocaleTimeString("es-PE"),
  "!ping": () => "pong 🏓",
  "!salas": () => [...history.keys()].join(", ") || "(ninguna aún)",
  "!eco": (arg) => arg || "(nada que repetir)",
};

async function listenChat() {
  for await (const m of nc.subscribe("chat.*")) {
    const room = m.subject.split(".")[1];
    let msg;
    try { msg = JSON.parse(sc.decode(m.data)); } catch { continue; }

    const list = history.get(room) ?? [];
    list.push(msg);
    if (list.length > MAX) list.shift();
    history.set(room, list);

    if (typeof msg.text === "string" && msg.text.startsWith("!")) {
      const [cmd, ...rest] = msg.text.split(" ");
      const fn = commands[cmd];
      say(room, fn ? fn(rest.join(" ")) : `No conozco ${cmd}. Prueba !ayuda`);
    }
  }
}

async function serveHistory() {
  for await (const m of nc.subscribe("history.*")) {
    const room = m.subject.split(".")[1];
    m.respond(sc.encode(JSON.stringify(history.get(room) ?? [])));
  }
}

await Promise.all([listenChat(), serveHistory()]);
