-- =====================================================
-- 012_functions.sql - Database Functions
-- =====================================================

-- Функция для получения списка чатов пользователя
CREATE OR REPLACE FUNCTION get_user_chats()
RETURNS TABLE (
    chat_id UUID,
    type TEXT,
    name TEXT,
    avatar_url TEXT,
    last_message TEXT,
    last_message_at TIMESTAMPTZ,
    unread_count BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        c.id AS chat_id,
        c.type,
        COALESCE(c.name, u.nickname) AS name,
        COALESCE(c.avatar_url, u.avatar_url) AS avatar_url,
        m.content AS last_message,
        m.created_at AS last_message_at,
        COUNT(*) FILTER (WHERE m.sender_id != auth.uid()) AS unread_count
    FROM chats c
    JOIN chat_participants cp ON c.id = cp.chat_id
    LEFT JOIN users u ON c.type = 'personal' AND u.id = (
        SELECT user_id FROM chat_participants 
        WHERE chat_id = c.id AND user_id != auth.uid()
        LIMIT 1
    )
    LEFT JOIN messages m ON c.id = m.chat_id
    WHERE cp.user_id = auth.uid()
    GROUP BY c.id, c.type, c.name, c.avatar_url, u.nickname, u.avatar_url, m.content, m.created_at
    ORDER BY m.created_at DESC NULLS LAST;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Функция для отправки сообщения
CREATE OR REPLACE FUNCTION send_message(
    p_chat_id UUID,
    p_content TEXT,
    p_type TEXT DEFAULT 'text',
    p_reply_to UUID DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    v_message_id UUID;
BEGIN
    INSERT INTO messages (chat_id, sender_id, content, type, reply_to)
    VALUES (p_chat_id, auth.uid(), p_content, p_type, p_reply_to)
    RETURNING id INTO v_message_id;
    
    -- Обновляем updated_at чата
    UPDATE chats SET updated_at = NOW() WHERE id = p_chat_id;
    
    RETURN v_message_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Функция для обновления статуса онлайн
CREATE OR REPLACE FUNCTION update_online_status()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE users SET online_at = NOW() WHERE id = auth.uid();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Триггер для обновления онлайн при активности
DROP TRIGGER IF EXISTS on_user_activity ON messages;
CREATE TRIGGER on_user_activity
    AFTER INSERT ON messages
    FOR EACH ROW
    EXECUTE FUNCTION update_online_status();

-- Функция для создания личного чата
CREATE OR REPLACE FUNCTION create_personal_chat(p_contact_user_id UUID)
RETURNS UUID AS $$
DECLARE
    v_chat_id UUID;
BEGIN
    -- Проверяем существует ли уже чат
    SELECT c.id INTO v_chat_id
    FROM chats c
    JOIN chat_participants cp1 ON c.id = cp1.chat_id
    JOIN chat_participants cp2 ON c.id = cp2.chat_id
    WHERE c.type = 'personal'
      AND cp1.user_id = auth.uid()
      AND cp2.user_id = p_contact_user_id;
    
    IF v_chat_id IS NULL THEN
        -- Создаём новый чат
        INSERT INTO chats (type, created_by)
        VALUES ('personal', auth.uid())
        RETURNING id INTO v_chat_id;
        
        -- Добавляем участников
        INSERT INTO chat_participants (chat_id, user_id)
        VALUES (v_chat_id, auth.uid()), (v_chat_id, p_contact_user_id);
    END IF;
    
    RETURN v_chat_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
