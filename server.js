
const express = require('express');
const admin = require('firebase-admin');
const bodyParser = require('body-parser');
const cors = require('cors');

const serviceAccount = require('./club-connect-bpa-firebase-adminsdk-fbsvc-2ff43c37dd.json');
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const app = express();
app.use(cors());
app.use(bodyParser.json());

// POST /send-notification
app.post('/send-notification', async (req, res) => {
  const { token, title, body } = req.body;
  if (!token || !title || !body) {
    return res.status(400).json({ error: 'token, title, and body are required' });
  }
  const message = {
    token,
    notification: { title, body },
    data: { type: 'event', title, body },
  };
  try {
    const response = await admin.messaging().send(message);
    res.json({ success: true, response });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  const url = `http://ipv4 address:${PORT}`;
  console.log(`Server running at ${url}`);
  console.log(`Send notifications via: ${url}/send-notification`);
});
