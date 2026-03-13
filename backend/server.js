require('dotenv').config();
const express      = require('express');
const helmet       = require('helmet');
const cors         = require('cors');
const compression  = require('compression');
const mongoSanitize = require('express-mongo-sanitize');
const xssClean     = require('xss-clean');
const hpp          = require('hpp');
const rateLimit    = require('express-rate-limit');
const morgan       = require('morgan');
const path         = require('path');

const connectDB              = require('./config/database');
const logger                 = require('./config/logger');
const { notFound, errorHandler } = require('./middleware/errorHandler');

const app = express();

// ─── Security headers ─────────────────────────────────────────────────────────
app.use(helmet());
app.use(helmet.crossOriginResourcePolicy({ policy: 'cross-origin' })); // allow Flutter to load images

// ─── CORS ─────────────────────────────────────────────────────────────────────
const allowedOrigins = process.env.ALLOWED_ORIGINS
  ? process.env.ALLOWED_ORIGINS.split(',').map((o) => o.trim())
  : [];

app.use(cors({
  origin: (origin, cb) => {
    if (!origin) return cb(null, true); // mobile apps have no origin
    if (allowedOrigins.length === 0 || allowedOrigins.includes(origin)) return cb(null, true);
    cb(new Error(`CORS: ${origin} not allowed`));
  },
  credentials: true,
  methods: ['GET','POST','PUT','PATCH','DELETE','OPTIONS'],
  allowedHeaders: ['Content-Type','Authorization'],
}));

// ─── Rate limiting ────────────────────────────────────────────────────────────
app.use('/api/', rateLimit({
  windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS || '900000'),
  max:      parseInt(process.env.RATE_LIMIT_MAX || '100'),
  standardHeaders: true, legacyHeaders: false,
  message: { success: false, message: 'Too many requests. Try again later.' },
}));

app.use('/api/admin/login', rateLimit({
  windowMs: 15 * 60 * 1000, max: 10,
  message: { success: false, message: 'Too many login attempts. Wait 15 minutes.' },
}));

// ─── Body parsing ─────────────────────────────────────────────────────────────
app.use(express.json({ limit: '10kb' }));
app.use(express.urlencoded({ extended: true, limit: '10kb' }));

// ─── Compression & sanitization ───────────────────────────────────────────────
app.use(compression());
app.use(mongoSanitize());
app.use(xssClean());
app.use(hpp());

// ─── Request logging ──────────────────────────────────────────────────────────
app.use(morgan(process.env.NODE_ENV === 'development' ? 'dev' : 'combined', {
  stream: { write: (msg) => logger.info(msg.trim()) },
}));

// ─── Static file serving (uploaded images) ───────────────────────────────────
// Flutter apps fetch images at: http://SERVER:5000/uploads/designs/filename.jpg
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// ─── API Routes ───────────────────────────────────────────────────────────────
app.use('/api/designs',       require('./routes/designs'));
app.use('/api/inquiries',     require('./routes/inquiries'));
app.use('/api/custom-orders', require('./routes/customOrders'));
app.use('/api/admin',         require('./routes/admin'));

// ─── Health check ─────────────────────────────────────────────────────────────
app.get('/health', (req, res) => res.json({
  status: 'ok',
  env: process.env.NODE_ENV,
  uptime: process.uptime(),
  timestamp: new Date().toISOString(),
}));

app.get('/', (req, res) => res.json({ message: 'FashionHub API 🚀', version: '2.0.0' }));

// ─── Error handling ───────────────────────────────────────────────────────────
app.use(notFound);
app.use(errorHandler);

// ─── Start server ─────────────────────────────────────────────────────────────
const PORT = process.env.PORT || 5000;

const start = async () => {
  await connectDB();
  const server = app.listen(PORT, () => {
    logger.info(`🚀 FashionHub API running on port ${PORT} [${process.env.NODE_ENV || 'development'}]`);
    logger.info(`📁 Images served from: http://localhost:${PORT}/uploads/`);
  });

  const shutdown = (signal) => {
    logger.info(`${signal} – shutting down…`);
    server.close(async () => {
      await require('mongoose').connection.close();
      logger.info('MongoDB closed. Bye!');
      process.exit(0);
    });
    setTimeout(() => process.exit(1), 10000);
  };
  process.on('SIGTERM', () => shutdown('SIGTERM'));
  process.on('SIGINT',  () => shutdown('SIGINT'));
};

start();
