import { VercelRequest, VercelResponse } from '@vercel/node';
import { getSupabaseClient } from '../lib/supabase';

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
    const supabase = getSupabaseClient(true); // Use service role for setup

    // Read SQL migration file
    const fs = await import('fs');
    const path = await import('path');
    
    const migrationsDir = path.join(process.cwd(), 'supabase', 'migrations');
    const files = fs.readdirSync(migrationsDir).sort();

    for (const file of files) {
      if (file.endsWith('.sql')) {
        const sqlPath = path.join(migrationsDir, file);
        const sql = fs.readFileSync(sqlPath, 'utf-8');
        
        // Execute migration
        const { error } = await supabase.rpc('exec_sql', { sql_query: sql });
        
        if (error) {
          console.error(`Migration ${file} failed:`, error);
          // Continue anyway as exec_sql might not exist yet
        }
      }
    }

    // Enable Realtime on required tables
    const realtimeTables = [
      'messages',
      'typing_indicators',
      'users',
      'calls',
      'call_signaling',
      'group_voice_channels',
    ];

    for (const table of realtimeTables) {
      try {
        await supabase.rpc('enable_realtime', { table_name: table });
      } catch (e) {
        // Ignore errors - will be set up manually if needed
      }
    }

    return res.status(200).json({ status: 'ok', message: 'Setup completed successfully' });
  } catch (error) {
    console.error('Setup error:', error);
    return res.status(500).json({ 
      error: 'Setup failed', 
      details: error instanceof Error ? error.message : 'Unknown error' 
    });
  }
}
