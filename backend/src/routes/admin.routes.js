import express from 'express';
import auth from '../middleware/auth.middleware.js';
import { authorizeRoles } from '../middleware/role.middleware.js';

const router = express.Router();

// Protect ALL admin routes
router.use(auth, authorizeRoles('ADMIN'));

// Example admin routes
router.get('/dashboard', (req, res) => {
  res.json({
    message: 'Welcome Admin',
    user: req.user
  });
});

router.get('/users', async (req, res) => {
  // Example: list users
  const users = await User.find().select('-password');
  res.json(users);
});

export default router;