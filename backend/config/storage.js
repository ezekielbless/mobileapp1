const multer = require('multer');
const path   = require('path');
const fs     = require('fs');
const logger = require('./logger');

// ─── Upload directories ───────────────────────────────────────────────────────
const UPLOADS_ROOT = path.join(__dirname, '../uploads');
const DIRS = {
  designs:    path.join(UPLOADS_ROOT, 'designs'),
  references: path.join(UPLOADS_ROOT, 'references'),
};

Object.values(DIRS).forEach((d) => {
  if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
});

// ─── Unique filename generator ────────────────────────────────────────────────
const uniqueFilename = (prefix, originalName) => {
  const ext = path.extname(originalName).toLowerCase() || '.jpg';
  return `${prefix}-${Date.now()}-${Math.round(Math.random() * 1e9)}${ext}`;
};

// ─── Image file filter ────────────────────────────────────────────────────────
const imageFilter = (req, file, cb) => {
  if (/jpeg|jpg|png|webp/i.test(file.mimetype) || file.mimetype === 'application/octet-stream') {
    cb(null, true);
  } else {
    cb(new Error('Only image files are allowed: jpeg, jpg, png, webp. Received: ' + file.mimetype));
  }
};

// ─── Design images storage ────────────────────────────────────────────────────
const designStorage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, DIRS.designs),
  filename:    (req, file, cb) => cb(null, uniqueFilename('design', file.originalname)),
});

// ─── Reference images storage ─────────────────────────────────────────────────
const referenceStorage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, DIRS.references),
  filename:    (req, file, cb) => cb(null, uniqueFilename('ref', file.originalname)),
});

// ─── Multer middleware ────────────────────────────────────────────────────────
const uploadDesign = multer({
  storage:    designStorage,
  limits:     { fileSize: 5 * 1024 * 1024 }, // 5 MB
  fileFilter: imageFilter,
});

const uploadReference = multer({
  storage:    referenceStorage,
  limits:     { fileSize: 5 * 1024 * 1024 },
  fileFilter: imageFilter,
});

// ─── Delete a file from disk ──────────────────────────────────────────────────
// Accepts the URL path stored in DB, e.g. /uploads/designs/design-xxx.jpg
const deleteFile = (storedPath) => {
  if (!storedPath || typeof storedPath !== 'string') return;

  // Build absolute path
  const relative = storedPath.startsWith('/')
    ? storedPath.slice(1)           // remove leading slash
    : storedPath;
  const abs = path.join(__dirname, '..', relative);

  fs.unlink(abs, (err) => {
    if (err && err.code !== 'ENOENT') {
      logger.error(`Failed to delete file ${abs}: ${err.message}`);
    } else if (!err) {
      logger.info(`File deleted: ${abs}`);
    }
  });
};

module.exports = { uploadDesign, uploadReference, deleteFile, UPLOADS_ROOT };
