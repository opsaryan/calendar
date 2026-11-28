import mongoose from 'mongoose';
import app from './app.js';
import dbConnection from './database/config.js';

const PORT = process.env.PORT || 4001;

await dbConnection();

const server = app.listen(PORT, () => console.log(`Server running on port ${PORT}`));

// Kubernetes sends SIGTERM before killing the pod: finish in-flight requests, then exit
const shutdown = (signal) => {
  console.log(`${signal} received, shutting down`);
  server.close(async () => {
    await mongoose.connection.close();
    process.exit(0);
  });
  setTimeout(() => process.exit(1), 10_000).unref();
};

process.on('SIGTERM', shutdown);
process.on('SIGINT', shutdown);
