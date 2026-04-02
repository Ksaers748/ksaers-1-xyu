-- =====================================================
-- 008_settings.sql - Настройки пользователей
-- =====================================================

-- Настройки пользователя
CREATE TABLE IF NOT EXISTS user_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE UNIQUE,
    privacy_settings JSONB DEFAULT '{
        "username": "all",
        "bio": "all",
        "phone": "contacts",
        "online_status": "all",
        "avatar": "all"
    }',
    theme_settings JSONB DEFAULT '{
        "mode": "dark",
        "accent_color": "#FFFFFF",
        "background_type": "solid",
        "background_color": "#0A0A0A"
    }',
    notification_settings JSONB DEFAULT '{
        "enabled": true,
        "sound": true,
        "vibration": true,
        "show_preview": true
    }',
    cache_settings JSONB DEFAULT '{
        "max_cache_size_mb": 1024,
        "auto_download_wifi": true,
        "auto_download_cellular": false
    }',
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_user_settings_user_id ON user_settings(user_id);

-- RLS Policies
ALTER TABLE user_settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Пользователь видит свои настройки"
    ON user_settings FOR SELECT
    USING (user_id = auth.uid());

CREATE POLICY "Пользователь может создавать свои настройки"
    ON user_settings FOR INSERT
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Пользователь может обновлять свои настройки"
    ON user_settings FOR UPDATE
    USING (user_id = auth.uid());

CREATE POLICY "Пользователь может удалять свои настройки"
    ON user_settings FOR DELETE
    USING (user_id = auth.uid());

-- Триггер для updated_at
CREATE TRIGGER update_user_settings_updated_at
    BEFORE UPDATE ON user_settings
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
