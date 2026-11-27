#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-only
// FM1_GTA Multiplayer — Zero-Dependency Dual UDP (:18700) + WebSocket (/ws) + Static LAN Server (:8080)
// Bridges physical M-VAVE FM-1 units on Home Wi-Fi (UDP :18700) <-> Browser Emulators (WebSocket).

import http from 'node:http';
import dgram from 'node:dgram';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const SITE_DIR = path.resolve(__dirname, '../site');
const HTTP_PORT = Number(process.env.PORT || 8080);
const UDP_PORT = Number(process.env.UDP_PORT || 18700);
const WS_GUID = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11';

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.wasm': 'application/wasm',
  '.fwsc': 'application/octet-stream',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
};

// Track active WebSocket clients (browser emulators) and UDP peers (FM-1 hardware)
const wsClients = new Set(); // { socket, buf, uid, lastSeen }
const udpPeers = new Map();  // key: "ip:port" -> { address, port, uid, lastSeen }
const localIPs = new Set(['127.0.0.1']);

for (const ifaces of Object.values(os.networkInterfaces())) {
  for (const ni of ifaces || []) {
    if (ni.family === 'IPv4') localIPs.add(ni.address);
  }
}

function isGtaPacket(buf) {
  return buf.length >= 28 && buf[0] === 0x47 && buf[1] === 0x54 && buf[2] === 0x41 && buf[3] === 0x31; // "GTA1"
}

function packetUid(buf) {
  return buf.readUInt32BE(4);
}

// --- Minimal RFC 6455 WebSocket framing (binary + ping/pong + close) ---
function wsEncode(opcode, payload) {
  const len = payload.length;
  let hdr;
  if (len < 126) {
    hdr = Buffer.alloc(2);
    hdr[0] = 0x80 | opcode;
    hdr[1] = len;
  } else if (len < 65536) {
    hdr = Buffer.alloc(4);
    hdr[0] = 0x80 | opcode;
    hdr[1] = 126;
    hdr.writeUInt16BE(len, 2);
  } else {
    hdr = Buffer.alloc(10);
    hdr[0] = 0x80 | opcode;
    hdr[1] = 127;
    hdr.writeBigUInt64BE(BigInt(len), 2);
  }
  return Buffer.concat([hdr, payload]);
}

function wsSendBin(client, buf) {
  if (client.socket.destroyed || !client.socket.writable) return;
  try {
    client.socket.write(wsEncode(0x2, buf));
  } catch {}
}

function wsHandleData(client, chunk) {
  client.buf = Buffer.concat([client.buf, chunk]);
  while (client.buf.length >= 2) {
    const b0 = client.buf[0];
    const b1 = client.buf[1];
    const opcode = b0 & 0x0f;
    const masked = (b1 & 0x80) !== 0;
    let len = b1 & 0x7f;
    let off = 2;
    if (len === 126) {
      if (client.buf.length < 4) return;
      len = client.buf.readUInt16BE(2);
      off = 4;
    } else if (len === 127) {
      if (client.buf.length < 10) return;
      len = Number(client.buf.readBigUInt64BE(2));
      off = 10;
    }
    const maskLen = masked ? 4 : 0;
    if (client.buf.length < off + maskLen + len) return;

    let payload = client.buf.subarray(off + maskLen, off + maskLen + len);
    if (masked) {
      const mask = client.buf.subarray(off, off + 4);
      const out = Buffer.allocUnsafe(len);
      for (let i = 0; i < len; i++) out[i] = payload[i] ^ mask[i & 3];
      payload = out;
    } else {
      payload = Buffer.from(payload);
    }
    client.buf = client.buf.subarray(off + maskLen + len);

    if (opcode === 0x8) {
      try { client.socket.end(wsEncode(0x8, Buffer.alloc(0))); } catch {}
      wsClients.delete(client);
      return;
    } else if (opcode === 0x9) {
      try { client.socket.write(wsEncode(0xA, payload)); } catch {}
    } else if (opcode === 0x2 && isGtaPacket(payload)) {
      const pkt = payload.subarray(0, 28);
      client.uid = packetUid(pkt);
      client.lastSeen = Date.now();
      onBrowserPacket(client, pkt);
    }
  }
}

// --- UDP Socket (:18700) for FM-1 Hardware ---
const udp = dgram.createSocket({ type: 'udp4', reuseAddr: true });

udp.on('error', (err) => {
  console.error('[UDP] error:', err.message);
});

