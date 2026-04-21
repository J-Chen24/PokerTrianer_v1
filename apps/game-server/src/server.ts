import { createServer as createHttpServer, type IncomingMessage, type Server as HttpServer } from 'node:http';

import { WebSocketServer, WebSocket } from 'ws';

import {
  clientMessageSchema,
  type ClientMessage,
  type ServerMessage,
  serverMessageSchema,
} from '@pokertrainer/shared';

import { verifyToken } from './auth';
import { MatchHub } from './matchHub';
import { SessionRegistry } from './sessionRegistry';

export interface ServerOptions {
  port: number;
  skipAuth?: boolean;
}

export interface RunningServer {
  http: HttpServer;
  wss: WebSocketServer;
  hub: MatchHub;
  sessions: SessionRegistry;
  ready: Promise<void>;
  close(): Promise<void>;
}

export function createServer(options: ServerOptions): RunningServer {
  const http = createHttpServer((req, res) => {
    if (req.url === '/health') {
      res.writeHead(200, { 'content-type': 'application/json' });
      res.end(JSON.stringify({ ok: true, ts: Date.now() }));
      return;
    }
    res.writeHead(404);
    res.end();
  });

  const sessions = new SessionRegistry();
  const hub = new MatchHub(sessions);
  const wss = new WebSocketServer({ noServer: true });

  http.on('upgrade', async (req, socket, head) => {
    try {
      const url = new URL(req.url ?? '/', 'http://localhost');
      const token = url.searchParams.get('token');
      const displayName = url.searchParams.get('name') ?? 'guest';
      let userId: string;
      if (options.skipAuth) {
        userId = url.searchParams.get('userId') ?? `guest-${Date.now()}`;
      } else {
        if (!token) throw new Error('missing token');
        const claims = await verifyToken(token);
        userId = claims.sub;
      }

      wss.handleUpgrade(req, socket, head, (ws) => {
        handleConnection(ws, req, { userId, displayName }, hub, sessions);
      });
    } catch {
      socket.write('HTTP/1.1 401 Unauthorized\r\n\r\n');
      socket.destroy();
    }
  });

  const ready = new Promise<void>((resolve) => {
    http.listen(options.port, () => resolve());
  });

  return {
    http,
    wss,
    hub,
    sessions,
    ready,
    async close() {
      wss.close();
      hub.shutdown();
      await new Promise<void>((resolve) => http.close(() => resolve()));
    },
  };
}

function handleConnection(
  ws: WebSocket,
  _req: IncomingMessage,
  ctx: { userId: string; displayName: string },
  hub: MatchHub,
  sessions: SessionRegistry,
) {
  const send = (msg: ServerMessage) => {
    const parsed = serverMessageSchema.parse(msg);
    ws.send(JSON.stringify(parsed));
  };
  const session = sessions.attach(ctx.userId, ctx.displayName, send);

  ws.on('message', (raw) => {
    try {
      const payload = JSON.parse(String(raw));
      const msg: ClientMessage = clientMessageSchema.parse(payload);
      hub.handle(session, msg);
    } catch (err) {
      send({ type: 'error', code: 'bad_request', message: String(err) });
    }
  });

  ws.on('close', () => {
    sessions.detach(session);
    hub.onDisconnect(session);
  });

  // Keepalive ping every 15s
  const ping = setInterval(() => {
    if (ws.readyState === ws.OPEN) send({ type: 'ping', ts: Date.now() });
  }, 15_000);
  ws.on('close', () => clearInterval(ping));
}
