import { useState, useEffect, useRef } from 'react';
import { useLocation, useNavigate } from 'react-router-dom'; // [FIX] Tambah useNavigate
import { useChatWebSocket } from '../hooks/useChatWebSocket';
import './Chat.css';

function Chat() {
  const [chatRooms, setChatRooms] = useState([]);
  const [activeRoom, setActiveRoom] = useState(null);
  const [messages, setMessages] = useState([]);
  const [inputMsg, setInputMsg] = useState('');
  const [currentUserId, setCurrentUserId] = useState(null);
  
  const [previewItem, setPreviewItem] = useState(null);
  const [searchTerm, setSearchTerm] = useState('');

  // REFS
  const activeRoomRef = useRef(null); 
  const messagesEndRef = useRef(null);
  const fileInputRef = useRef(null);
  
  const { socket, authenticated } = useChatWebSocket();
  const location = useLocation();
  const navigate = useNavigate(); // [FIX] Init navigasi

  // 1. Sync Ref
  useEffect(() => {
    activeRoomRef.current = activeRoom;
  }, [activeRoom]);

  // 2. Initial Setup
  useEffect(() => {
    fetch('/api/get_user_id.php')
      .then(res => res.json())
      .then(data => {
        if (data.user_id) {
            setCurrentUserId(data.user_id);
            fetchChatRooms(data.user_id);
        }
      });
  }, []);

  const fetchChatRooms = async (userId) => {
    try {
      const res = await fetch(`/api/node/chats?userId=${userId}`);
      const data = await res.json();
      if (data.success) {
        setChatRooms(data.data);
      }
    } catch (err) { console.error(err); }
  };

  // 3. Auto Select Room dari URL (Logic Penjaga)
  useEffect(() => {
    const searchParams = new URLSearchParams(location.search);
    const roomIdFromUrl = searchParams.get('roomId');
    
    // Tangkap Preview Produk
    const productData = searchParams.get('previewProduct');
    if (productData && !previewItem) {
        try { setPreviewItem(JSON.parse(productData)); } catch (e) {}
    }

    if (roomIdFromUrl && chatRooms.length > 0) {
      const targetId = parseInt(roomIdFromUrl);
      
      // Cek apakah room yang diminta valid (ada di list)
      const targetRoom = chatRooms.find(r => parseInt(r.room_id) === targetId);
      
      if (targetRoom) {
          // Hanya set jika belum aktif
          if (!activeRoom || parseInt(activeRoom.room_id) !== targetId) {
             handleRoomSelect(targetRoom, false); // False = Jangan navigate lagi (karena udah di URL)
          }
      }
    }
  }, [chatRooms, location.search]);

  // 4. Handle Ganti Room (Manual Click)
  const handleRoomSelect = (room, shouldNavigate = true) => {
    // Jangan lakukan apa-apa jika klik room yang sama
    if (activeRoom && parseInt(activeRoom.room_id) === parseInt(room.room_id)) return;

    setActiveRoom(room);
    setMessages([]); // Bersihkan layar
    fetchMessages(room.room_id);
    
    // [FIX] Update URL agar sinkron
    if (shouldNavigate) {
        navigate(`?roomId=${room.room_id}`, { replace: true });
    }
    
    if (socket && authenticated) {
      socket.emit('join_room', room.room_id);
      socket.emit('mark_as_read', { roomId: room.room_id });
      
      setChatRooms(prev => prev.map(r => 
        parseInt(r.room_id) === parseInt(room.room_id) ? { ...r, unread_count: 0 } : r
      ));
    }
  };

  const fetchMessages = async (roomId) => {
    try {
      const uid = currentUserId; 
      if(!uid) return;
      const res = await fetch(`/api/node/chats/${roomId}/messages?userId=${uid}`);
      const data = await res.json();
      if (data.success) {
        setMessages(data.data);
        scrollToBottom();
      }
    } catch (err) { console.error(err); }
  };

  // 5. SOCKET LISTENER (Stabil)
  useEffect(() => {
    if (!socket) return;

    const handleReceiveMessage = (newMsg) => {
      const msgRoomId = parseInt(newMsg.room_id);
      const currentActiveId = activeRoomRef.current ? parseInt(activeRoomRef.current.room_id) : null;
      const isViewing = msgRoomId === currentActiveId;

      if (isViewing) {
        setMessages(prev => [...prev, newMsg]);
        scrollToBottom();
        socket.emit('mark_as_read', { roomId: msgRoomId });
      }

      setChatRooms(prevRooms => {
        const roomIndex = prevRooms.findIndex(r => parseInt(r.room_id) === msgRoomId);
        if (roomIndex === -1) {
            // Jika room baru, mungkin perlu fetch ulang agar muncul di list
            if (!isViewing) fetchChatRooms(currentUserId); 
            return prevRooms;
        }

        const updatedRooms = [...prevRooms];
        const targetRoom = { ...updatedRooms[roomIndex] };

        // Update Preview
        if (newMsg.message_type === 'image') targetRoom.last_message = '📷 Gambar';
        else if (newMsg.message_type === 'product') targetRoom.last_message = '📦 Produk';
        else targetRoom.last_message = newMsg.message_text;
        
        targetRoom.last_message_time = newMsg.created_at;

        // Logic Badge
        if (!isViewing) {
            targetRoom.unread_count = parseInt(targetRoom.unread_count || 0) + 1;
        } else {
            targetRoom.unread_count = 0;
        }

        updatedRooms[roomIndex] = targetRoom;
        
        // Opsional: Sorting (Naikkan ke atas)
        // const otherRooms = updatedRooms.filter((_, i) => i !== roomIndex);
        // return [targetRoom, ...otherRooms];
        
        return updatedRooms;
      });
    };

    socket.on('receive_message', handleReceiveMessage);

    // Re-join saat reconnect
    if (authenticated && activeRoomRef.current) {
        socket.emit('join_room', activeRoomRef.current.room_id);
    }

    return () => {
      socket.off('receive_message', handleReceiveMessage);
    };
  }, [socket, authenticated]); 

  // 6. Handle Upload Gambar (Ke PHP)
  const handleFileUpload = async (e) => {
    const file = e.target.files[0];
    
    // [FIX 1] Reset value input agar event onChange bisa jalan lagi kalau user pilih file yang sama
    e.target.value = null; 

    if (!file) return;

    // [FIX 2] Validasi Ukuran di Client Dulu (Biar gak buang waktu upload kalau kegedean)
    if (file.size > 5 * 1024 * 1024) {
        alert("File terlalu besar! Maksimal 5MB.");
        return;
    }

    const formData = new FormData();
    formData.append('image', file);

    // Kasih feedback visual loading
    const attachBtn = document.querySelector('.btn-attach');
    const originalBtnContent = attachBtn.innerHTML;
    attachBtn.innerHTML = '⏳';
    attachBtn.disabled = true;

    try {
        const res = await fetch('/api/chat_upload.php', { method: 'POST', body: formData });
        const data = await res.json();

        if (data.success) {
            const payload = {
                roomId: activeRoom.room_id,
                senderId: currentUserId,
                message: '',
                type: 'image',
                attachment: { url: data.url } 
            };
            socket.emit('send_message', payload);
        } else {
            console.error("Upload Error Detail:", data); // Lihat console kalau error
            alert('Upload gagal: ' + data.message);
        }
    } catch (err) { 
        console.error(err); 
        alert('Error koneksi upload'); 
    } finally {
        // Balikin tombol
        attachBtn.innerHTML = originalBtnContent;
        attachBtn.disabled = false;
    }
  };

  const handleSend = (e) => {
    e.preventDefault();
    if (!inputMsg.trim() || !activeRoom) return;
    const payload = {
      roomId: activeRoom.room_id,
      senderId: currentUserId,
      message: inputMsg,
      type: 'text'
    };
    socket.emit('send_message', payload);
    setInputMsg('');
  };

  const sendProductPreview = () => {
      if (!previewItem || !activeRoom) return;
      socket.emit('send_message', {
          roomId: activeRoom.room_id,
          senderId: currentUserId,
          message: `Produk: ${previewItem.name}`,
          type: 'product',
          attachment: previewItem
      });
      setPreviewItem(null);
  };

  const scrollToBottom = () => {
    setTimeout(() => messagesEndRef.current?.scrollIntoView({ behavior: "smooth" }), 100);
  };

  // Helpers
  const formatTime = (iso) => iso ? new Date(iso).toLocaleTimeString('id-ID', {hour:'2-digit', minute:'2-digit'}) : '';
  const filteredRooms = chatRooms.filter(r => r.partner_name.toLowerCase().includes(searchTerm.toLowerCase()));

  return (
    <div className="chat-layout">
      {/* Sidebar */}
      <div className="chat-sidebar">
        <div className="sidebar-header">
           <div className="search-container">
             <input type="text" placeholder="Cari chat..." value={searchTerm} onChange={(e) => setSearchTerm(e.target.value)} />
           </div>
        </div>
        <div className="room-list">
          {filteredRooms.map(room => (
            <div key={room.room_id} 
                 className={`room-card ${activeRoom?.room_id === room.room_id ? 'active' : ''}`}
                 onClick={() => handleRoomSelect(room)}>
                <div className="room-avatar">
                    {room.partner_image && room.partner_image !== 'placeholder.png' 
                        ? <img src={room.partner_image} onError={(e)=>e.target.style.display='none'}/> 
                        : <span>{room.partner_name.charAt(0)}</span>
                    }
                </div>
                <div className="room-info">
                    <div className="room-top">
                        <span className="room-name">{room.partner_name}</span>
                        <span className="room-time">{formatTime(room.last_message_time)}</span>
                    </div>
                    <div className="room-bottom">
                        <span className="last-msg">{room.last_message}</span>
                        {parseInt(room.unread_count) > 0 && <span className="unread-badge">{room.unread_count}</span>}
                    </div>
                </div>
            </div>
          ))}
        </div>
      </div>

      {/* Main Chat */}
      <div className="chat-main">
        {!activeRoom ? (
          <div className="empty-state"><h3>Pilih percakapan</h3></div>
        ) : (
          <>
            <div className="chat-header"><h4>{activeRoom.partner_name}</h4></div>
            
            <div className="messages-container">
              {messages.map((msg, idx) => {
                const isMe = String(msg.sender_id) === String(currentUserId);
                let attach = msg.attachment_info;
                if (typeof attach === 'string') { try { attach = JSON.parse(attach); } catch(e){} }

                return (
                  <div key={idx} className={`message-wrapper ${isMe ? 'self' : 'other'}`}>
                    <div className={`chat-bubble ${isMe ? 'self' : 'other'}`}>
                      {msg.message_type === 'image' && attach && (
                          <div className="msg-image-container">
                              <img src={attach.url} className="msg-image" alt="img" />
                          </div>
                      )}
                      {msg.message_type === 'product' && attach && (
                          <a href={`/product_details.php?product_id=${attach.id}`} target="_blank" className="product-card-bubble">
                              <img src={attach.image} style={{width:50, height:50, objectFit:'cover'}} />
                              <div>
                                  <div style={{fontWeight:'bold', fontSize:13}}>{attach.name}</div>
                                  <div style={{color:'green', fontSize:12}}>Rp {parseInt(attach.price).toLocaleString()}</div>
                              </div>
                          </a>
                      )}
                      {(msg.message_text || (!attach && msg.message_type === 'text')) && 
                        <div>{msg.message_text}</div>
                      }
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

            {/* Preview Bar */}
            {previewItem && (
                <div className="preview-bar">
                    <div>Kirim: <strong>{previewItem.name}</strong></div>
                    <div>
                        <button className="btn-send" style={{width:'auto', padding:'0 10px', fontSize:14}} onClick={sendProductPreview}>Kirim</button>
                        <button onClick={() => setPreviewItem(null)} style={{border:'none', background:'none', cursor:'pointer', marginLeft:10}}>✕</button>
                    </div>
                </div>
            )}

            <form className="chat-input-container" onSubmit={handleSend}>
               <input type="file" ref={fileInputRef} style={{display:'none'}} onChange={handleFileUpload} accept="image/*" />
               <button type="button" className="btn-attach" onClick={() => fileInputRef.current.click()}>📎</button>
               <input type="text" value={inputMsg} onChange={(e) => setInputMsg(e.target.value)} placeholder="Tulis pesan..." />
               <button type="submit" className="btn-send">➤</button>
            </form>
          </>
        )}
      </div>
    </div>
  );
}

export default Chat;