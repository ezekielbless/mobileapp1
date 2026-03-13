const logger = require('../config/logger');

const notFound = (req, res, next) => {
  const err = new Error(`Not found: ${req.method} ${req.originalUrl}`);
  err.statusCode = 404;
  next(err);
};

const errorHandler = (err, req, res, next) => {
  let statusCode = err.statusCode || 500;
  let message    = err.message || 'Internal Server Error';

  if (err.name === 'CastError')        { statusCode = 400; message = `Invalid ID: ${err.value}`; }
  if (err.code === 11000)              { statusCode = 409; message = `${Object.keys(err.keyValue)[0]} already exists`; }
  if (err.name === 'ValidationError')  { statusCode = 422; message = Object.values(err.errors).map((e) => e.message).join(', '); }
  if (err.name === 'JsonWebTokenError'){ statusCode = 401; message = 'Invalid token'; }
  if (err.name === 'TokenExpiredError'){ statusCode = 401; message = 'Token expired'; }
  if (err.code === 'LIMIT_FILE_SIZE')  { statusCode = 400; message = 'File too large. Max 5MB.'; }

  if (statusCode >= 500) {
    logger.error(`${req.method} ${req.path} ${statusCode}: ${err.stack || err.message}`);
  }

  res.status(statusCode).json({
    success: false,
    message,
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack }),
  });
};

module.exports = { notFound, errorHandler };
