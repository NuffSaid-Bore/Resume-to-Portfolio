import express from 'express';
import cors from 'cors';
import morgan from 'morgan';
import errorMiddleware from './middleware/error.middleware.js';
import authRoutes from './routes/auth.routes.js';
import adminRoutes from './routes/admin.routes.js';
import { env } from './config/env.js';

const app = express();

app.use(cors({ origin: env.front_endUrl, credentials: true }));
app.use(express.json());
app.use(morgan('dev'));

app.use(errorMiddleware);
app.use('/auth', authRoutes);
app.use('/api/auth/admin', adminRoutes);

export default app;
