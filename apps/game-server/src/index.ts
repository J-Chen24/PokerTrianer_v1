import { createServer } from './server';

const port = Number.parseInt(process.env.PORT ?? '3001', 10);
const skipAuth = process.env.SKIP_AUTH === '1' || process.env.NODE_ENV !== 'production';

createServer({ port, skipAuth });
console.log(
  `[game-server] listening on ws://localhost:${port} (skipAuth=${skipAuth ? 'on' : 'off'})`,
);
