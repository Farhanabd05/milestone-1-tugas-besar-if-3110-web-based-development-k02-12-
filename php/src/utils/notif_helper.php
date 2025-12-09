<?php

function sendNotificationToNode($userId, $title, $message, $url = '/') {
    // Alamat service nodejs di docker-compose adalah 'nodejs' port 3001
    $nodeUrl = 'http://nodejs:3001/internal/send-notification';
    
    $data = json_encode([
        'userId' => $userId,
        'title' => $title,
        'message' => $message,
        'url' => $url
    ]);
    
    $options = [
        'http' => [
            'header'  => "Content-type: application/json\r\n",
            'method'  => 'POST',
            'content' => $data,
            'ignore_errors' => true,
            'timeout' => 2 // Timeout cepat agar PHP tidak menunggu lama
        ]
    ];
    
    $context  = stream_context_create($options);
    // Gunakan @ untuk suppress error jika Node.js mati, agar order tetap jalan
    @file_get_contents($nodeUrl, false, $context);
}
?>