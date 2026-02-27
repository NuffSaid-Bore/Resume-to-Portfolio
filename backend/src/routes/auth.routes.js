import express from 'express';
import auth from '.././middleware/auth.middleware.js';
import { register, login, logout, refresh, requestPasswordReset, confirmPasswordReset, validateResetPasswordToken } from '../controllers/auth.controller.js';


const router = express.Router();

// router.post('/register', register);
// router.post('/login', login);
// router.get('/validate-session', auth, (req, res) => res.json({ valid: true, user: req.user }));
// router.post('/logout', logout);
// router.post('/refresh', refresh);
// router.post('/password-reset', requestPasswordReset);
// router.post('/password-reset/confirm', confirmPasswordReset);
// router.get('/password-reset/confirm', getPasswordConfirm);
// router.get('/password-reset/validate', validateResetPasswordToken);

// Remove 'auth' from reset-related routes. 
// A user resetting a password is usually NOT logged in.

router.post('/register', register);
router.post('/login', login);

// This is for checking if a LOGIN session is still valid
router.get('/validate-session', auth, (req, res) => res.json({ valid: true, user: req.user }));

router.post('/logout', logout);
router.post('/refresh', refresh);

// Password Reset Flow
router.post('/password-reset', requestPasswordReset);
router.get('/password-reset/validate', validateResetPasswordToken); // One route to rule them all
router.post('/password-reset/confirm', confirmPasswordReset);



export default router;
