import { useEffect, useState } from 'react';
import io from 'socket.io-client';

export function useChatWebSocket() {
  const [socket, setSocket] = useState(null);
  const [authenticated, setAuthenticated] = useState(false);

  useEffect(() => {
    const newSocket = io('http://localhost:3001/chat', {
      transports: ['websocket'],
      reconnection: true
    });

    newSocket.on('connect', () => {
      console.log('💬 Connected to chat socket');
      setAuthenticated(true);
    });

    newSocket.on('disconnect', () => {
      console.log('💬 Disconnected from chat socket');
      setAuthenticated(false);
    });

    setSocket(newSocket);

    return () => newSocket.close();
  }, []);

  return { socket, authenticated };
}