import mongoose from 'mongoose';

const passwordResetSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User', required: true
    },
    email: { type: String, required: true, match: [/^\S+@\S+\.\S+$/, 'Please use a valid email address'], lowercase: true, },
    token: { type: String, required: true, unique: true },
    expiresAt: { type: Date, required: true },

  },
  { timestamps: true }
);

// Create a model for password reset requests
const PasswordReset = mongoose.model('PasswordReset', passwordResetSchema);

export default PasswordReset;