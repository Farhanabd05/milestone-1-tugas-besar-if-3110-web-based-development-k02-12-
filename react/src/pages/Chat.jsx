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
  
  const [searchTerm, setSearchTerm] = useState('');
  const [isPartnerTyping, setIsPartnerTyping] = useState(false);
  
  // REFS PENTING (Untuk mengatasi bug pindah chat)
  const activeRoomRef = useRef(null); 
  const typingTimeoutRef = useRef(null);
  const messagesEndRef = useRef(null);
  
  const { socket, authenticated } = useChatWebSocket();
  const location = useLocation();

  // 1. Sinkronisasi State activeRoom ke Ref
  // Ini trik agar socket bisa baca room terbaru tanpa perlu restart listener
  useEffect(() => {
    activeRoomRef.current = activeRoom;
  }, [activeRoom]);

  // 2. Ambil User ID Saya
  useEffect(() => {
    fetch('/api/get_user_id.php')
      .then(res => res.json())
      .then(data => setCurrentUserId(data.user_id));
  }, []);

  // 3. Fetch Rooms Awal
  const fetchChatRooms = async () => {
    if (!currentUserId) return;
    try {
      const res = await fetch(`/api/node/chats?userId=${currentUserId}`);
      const data = await res.json();
      if (data.success) {
        // Sort: Pesan terbaru di atas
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

  // 4. Auto Select Room dari URL
  useEffect(() => {
    const searchParams = new URLSearchParams(location.search);
    const roomIdFromUrl = searchParams.get('roomId');
    const targetId = roomIdFromUrl ? parseInt(roomIdFromUrl) : null;

    if (targetId && chatRooms.length > 0) {
      // Cek apakah room sudah aktif, jika belum baru pindah
      if (!activeRoom || parseInt(activeRoom.room_id) !== targetId) {
        const targetRoom = chatRooms.find(r => parseInt(r.room_id) === targetId);
        if (targetRoom) handleRoomSelect(targetRoom);
      }
    }
  }, [chatRooms, location.search]);

  // 5. Handle Klik Room
  const handleRoomSelect = (room) => {
    // Set state room aktif
    setActiveRoom(room);
    setMessages([]); // Kosongkan pesan lama biar tidak kedip
    setIsPartnerTyping(false);

    // Ambil history pesan
    fetchMessages(room.room_id);
    
    if (socket && authenticated) {
      // Join room socket
      socket.emit('join_room', room.room_id);
      // Tandai sudah dibaca
      socket.emit('mark_as_read', { roomId: room.room_id });
      
      // Hapus badge unread secara visual
      setChatRooms(prevRooms => prevRooms.map(r => {
        if (parseInt(r.room_id) === parseInt(room.room_id)) {
            return { ...r, unread_count: 0 };
        }
        return r;
      }));
    }
  };

  const fetchMessages = async (roomId) => {
    try {
      const res = await fetch(`/api/node/chats/${roomId}/messages?userId=${currentUserId}`);
      const data = await res.json();
      if (data.success) {
        setMessages(data.data);
        scrollToBottom();
      }
    } catch (err) { console.error(err); }
  };

  // 6. LOGIKA SOCKET UTAMA (Perbaikan Bug "Mental Balik")
  useEffect(() => {
    if (!socket) return;

    // Handler Pesan Masuk
    const handleReceiveMessage = (newMsg) => {
      const msgRoomId = parseInt(newMsg.room_id);
      
      // PENTING: Gunakan Ref untuk cek room aktif (bukan state activeRoom)
      // Ini mencegah socket listener ter-reset
      const currentActiveId = activeRoomRef.current ? parseInt(activeRoomRef.current.room_id) : null;
      const isViewingChat = msgRoomId === currentActiveId;

      // A. Jika sedang melihat chat ini -> Update Bubble & Scroll
      if (isViewingChat) {
        setMessages(prev => [...prev, newMsg]);
        scrollToBottom();
        setIsPartnerTyping(false);
        socket.emit('mark_as_read', { roomId: msgRoomId });
      }

      // B. Update Sidebar (Bubble & Sorting)
      setChatRooms(prevRooms => {
        const roomIndex = prevRooms.findIndex(r => parseInt(r.room_id) === msgRoomId);
        
        if (roomIndex === -1) {
            fetchChatRooms(); // Room baru belum ada di list, fetch ulang
            return prevRooms;
        }

        const targetRoom = { ...prevRooms[roomIndex] };
        
        // Update teks preview
        targetRoom.last_message = newMsg.message_text;
        targetRoom.last_message_time = newMsg.created_at;

        // Logic Badge: Hanya tambah jika KITA TIDAK sedang melihat chat itu
        if (!isViewingChat) {
            const currentCount = parseInt(targetRoom.unread_count || 0);
            targetRoom.unread_count = currentCount + 1;
        } else {
            targetRoom.unread_count = 0;
        }

        // Pindahkan ke paling atas (Sorting)
        const otherRooms = prevRooms.filter((_, idx) => idx !== roomIndex);
        return [targetRoom, ...otherRooms];
      });
    };

    const handlePartnerTyping = (data) => {
        const currentActiveId = activeRoomRef.current ? parseInt(activeRoomRef.current.room_id) : null;
        // Hanya update typing jika di room yang sama
        if (currentActiveId && parseInt(data.roomId) === currentActiveId) {
            setIsPartnerTyping(data.isTyping);
        }
    };

    // Daftarkan listener
    socket.on('receive_message', handleReceiveMessage);
    socket.on('partner_typing', handlePartnerTyping);

    // Cleanup saat unmount / socket berubah
    return () => {
      socket.off('receive_message', handleReceiveMessage);
      socket.off('partner_typing', handlePartnerTyping);
    };
    
    // PERHATIKAN: Dependency array HANYA [socket]. 
    // activeRoom TIDAK dimasukkan agar listener tidak restart saat ganti chat.
  }, [socket]); 


  // 7. Handle Kirim Pesan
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
    setTimeout(() => {
        messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
    }, 100);
  };

  // Helper Formatter
  const formatTime = (isoString) => {
    if (!isoString) return '';
    const date = new Date(isoString);
    return date.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
  };

  const formatSidebarTime = (isoString) => {
     if (!isoString) return '';
     const date = new Date(isoString);
     const now = new Date();
     const isToday = date.getDate() === now.getDate() && date.getMonth() === now.getMonth();
     return isToday ? formatTime(isoString) : date.toLocaleDateString('id-ID', { day: 'numeric', month: 'short' });
  };

  const filteredRooms = chatRooms.filter(room => 
    room.partner_name.toLowerCase().includes(searchTerm.toLowerCase())
  );

  return (
    <div className="chat-layout">
      {/* Sidebar */}
      <div className="chat-sidebar">
        <div className="sidebar-header">
           <div className="search-container">
             <span className="search-icon">🔍</span>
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
            <div className="empty-room-text">Tidak ada percakapan</div>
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
                    <span className="room-time">{formatSidebarTime(room.last_message_time)}</span>
                  </div>
                  <div className="room-bottom">
                    <span className="last-msg">
                        {room.last_message || 'Belum ada pesan'}
                    </span>
                    {parseInt(room.unread_count) > 0 && (
                        <span className="unread-badge">{room.unread_count}</span>
                    )}
                  </div>
                </div>
              </div>
            ))
          )}
        </div>
      </div>

      {/* Main Chat */}
      <div className="chat-main">
        {!activeRoom ? (
          <div className="empty-state">
            <div className="empty-state-icon">💬</div>
            <h3>Selamat Datang di Nimonspedia Chat</h3>
            <p>Pilih percakapan di sebelah kiri untuk mulai mengobrol.</p>
          </div>
        ) : (
          <>
            <div className="chat-header">
               <div className="header-avatar">
                  <span>{activeRoom.partner_name.charAt(0)}</span>
               </div>
               <div className="header-info">
                 <h4>{activeRoom.partner_name}</h4>
                 {isPartnerTyping && (
                    <div className="typing-indicator">sedang mengetik...</div>
                 )}
               </div>
            </div>

            <div className="messages-container">
              {messages.map((msg, idx) => {
                const isMe = String(msg.sender_id) === String(currentUserId);
                return (
                  <div key={idx} className={`message-wrapper ${isMe ? 'self' : 'other'}`}>
                    <div className={`chat-bubble ${isMe ? 'self' : 'other'}`}>
                      {msg.message_text}
                      <div className="msg-meta">
                         <span className="msg-time">{formatTime(msg.created_at)}</span>
                         {isMe && <span className="msg-status">✓</span>}
                      </div>
                    </div>
                  </div>
                );
              })}
              <div ref={messagesEndRef} />
            </div>

            <form className="chat-input-container" onSubmit={handleSend}>
              <input 
                type="text" 
                value={inputMsg}
                onChange={handleInputChange}
                placeholder="Ketik pesan..."
              />
              <button type="submit" className="btn-send">➤</button>
            </form>
          </>
        )}
      </div>
    </div>
  );
}

export default Chat;
