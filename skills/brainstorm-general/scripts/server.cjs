const crypto = require('crypto');
const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = Number(process.env.BRAINSTORM_PORT || 52341);
const HOST = process.env.BRAINSTORM_HOST || '127.0.0.1';
const URL_HOST = process.env.BRAINSTORM_URL_HOST || (HOST === '127.0.0.1' ? 'localhost' : HOST);
const SESSION_DIR = process.env.BRAINSTORM_DIR || '/tmp/brainstorm';
const CONTENT_DIR = path.join(SESSION_DIR, 'content');
const STATE_DIR = path.join(SESSION_DIR, 'state');
const PID_FILE = path.join(STATE_DIR, 'server.pid');
const INFO_FILE = path.join(STATE_DIR, 'server-info');
const EVENT_FILE = path.join(STATE_DIR, 'events');
const STOP_FILE = path.join(STATE_DIR, 'server-stopped');
const WAITING_HTML = `<!doctype html>
<html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Brainstorm Companion</title></head>
<body style="font-family:system-ui,sans-serif;display:flex;align-items:center;justify-content:center;min-height:100vh;background:#f5f1ea;color:#222">
<div><h1>Brainstorm Companion</h1><p>Waiting for the agent to push a screen...</p></div>
<script src="/helper.js"></script>
</body></html>`;

function ensureDir(dir) {
  fs.mkdirSync(dir, { recursive: true });
}

function readLatestScreen() {
  const files = fs.readdirSync(CONTENT_DIR).filter((f) => f.endsWith('.html'));
  if (!files.length) return null;
  const chosen = files
    .map((f) => ({ f, m: fs.statSync(path.join(CONTENT_DIR, f)).mtimeMs }))
    .sort((a, b) => b.m - a.m)[0].f;
  return fs.readFileSync(path.join(CONTENT_DIR, chosen), 'utf8');
}

function frame(content) {
  const tpl = fs.readFileSync(path.join(__dirname, 'frame-template.html'), 'utf8');
  return tpl.replace('{{CONTENT}}', content);
}

function broadcast(state, msg) {
  for (const ws of state.clients) {
    try { ws.send(msg); } catch (_) {}
  }
}

function writeInfo() {
  const info = JSON.stringify({
    type: 'server-started',
    port: PORT,
    url: `http://${URL_HOST}:${PORT}`,
    screen_dir: CONTENT_DIR,
    state_dir: STATE_DIR,
  });
  fs.writeFileSync(INFO_FILE, info + '\n', 'utf8');
  process.stdout.write(info + '\n');
}

function handleWS(req, socket, state) {
  const key = req.headers['sec-websocket-key'];
  const accept = crypto.createHash('sha1').update(key + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').digest('base64');
  socket.write(
    'HTTP/1.1 101 Switching Protocols\r\n' +
    'Upgrade: websocket\r\n' +
    'Connection: Upgrade\r\n' +
    `Sec-WebSocket-Accept: ${accept}\r\n\r\n`
  );
  state.clients.add(socket);
  let pending = Buffer.alloc(0);
  socket.on('data', (buf) => {
    pending = Buffer.concat([pending, buf]);

    while (pending.length >= 2) {
      const opcode = pending[0] & 0x0f;
      const masked = (pending[1] & 0x80) !== 0;
      let len = pending[1] & 0x7f;
      let offset = 2;

      if (len === 126) {
        if (pending.length < offset + 2) return;
        len = pending.readUInt16BE(offset);
        offset += 2;
      } else if (len === 127) {
        if (pending.length < offset + 8) return;
        const longLen = pending.readBigUInt64BE(offset);
        if (longLen > BigInt(Number.MAX_SAFE_INTEGER)) {
          socket.destroy();
          return;
        }
        len = Number(longLen);
        offset += 8;
      }

      let mask = null;
      if (masked) {
        if (pending.length < offset + 4) return;
        mask = pending.slice(offset, offset + 4);
        offset += 4;
      }
      if (pending.length < offset + len) return;

      const payload = pending.slice(offset, offset + len);
      pending = pending.slice(offset + len);

      if (opcode === 0x8) {
        socket.end();
        return;
      }
      if (opcode !== 0x1) continue;

      let msg;
      if (masked) {
        const out = Buffer.alloc(len);
        for (let i = 0; i < len; i++) out[i] = payload[i] ^ mask[i % 4];
        msg = out.toString('utf8');
      } else {
        msg = payload.toString('utf8');
      }
      fs.appendFileSync(EVENT_FILE, msg + '\n', 'utf8');
    }
  });
  socket.on('close', () => state.clients.delete(socket));
  socket.on('error', () => state.clients.delete(socket));
}

function main() {
  ensureDir(CONTENT_DIR);
  ensureDir(STATE_DIR);
  fs.writeFileSync(PID_FILE, String(process.pid));
  fs.writeFileSync(INFO_FILE, JSON.stringify({
    type: 'server-started',
    port: PORT,
    url: `http://${URL_HOST}:${PORT}`,
    screen_dir: CONTENT_DIR,
    state_dir: STATE_DIR,
  }) + '\n');

  const state = { clients: new Set() };

  const server = http.createServer((req, res) => {
    if (req.url === '/helper.js') {
      res.writeHead(200, { 'content-type': 'application/javascript; charset=utf-8' });
      res.end(fs.readFileSync(path.join(__dirname, 'helper.js'), 'utf8'));
      return;
    }
    if (req.url === '/events') {
      res.writeHead(200, { 'content-type': 'application/json; charset=utf-8' });
      res.end(fs.existsSync(EVENT_FILE) ? fs.readFileSync(EVENT_FILE, 'utf8') : '');
      return;
    }
    const screen = readLatestScreen();
    const html = screen ? frame(screen) : WAITING_HTML;
    res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' });
    res.end(html);
  });

  server.on('upgrade', (req, socket) => handleWS(req, socket, state));
  server.listen(PORT, HOST, () => writeInfo());

  setInterval(() => {
    if (fs.existsSync(STOP_FILE)) process.exit(0);
  }, 1000);
}

main();
