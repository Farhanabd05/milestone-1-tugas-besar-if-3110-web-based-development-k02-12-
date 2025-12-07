import { useState, useEffect, useRef } from 'react';
import { useLocation } from 'react-router-dom';
import { useChatWebSocket } from '../hooks/useChatWebSocket';
import './Chat.css';

function Chat() {
  const [chatRooms, setChatRooms] = useState([]);
  const [activeRoom, setActiveRoom] = useState(null);
  const [messages, setMessages] = useState([]);
  const [inputMsg, setInputMsg] = useState('');
  const [currentUserId, setCurrentUserId] = useState(null);
  const [userRole, setUserRole] = useState(null);
  
  // Fitur Search & Typing
  const [searchTerm, setSearchTerm] = useState('');
  const [isPartnerTyping, setIsPartnerTyping] = useState(false);
  const typingTimeoutRef = useRef(null);
  const searchTimeoutRef = useRef(null);
  
  // Pagination & Loading
  const [isLoadingMessages, setIsLoadingMessages] = useState(false);
  const [hasMoreMessages, setHasMoreMessages] = useState(false);
  const [messageOffset, setMessageOffset] = useState(0);
  const messagesContainerRef = useRef(null);
  
  const { socket, authenticated } = useChatWebSocket();
  const messagesEndRef = useRef(null);
  const location = useLocation();

  // 1. Ambil User ID & Role
  useEffect(() => {
    fetch('/api/get_user_id.php')
      .then(res => res.json())
      .then(data => {
        setCurrentUserId(data.user_id);
        setUserRole(data.role);
      });
  }, []);

  // 2. Fetch Rooms (Initial & Real-time update)
  const fetchChatRooms = async () => {
    if (!currentUserId) return;
    try {
      const res = await fetch(`/api/node/chats?userId=${currentUserId}`);
      const data = await res.json();
      if (data.success) {
        // Sort: Newest message first
        const sorted = data.data.sort((a, b) => 
            new Date(b.last_message_time || 0) - new Date(a.last_message_time || 0)
        );
        setChatRooms(sorted);
      }
    } catch (err) {
      console.error("Gagal ambil room:", err);
    }
  };

  useEffect(() => {
    if (currentUserId) fetchChatRooms();
  }, [currentUserId]);

  // 3. Auto Select Room dari URL/State
  useEffect(() => {
    const searchParams = new URLSearchParams(location.search);
    const roomIdFromUrl = searchParams.get('roomId');
    const targetId = roomIdFromUrl ? parseInt(roomIdFromUrl) : null;

    if (targetId && chatRooms.length > 0) {
      if (!activeRoom || activeRoom.room_id !== targetId) {
        const targetRoom = chatRooms.find(r => r.room_id === targetId);
        if (targetRoom) handleRoomSelect(targetRoom);
      }
    }
  }, [chatRooms, location.search]);

  // 4. Handle Select Room - Load 50 messages terakhir
  const handleRoomSelect = async (room) => {
    setActiveRoom(room);
    setMessages([]);
    setMessageOffset(0);
    setIsLoadingMessages(true);
    
    try {
      const res = await fetch(`/api/node/chats/${room.room_id}/messages?userId=${currentUserId}&limit=50&offset=0`);
      const data = await res.json();
      if (data.success) {
        setMessages(data.data);
        setHasMoreMessages(data.data.length === 50);
        setTimeout(() => scrollToBottom(), 100);
      }
    } catch (err) { 
      console.error(err); 
    } finally {
      setIsLoadingMessages(false);
    }

    // Join Socket Room
    if (socket && authenticated) {
      socket.emit('join_room', room.room_id);
    }
  };

  // 5. Load More Messages (Pagination) saat scroll ke atas
  const handleScroll = () => {
    const container = messagesContainerRef.current;
    if (!container || isLoadingMessages || !hasMoreMessages) return;

    // Cek jika scroll sampai atas (threshold 50px)
    if (container.scrollTop < 50) {
      loadMoreMessages();
    }
  };

  const loadMoreMessages = async () => {
    if (!activeRoom || isLoadingMessages || !hasMoreMessages) return;
    
    setIsLoadingMessages(true);
    const newOffset = messageOffset + 50;

    try {
      const res = await fetch(`/api/node/chats/${activeRoom.room_id}/messages?userId=${currentUserId}&limit=50&offset=${newOffset}`);
      const data = await res.json();
      
      if (data.success) {
        const olderMessages = data.data;
        if (olderMessages.length > 0) {
          // Simpan posisi scroll sebelumnya
          const scrollHeightBefore = messagesContainerRef.current.scrollHeight;
          
          // Prepend older messages
          setMessages(prev => [...olderMessages, ...prev]);
          setMessageOffset(newOffset);
          setHasMoreMessages(olderMessages.length === 50);
          
          // Restore scroll position (agar tidak loncat ke bawah)
          setTimeout(() => {
            const scrollHeightAfter = messagesContainerRef.current.scrollHeight;
            messagesContainerRef.current.scrollTop = scrollHeightAfter - scrollHeightBefore;
          }, 0);
        } else {
          setHasMoreMessages(false);
        }
      }
    } catch (err) {
      console.error(err);
    } finally {
      setIsLoadingMessages(false);
    }
  };

  useEffect(() => {
    const container = messagesContainerRef.current;
    if (container) {
      container.addEventListener('scroll', handleScroll);
      return () => container.removeEventListener('scroll', handleScroll);
    }
  }, [isLoadingMessages, hasMoreMessages, messageOffset, activeRoom]);

  // 6. Socket Listeners
  useEffect(() => {
    if (!socket) return;

    // Terima Pesan Baru
    socket.on('receive_message', (newMsg) => {
      // Update messages jika room aktif
      if (activeRoom && newMsg.room_id === activeRoom.room_id) {
        setMessages(prev => [...prev, newMsg]);
        scrollToBottom();
        setIsPartnerTyping(false);
      }
      
      // Update sidebar: move room to top & update preview
      setChatRooms(prev => {
        const updated = prev.map(room => 
          room.room_id === newMsg.room_id 
            ? { 
                ...room, 
                last_message: newMsg.message_text.substring(0, 50),
                last_message_time: newMsg.created_at,
                unread_count: activeRoom?.room_id === newMsg.room_id ? 0 : (room.unread_count || 0) + 1
              }
            : room
        );
        return updated.sort((a, b) => 
          new Date(b.last_message_time || 0) - new Date(a.last_message_time || 0)
        );
      });
    });

    // Indikator Typing
    socket.on('partner_typing', (data) => {
      if (activeRoom && data.roomId === activeRoom.room_id) {
        setIsPartnerTyping(data.isTyping);
      }
    });

    return () => {
      socket.off('receive_message');
      socket.off('partner_typing');
    };
  }, [socket, activeRoom]);

  // 7. Handle Typing dengan Debounce
  const handleInputChange = (e) => {
    setInputMsg(e.target.value);

    if (socket && activeRoom) {
      socket.emit('typing', { roomId: activeRoom.room_id, isTyping: true });

      if (typingTimeoutRef.current) clearTimeout(typingTimeoutRef.current);
      typingTimeoutRef.current = setTimeout(() => {
        socket.emit('typing', { roomId: activeRoom.room_id, isTyping: false });
      }, 3000);
    }
  };

  const handleSend = (e) => {
    e.preventDefault();
    if (!inputMsg.trim() || !activeRoom) return;

    const payload = {
      roomId: activeRoom.room_id,
      senderId: currentUserId,
      message: inputMsg
    };

    socket.emit('send_message', payload);
    socket.emit('typing', { roomId: activeRoom.room_id, isTyping: false });
    setInputMsg('');
  };

  const scrollToBottom = () => {
    messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
  };

  // 8. Search dengan Debounce 300ms
  const [debouncedSearch, setDebouncedSearch] = useState('');

  useEffect(() => {
    if (searchTimeoutRef.current) clearTimeout(searchTimeoutRef.current);
    
    searchTimeoutRef.current = setTimeout(() => {
      setDebouncedSearch(searchTerm);
    }, 300);

    return () => clearTimeout(searchTimeoutRef.current);
  }, [searchTerm]);

  const filteredRooms = chatRooms.filter(room => 
    room.partner_name.toLowerCase().includes(debouncedSearch.toLowerCase())
  );

  // 9. Helper: Format Time
  const formatTime = (isoString) => {
    if (!isoString) return '';
    const date = new Date(isoString);
    return date.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
  };

  const formatRelativeTime = (isoString) => {
    if (!isoString) return '';
    const date = new Date(isoString);
    const now = new Date();
    const diffMs = now - date;
    const diffMins = Math.floor(diffMs / 60000);
    const diffHours = Math.floor(diffMs / 3600000);
    const diffDays = Math.floor(diffMs / 86400000);

    if (diffMins < 1) return 'Baru saja';
    if (diffMins < 60) return `${diffMins} menit lalu`;
    if (diffHours < 24) return `${diffHours} jam lalu`;
    if (diffDays === 1) return 'Kemarin';
    if (diffDays < 7) return `${diffDays} hari lalu`;
    
    return date.toLocaleDateString('id-ID', { day: 'numeric', month: 'short' });
  };

  // 10. Truncate Helper
  const truncate = (str, maxLen) => {
    if (!str) return '';
    return str.length > maxLen ? str.substring(0, maxLen) + '...' : str;
  };

  return (
    <div className="chat-layout">
      {/* === SIDEBAR === */}
      <div className="chat-sidebar">
        <div className="sidebar-header">
          <h3>💬 Chat</h3>
          <div className="search-container">
            <span>🔍</span>
            <input 
              type="text" 
              placeholder="Cari chat..." 
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
        </div>

        <div className="room-list">
          {filteredRooms.length === 0 ? (
            <div className="empty-state-sidebar">
              <div style={{fontSize: '48px', marginBottom: '10px'}}>💬</div>
              <p>Belum ada percakapan</p>
              {userRole === 'BUYER' && (
                <button className="btn-start-chat" onClick={() => alert('Fitur "Mulai Chat" coming soon!')}>
                  Mulai Chat
                </button>
              )}
            </div>
          ) : (
            filteredRooms.map(room => (
              <div 
                key={room.room_id} 
                className={`room-card ${activeRoom?.room_id === room.room_id ? 'active' : ''}`}
                onClick={() => handleRoomSelect(room)}
              >
                <div className="room-avatar">
                  {room.partner_image && room.partner_image !== 'placeholder.png' ? (
                    <img src={room.partner_image} alt="Avatar" />
                  ) : (
                    <span>{room.partner_name.charAt(0).toUpperCase()}</span>
                  )}
                </div>
                <div className="room-info">
                  <div className="room-top">
                    <span className="room-name">{room.partner_name}</span>
                    <span className="room-time">{formatRelativeTime(room.last_message_time)}</span>
                  </div>
                  <div className="room-bottom">
                    <span className="last-msg">{truncate(room.last_message, 50) || 'Belum ada pesan'}</span>
                    {room.unread_count > 0 && (
                      <span className="unread-badge">{room.unread_count}</span>
                    )}
                  </div>
                </div>
              </div>
            ))
          )}
        </div>
      </div>

      {/* === MAIN CHAT AREA === */}
      <div className="chat-main">
        {!activeRoom ? (
          <div className="empty-state">
            <div style={{fontSize: '80px', marginBottom: '20px'}}>💬</div>
            <h3>Selamat Datang di Nimonspedia Chat</h3>
            <p>Pilih percakapan di sebelah kiri untuk mulai mengobrol dengan Penjual atau Pembeli.</p>
          </div>
        ) : (
          <>
            {/* Header */}
            <div className="chat-header">
              <div className="room-avatar" style={{width: 40, height: 40, marginRight: 12, fontSize: '16px'}}>
                {activeRoom.partner_image && activeRoom.partner_image !== 'placeholder.png' ? (
                  <img src={activeRoom.partner_image} alt="Avatar" style={{width: '100%', height: '100%', borderRadius: '50%', objectFit: 'cover'}} />
                ) : (
                  <span>{activeRoom.partner_name.charAt(0).toUpperCase()}</span>
                )}
              </div>
              <div className="header-info">
                <h4>{activeRoom.partner_name}</h4>
                <div className="typing-indicator">
                  {isPartnerTyping ? `${activeRoom.partner_name} sedang mengetik...` : ''}
                </div>
              </div>
            </div>

            {/* Messages */}
            <div className="messages-container" ref={messagesContainerRef}>
              {/* Loading Skeleton sementara */}
              {isLoadingMessages && messages.length === 0 ? (
                <div className="loading-skeleton">
                  <div className="skeleton-header">
                    <div className="skeleton-avatar"></div>
                    <div className="skeleton-name"></div>
                  </div>
                  <div className="skeleton-message"></div>
                  <div className="skeleton-message short"></div>
                </div>
              ) : (
                messages.map((msg, idx) => {
                  const isMe = String(msg.sender_id) === String(currentUserId);
                  return (
                    <div key={idx} className={`message-wrapper ${isMe ? 'self' : 'other'}`}>
                      <div className={`chat-bubble ${isMe ? 'self' : 'other'}`}>
                        {msg.message_text}
                        <div className="msg-meta">
                           <span className="msg-time">{formatTime(msg.created_at)}</span>
                           {isMe && <span className="msg-status">✓</span>} {/* Centang status */}
                        </div>
                      </div>
                    </div>
                  );
                })
              )}
              <div ref={messagesEndRef} />
            </div>

            {/* Input */}
            <form className="chat-input-container" onSubmit={handleSend}>
              <input 
                type="text" 
                value={inputMsg}
                onChange={handleInputChange}
                placeholder="Ketik pesan..."
              />
              <button type="submit" className="btn-send">
                 ➤
              </button>
            </form>
          </>
        )}
      </div>
    </div>
  );
}

export default Chat;