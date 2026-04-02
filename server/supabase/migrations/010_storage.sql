-- =====================================================
-- 010_storage.sql - Storage Buckets
-- =====================================================

-- Создаём бакеты для хранения файлов
-- Примечание: бакеты создаются через Supabase Dashboard или API
-- Этот файл содержит SQL для настройки политик доступа

-- Бакеты которые нужно создать в Supabase Dashboard:
-- 1. avatars - Аватары пользователей
-- 2. attachments - Вложения (файлы, документы)
-- 3. voice_messages - Голосовые сообщения
-- 4. video_notes - Видеосообщения (кружочки)
-- 5. chat_backgrounds - Фоны чатов
-- 6. group_avatars - Аватары групп
-- 7. channel_avatars - Аватары каналов

-- Пример создания бакета через SQL (требует service role):
-- INSERT INTO storage.buckets (id, name, public, file_size_limit)
-- VALUES ('avatars', 'avatars', true, 5242880); -- 5MB

-- RLS Policies для storage будут созданы отдельно
--或通过 Supabase Dashboard UI
