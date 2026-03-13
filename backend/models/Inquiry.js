const mongoose = require('mongoose');

const inquirySchema = new mongoose.Schema({
  fullName:         { type: String, required: true, trim: true },
  email:            { type: String, required: true, lowercase: true, trim: true },
  phone:            { type: String, trim: true },
  message:          { type: String, required: true },
  selectedDesignId: { type: mongoose.Schema.Types.ObjectId, ref: 'Design', default: null },
  isRead:           { type: Boolean, default: false },
}, { timestamps: true });

module.exports = mongoose.model('Inquiry', inquirySchema);