udp.on('message', (msg, rinfo) => {
  if (!isGtaPacket(msg)) return;
  const pkt = msg.subarray(0, 28);
  const uid = packetUid(pkt);

  // Ignore our own echoed broadcast packets from browser emulators
  for (const c of wsClients) {
    if (c.uid && c.uid === uid) return;
  }

  const key = `${rinfo.address}:${rinfo.port}`;
  const isNew = !udpPeers.has(key);
  udpPeers.set(key, { address: rinfo.address, port: rinfo.port, uid, lastSeen: Date.now() });
  if (isNew) {
    console.log(`[UDP] FM-1 joined: ${key} (uid=0x${uid.toString(16)})`);
  }

  // Forward FM-1 packet -> all connected Browser Emulators
  for (const c of wsClients) {
    wsSendBin(c, pkt);
  }
  // Also unicast-forward to other known FM-1s (helps if router isolates Wi-Fi broadcasts)
  for (const [otherKey, peer] of udpPeers) {
    if (otherKey !== key) {
      udp.send(pkt, peer.port, peer.address);
    }
  }
});

function onBrowserPacket(sender, pkt) {
  // 1. Forward to all other browser tabs/devices
  for (const c of wsClients) {
    if (c !== sender) wsSendBin(c, pkt);
  }
  // 2. Broadcast to LAN UDP :18700 so any FM-1 on Home Wi-Fi immediately hears the browser!
  try {
    udp.send(pkt, UDP_PORT, '255.255.255.255');
  } catch {}
  // 3. Also unicast to every recently heard FM-1 IP
  for (const peer of udpPeers.values()) {
    try {
      udp.send(pkt, peer.port, peer.address);
    } catch {}
  }
}

// Expire stale UDP peers (>10s)
setInterval(() => {
  const now = Date.now();
  for (const [k, peer] of udpPeers) {
    if (now - peer.lastSeen > 10000) {
      udpPeers.delete(k);
      console.log(`[UDP] FM-1 timed out: ${k}`);
    }
  }
}, 3000);

// --- HTTP Static Server + WebSocket Upgrade (:8080) ---
const server = http.createServer((req, res) => {
  const urlPath = (req.url || '/').split('?')[0];
  if (urlPath === '/health') {
    const now = Date.now();
    const peers = [...udpPeers.values()].map(p => ({
      ip: p.address,
      port: p.port,
      uid: '0x' + p.uid.toString(16),
      ageMs: now - p.lastSeen,
    }));
    res.writeHead(200, { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*' });
    res.end(JSON.stringify({ ok: true, udpPeers: udpPeers.size, wsClients: wsClients.size, udpPort: UDP_PORT, peers }));
    return;
  }

  let rel = urlPath === '/' ? 'index.html' : urlPath.replace(/^\/+/, '');
  if (rel.includes('..')) {
    res.writeHead(403);
    res.end('Forbidden');
    return;
  }
  let filePath = path.join(SITE_DIR, rel);
  if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
    filePath = path.join(SITE_DIR, 'index.html');
  }
  const ext = path.extname(filePath).toLowerCase();
  res.writeHead(200, {
    'Content-Type': MIME[ext] || 'application/octet-stream',
    'Cache-Control': 'no-cache',
  });
  fs.createReadStream(filePath).pipe(res);
});

server.on('upgrade', (req, socket) => {
  const key = req.headers['sec-websocket-key'];
  if (!key) {
    socket.destroy();
    return;
  }
  const accept = crypto.createHash('sha1').update(key + WS_GUID).digest('base64');
  socket.write(
    'HTTP/1.1 101 Switching Protocols\r\n' +
    'Upgrade: websocket\r\n' +
    'Connection: Upgrade\r\n' +
    `Sec-WebSocket-Accept: ${accept}\r\n\r\n`
  );
  const client = { socket, buf: Buffer.alloc(0), uid: 0, lastSeen: Date.now() };
  wsClients.add(client);
  console.log(`[WS ] Browser connected (${wsClients.size} total)`);

  socket.on('data', (chunk) => wsHandleData(client, chunk));
  socket.on('close', () => {
    wsClients.delete(client);
    console.log(`[WS ] Browser disconnected (${wsClients.size} total)`);
  });
  socket.on('error', () => wsClients.delete(client));
});

udp.bind(UDP_PORT, '0.0.0.0', () => {
  try { udp.setBroadcast(true); } catch {}
  console.log(`[UDP] Listening on 0.0.0.0:${UDP_PORT} (broadcast enabled)`);
});

server.listen(HTTP_PORT, '0.0.0.0', () => {
  console.log(`\n=== FM1_GTA Multiplayer — LAN Wi-Fi + Browser Relay ===`);
  console.log(`  Local Emulator : http://localhost:${HTTP_PORT}/#emulator`);
  for (const ip of localIPs) {
    if (ip !== '127.0.0.1') {
      console.log(`  LAN Emulator   : http://${ip}:${HTTP_PORT}/#emulator`);
      console.log(`  WebSocket URL  : ws://${ip}:${HTTP_PORT}/ws`);
    }
  }
  console.log(`  FM-1 UDP Port  : ${UDP_PORT}`);
  console.log(`  Press Ctrl+C to stop.\n`);
});
