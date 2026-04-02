-- =====================================================
-- 014_realtime.sql - Настройка Supabase Realtime
-- =====================================================

-- Включаем Realtime для основных таблиц
-- Примечание: Realtime настраивается через Supabase Dashboard
-- или через API. Этот файл содержит справочную информацию.

-- Таблицы для которых нужно включить Realtime в Supabase Dashboard:
-- 1. messages - новые сообщения, редактирование, удаление
-- 2. typing_indicators - индикаторы набора текста
-- 3. users (online_at) - статус онлайн
-- 4. calls - входящие звонки, статус звонка
-- 5. call_signaling - WebRTC сигналинг (offer/answer/ICE)
-- 6. call_participants - участники звонка
-- 7. group_voice_channels - голосовые каналы
-- 8. voice_channel_participants - участники голосовых каналов

-- Как включить Realtime через Dashboard:
-- 1. Перейти в Database → Replication
-- 2. Включить toggle для каждой таблицы
-- 3. Выбрать события: INSERT, UPDATE, DELETE

-- Альтернативно через SQL (требует service role):
-- SELECT supabase_realtime.enable_replication('messages');
-- SELECT supabase_realtime.enable_replication('typing_indicators');
-- SELECT supabase_realtime.enable_replication('users');
-- SELECT supabase_realtime.enable_replication('calls');
-- SELECT supabase_realtime.enable_replication('call_signaling');
-- SELECT supabase_realtime.enable_replication('call_participants');
-- SELECT supabase_realtime.enable_replication('group_voice_channels');
-- SELECT supabase_realtime.enable_replication('voice_channel_participants');

-- Каналы Realtime которые будет использовать мобильное приложение:
-- 
-- messages:chat_id={uuid} - подписка на сообщения конкретного чата
-- typing_indicators:chat_id={uuid} - индикаторы набора
-- users:id={uuid} - статус онлайн конкретного пользователя
-- calls:chat_id={uuid} - звонки в чате
-- call_signaling:call_id={uuid} - WebRTC сигналинг
-- group_voice_channels:group_id={uuid} - голосовые каналы группы
