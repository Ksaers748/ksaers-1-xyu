import { VercelRequest, VercelResponse } from '@vercel/node';
import { z } from 'zod';
import { getSupabaseClient } from '../../lib/supabase';

const registerSchema = z.object({
  nickname: z.string().min(3).max(50),
  email: z.string().email(),
  password: z.string().min(6),
});

export default async function handler(req: VercelRequest, res: VercelResponse) {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET,OPTIONS,PATCH,DELETE,POST,PUT');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    return res.status(200).end();
  }

  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    const body = registerSchema.parse(req.body);
    const supabase = getSupabaseClient(true);

    // Создаём пользователя через Supabase Auth
    const { data: authData, error: authError } = await supabase.auth.admin.createUser({
      email: body.email,
      password: body.password,
      email_confirm: true,
      user_metadata: {
        nickname: body.nickname,
      },
    });

    if (authError) {
      return res.status(400).json({ error: authError.message });
    }

    // Профиль создаётся автоматически триггером handle_new_user

    return res.status(201).json({
      user: {
        id: authData.user.id,
        email: authData.user.email,
        nickname: body.nickname,
      },
    });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return res.status(400).json({ error: 'Validation failed', details: error.errors });
    }
    
    console.error('Register error:', error);
    return res.status(500).json({ 
      error: 'Registration failed',
      details: error instanceof Error ? error.message : 'Unknown error'
    });
  }
}
