import cors from 'cors';
import express from 'express';
import mongoose from 'mongoose';
import authRouter from './routes/auth.js';
import eventsRouter from './routes/events.js';

const app = express();

// CORS
app.use(cors());

// Body parse middleware
app.use(express.json());

//#region Routes
app.use('/api/auth', authRouter);
app.use('/api/events', eventsRouter);
//#endregion

// Health route
app.get('/health', (req, res) => {
  res.json({
    ok: true,
    msg: 'API is running',
  });
});

// Readiness route: only ready when the DB connection is up
app.get('/ready', (req, res) => {
  const ready = mongoose.connection.readyState === 1;
  res.status(ready ? 200 : 503).json({ ok: ready });
});

// Unknown routes
app.use((req, res) => {
  res.status(404).json({
    ok: false,
    msg: 'Route not found',
  });
});

export default app;
