const { Client } = require('whatsapp-web.js');
const qrcode = require('qrcode-terminal');
const express = require('express');
const app = express();

const client = new Client();
let messages = []; // Store messages

client.on('qr', (qr) => {
    console.log('Scan this QR code with your WhatsApp:');
    qrcode.generate(qr, { small: true });
});

client.on('ready', () => {
    console.log('WhatsApp client is ready!');
});

client.on('message', (msg) => {
    // Push new messages to the array
    messages.push({
        from: msg.from,
        body: msg.body,
        timestamp: new Date().toISOString(),
    });
});

// Expose messages via an API endpoint
app.get('/messages', (req, res) => {
    res.json(messages);
});

client.initialize();
app.listen(3000, () => console.log('Server running on http://localhost:3000'));
