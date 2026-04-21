'use client';

import { useCallback, useEffect, useRef, useState } from 'react';

import type { ClientMessage, ServerMessage } from '@pokertrainer/shared';
import { serverMessageSchema } from '@pokertrainer/shared';

export type ConnectionState = 'idle' | 'connecting' | 'open' | 'closed';

export function useRankedSocket(options: {
  url: string;
  userId: string;
  displayName: string;
  autoConnect?: boolean;
}) {
  const wsRef = useRef<WebSocket | null>(null);
  const [state, setState] = useState<ConnectionState>('idle');
  const [messages, setMessages] = useState<ServerMessage[]>([]);

  const connect = useCallback(() => {
    if (wsRef.current) return;
    setState('connecting');
    const url = new URL(options.url);
    url.searchParams.set('userId', options.userId);
    url.searchParams.set('name', options.displayName);
    const ws = new WebSocket(url.toString());
    wsRef.current = ws;
    ws.addEventListener('open', () => setState('open'));
    ws.addEventListener('close', () => {
      setState('closed');
      wsRef.current = null;
    });
    ws.addEventListener('message', (ev) => {
      try {
        const parsed = serverMessageSchema.parse(JSON.parse(String(ev.data)));
        setMessages((prev) => [...prev, parsed]);
      } catch {
        /* ignore malformed */
      }
    });
  }, [options.url, options.userId, options.displayName]);

  const disconnect = useCallback(() => {
    wsRef.current?.close();
    wsRef.current = null;
    setState('closed');
  }, []);

  const send = useCallback((msg: ClientMessage) => {
    if (wsRef.current?.readyState === WebSocket.OPEN) {
      wsRef.current.send(JSON.stringify(msg));
    }
  }, []);

  useEffect(() => {
    if (options.autoConnect) connect();
    return () => {
      wsRef.current?.close();
      wsRef.current = null;
    };
  }, [options.autoConnect, connect]);

  return { state, messages, send, connect, disconnect };
}
