const mongoose = require('mongoose');

const designSchema = new mongoose.Schema({
  title:          { type: String, required: true, trim: true },
  description:    { type: String, trim: true },
  category:       { type: String, enum: ['collection', 'new_arrival', 'gallery'], required: true },
  imageURL:       { type: String, required: true },  // stored as /uploads/designs/filename.jpg
  isCustomizable: { type: Boolean, default: true },
  tags:           [String],
  price:          { type: Number },
}, { timestamps: true });

module.exports = mongoose.model('Design', designSchema);
