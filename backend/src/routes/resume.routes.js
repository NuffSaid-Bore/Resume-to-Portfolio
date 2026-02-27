import express from 'express';
import auth from '../middleware/auth.middleware.js';
import { upload } from '../config/upload.js';
import { uploadResume } from '../controllers/resume.controller.js';

const router = express.Router();

router.post('/upload', auth, upload.single('resume'), uploadResume);

export default router;
