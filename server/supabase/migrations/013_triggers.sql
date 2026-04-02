-- =====================================================
-- 013_triggers.sql - Триггеры
-- =====================================================

-- Триггер для удаления старых сообщений сигналинга (каждый час)
-- Примечание: требует pg_cron extension
-- CREATE EXTENSION IF NOT EXISTS pg_cron;

-- SELECT cron.schedule(
--     'cleanup-call-signaling',
--     '0 * * * *', -- Каждый час
--     $$DELETE FROM call_signaling WHERE created_at < NOW() - INTERVAL '1 hour'$$
-- );

-- Триггер для автоматического обновления online_at при disconnect
CREATE OR REPLACE FUNCTION set_user_offline()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE users SET online_at = NULL WHERE id = OLD.user_id;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

-- Триггер для подсчёта просмотров в канале
CREATE OR REPLACE FUNCTION increment_post_views()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE channel_posts 
    SET views_count = views_count + 1 
    WHERE id = NEW.post_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Триггер для создания настроек чата по умолчанию
CREATE OR REPLACE FUNCTION create_default_chat_settings()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO chat_settings (chat_id, user_id)
    SELECT NEW.chat_id, cp.user_id
    FROM chat_participants cp
    WHERE cp.chat_id = NEW.chat_id
    ON CONFLICT (chat_id, user_id) DO NOTHING;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS on_chat_created ON chats;
CREATE TRIGGER on_chat_created
    AFTER INSERT ON chats
    FOR EACH ROW
    EXECUTE FUNCTION create_default_chat_settings();

-- Триггер для уведомления об новом сообщении (Realtime)
-- Supabase Realtime автоматически отслеживает изменения в таблицах
-- где включён Realtime

-- Функция для очистки кэша typing indicators (старше 5 минут)
CREATE OR REPLACE FUNCTION cleanup_typing_indicators()
RETURNS TRIGGER AS $$
BEGIN
    DELETE FROM typing_indicators 
    WHERE updated_at < NOW() - INTERVAL '5 minutes';
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Создаём событие для периодической очистки
-- (требует pg_cron или внешнего job scheduler)
