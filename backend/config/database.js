const mongoose = require('mongoose');
const logger   = require('./logger');

const connectDB = async (retries = 5) => {
  try {
    const conn = await mongoose.connect(process.env.MONGODB_URI, {
      serverSelectionTimeoutMS: 10000,
      socketTimeoutMS: 45000,
    });
    logger.info(`✅ MongoDB connected: ${conn.connection.host}`);
  } catch (err) {
    if (retries === 0) {
      logger.error('❌ MongoDB failed after all retries. Exiting.');
      process.exit(1);
    }
    logger.warn(`MongoDB failed. Retrying in 5s... (${retries} left)`);
    await new Promise((r) => setTimeout(r, 5000));
    return connectDB(retries - 1);
  }
};

mongoose.connection.on('disconnected', () => logger.warn('MongoDB disconnected.'));
mongoose.connection.on('reconnected',  () => logger.info('MongoDB reconnected.'));

module.exports = connectDB;
