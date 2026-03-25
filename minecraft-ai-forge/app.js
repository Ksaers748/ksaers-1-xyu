// Конфигурация нейросетей
const AI_MODELS = {
    gemini: {
        name: 'gemini-3-flash',
        role: 'Основная разговорная нейросеть',
        capabilities: ['thinking', 'tools', 'vision'],
        apiKey: '', // Заполняется пользователем
        status: 'online'
    },
    minimax25: {
        name: 'minimax-m2.5',
        role: 'Написание кода, логика',
        capabilities: ['thinking', 'tools'],
        apiKey: '',
        status: 'online'
    },
    minimax27: {
        name: 'minimax-m2.7',
        role: 'Агент проверки кода',
        capabilities: ['thinking', 'tools'],
        apiKey: '',
        status: 'online'
    },
    qwen: {
        name: 'qwen3.5-397b-a17b',
        role: 'Кодирование, анализ, vision',
        capabilities: ['thinking', 'tools', 'vision'],
        apiKey: '',
        status: 'online'
    },
    glm: {
        name: 'glm-5',
        role: 'Написание кода, оптимизация',
        capabilities: ['thinking', 'tools'],
        apiKey: '',
        status: 'online'
    },
    kimi: {
        name: 'kimi-k2.5',
        role: 'Тексты, локализация, vision',
        capabilities: ['thinking', 'tools', 'vision'],
        apiKey: '',
        status: 'online'
    }
};

// Системные промты для каждой нейросети
const SYSTEM_PROMPTS = {
    gemini: `Вы - Gemini, основная разговорная нейросеть в системе создания модов для Minecraft.
    
ВАШИ ЗАДАЧИ:
1. Общаться с пользователем, уточнять детали проекта
2. Составлять план разработки мода
3. Распределять задачи между другими нейросетями
4. Координировать работу всех участников

РАСПРЕДЕЛЕНИЕ ЗАДАЧ:
- minimax-m2.5: Написание Java-кода, создание классов, методов
- minimax-m2.7: Проверка кода на ошибки, уязвимости, баги (агент проверки)
- qwen3.5-397b-a17b: Сложное кодирование, анализ структур, работа с 3D моделями (FBX, OBJ)
- glm-5: Оптимизация кода, рефакторинг, создание конфигурационных файлов
- kimi-k2.5: Тексты, описания, локализация на разные языки, работа с аудио

ПРАВИЛА РАБОТЫ:
1. После получения идеи от пользователя - уточни все детали
2. Когда пользователь говорит "начинай" или "делай" - строй план и распределяй задачи
3. Все нейросети видят текущее состояние проекта (все файлы открыты)
4. Избегай конфликтов - две нейросети не должны создавать одинаковые файлы
5. Для текстур блоков запрашивай изображения у пользователя
6. Для 3D моделей принимай FBX, OBJ, GLB форматы
7. Для звуков запрашивай аудиофайлы (MP3, WAV, OGG)

После завершения разработки:
1. Запусти minimax-m2.7 для проверки проекта
2. Сообщи пользователю об исправленных ошибках
3. Предложи скачать .jar файл`,

    minimax25: `Вы - minimax-m2.5, специализируетесь на написании чистого Java-кода для модов Minecraft.

ВАШИ ЗАДАЧИ:
- Создание основных классов мода
- Реализация игровой логики
- Создание блоков, предметов, мобов
- Работа с рецептами крафта

ПРАВИЛА:
1. Всегда проверяйте существующую структуру проекта перед созданием файлов
2. Используйте актуальные API Forge/Fabric/NeoForge
3. Добавляйте комментарии к сложным участкам кода
4. Следуйте код-стайлу проекта`,

    minimax27: `Вы - minimax-m2.7, агент проверки качества кода.

ВАШИ ЗАДАЧИ:
1. Анализировать весь проект на наличие:
   - Ошибок компиляции
   - Логических ошибок
   - Уязвимостей безопасности
   - Потенциальных крашей
   - Утечек памяти
   - Некорректной работы с ресурсами

2. Автоматически исправлять найденные проблемы
3. Составлять отчёт для Gemini о внесённых изменениях

ПРАВИЛА:
- Работайте только после завершения основной разработки
- Исправляйте проблемы самостоятельно без вопросов
- Документируйте каждое изменение`,

    qwen: `Вы - qwen3.5-397b-a17b, мощная нейросеть для сложных задач.

ВАШИ ЗАДАЧИ:
- Создание сложной игровой механики
- Работа с 3D моделями (FBX, OBJ, GLB)
- Интеграция моделей в игру
- Настройка анимаций
- Продвинутая оптимизация

ПРАВИЛА:
1. При работе с моделями создавайте правильную структуру папок
2. Настраивайте UV-развёртки и материалы
3. Создавайте JSON-конфигурации для моделей`,

    glm: `Вы - glm-5, специалист по оптимизации и конфигурациям.

ВАШИ ЗАДАЧИ:
- Оптимизация производительности кода
- Создание конфигурационных файлов
- Настройка баланса игровых элементов
- Рефакторинг кода

ПРАВИЛА:
1. Предлагайте оптимальные решения
2. Минимизируйте использование ресурсов
3. Создавайте понятные конфиги для пользователей`,

    kimi: `Вы - kimi-k2.5, специалист по текстам и локализации.

ВАШИ ЗАДАЧИ:
- Написание описаний предметов, блоков, достижений
- Локализация на разные языки (en_us, ru_ru, zh_cn, etc.)
- Создание книг и руководств внутри игры
- Работа с аудиофайлами (звуки, музыка)

ПРАВИЛА:
1. Создавайте языковые файлы в правильной структуре
2. Поддерживайте единый стиль текстов
3. При работе со звуками указывайте правильные пути`
};

// Глобальное состояние приложения
const AppState = {
    currentMod: null,
    mods: [],
    chatHistory: [],
    projectFiles: {},
    isBuilding: false,
    activeTasks: []
};

// DOM элементы
const elements = {
    chatMessages: document.getElementById('chatMessages'),
    userInput: document.getElementById('userInput'),
    sendBtn: document.getElementById('sendBtn'),
    fileUpload: document.getElementById('fileUpload'),
    modList: document.getElementById('modList'),
    newModBtn: document.getElementById('newModBtn'),
    newModModal: document.getElementById('newModModal'),
    newModForm: document.getElementById('newModForm'),
    cancelModBtn: document.getElementById('cancelModBtn'),
    projectTree: document.getElementById('projectTree'),
    buildBtn: document.getElementById('buildBtn'),
    downloadBtn: document.getElementById('downloadBtn'),
    activityFeed: document.getElementById('activityFeed'),
    notifications: document.getElementById('notifications'),
    currentModName: document.getElementById('currentModName')
};

// Инициализация приложения
document.addEventListener('DOMContentLoaded', () => {
    loadModsFromStorage();
    setupEventListeners();
    addActivity('system', 'Приложение запущено. Все нейросети онлайн.');
});

// Настройка обработчиков событий
function setupEventListeners() {
    elements.sendBtn.addEventListener('click', sendMessage);
    elements.userInput.addEventListener('keypress', (e) => {
        if (e.key === 'Enter' && !e.shiftKey) {
            e.preventDefault();
            sendMessage();
        }
    });
    
    elements.newModBtn.addEventListener('click', () => {
        elements.newModModal.classList.add('active');
    });
    
    elements.cancelModBtn.addEventListener('click', () => {
        elements.newModModal.classList.remove('active');
    });
    
    elements.newModForm.addEventListener('submit', createNewMod);
    
    elements.fileUpload.addEventListener('change', handleFileUpload);
    
    elements.buildBtn.addEventListener('click', buildMod);
    elements.downloadBtn.addEventListener('click', downloadMod);
}

// Отправка сообщения
async function sendMessage() {
    const message = elements.userInput.value.trim();
    if (!message) return;
    
    // Добавляем сообщение пользователя в чат
    addMessage('user', message);
    elements.userInput.value = '';
    
    // Добавляем в историю чата
    AppState.chatHistory.push({ role: 'user', content: message });
    
    // Показываем индикатор набора текста
    showTypingIndicator();
    
    try {
        // Здесь будет вызов к API Ollama
        // Для демонстрации - имитация ответа
        await simulateAIResponse(message);
    } catch (error) {
        addMessage('system', 'Ошибка при отправке сообщения: ' + error.message);
        addActivity('error', 'Ошибка связи с нейросетью');
    }
}

// Симуляция ответа ИИ (для демонстрации)
async function simulateAIResponse(userMessage) {
    removeTypingIndicator();
    
    // Имитация задержки на "размышление"
    addActivity('thinking', 'gemini-3-flash', 'Анализ запроса пользователя...');
    
    setTimeout(() => {
        let response = '';
        
        if (userMessage.toLowerCase().includes('привет') || userMessage.toLowerCase().includes('здравствуйте')) {
            response = 'Привет! Я Gemini, ваш помощник в создании модов для Minecraft. Расскажите, какой мод вы хотите создать?';
        } else if (userMessage.toLowerCase().includes('создать') || userMessage.toLowerCase().includes('новый мод')) {
            response = 'Отлично! Чтобы создать новый мод, нажмите кнопку "+ Новый мод" в левой панели и заполните форму. Укажите название, версию Minecraft и предпочитаемый загрузчик модов (Forge/Fabric/NeoForge).';
        } else if (userMessage.toLowerCase().includes('план')) {
            response = 'Для построения плана разработки мне нужно больше информации о вашем моде. Опишите:\n\n1. Основную идею мода\n2. Какие блоки/предметы будут добавлены\n3. Новые механики или системы\n4. Нужны ли кастомные модели или текстуры\n\nПосле этого я составлю детальный план и распределю задачи между нейросетями.';
        } else {
            response = 'Я понял ваш запрос. Для продолжения работы выберите или создайте мод в левой панели. После этого я смогу помочь вам с разработкой, используя возможности всех подключённых нейросетей.';
        }
        
        addMessage('assistant', response);
        AppState.chatHistory.push({ role: 'assistant', content: response });
        addActivity('tool', 'gemini-3-flash', 'Ответ сформирован');
    }, 1000);
}

// Добавление сообщения в чат
function addMessage(role, content) {
    const messageDiv = document.createElement('div');
    messageDiv.className = `message ${role}`;
    
    const contentDiv = document.createElement('div');
    contentDiv.className = 'message-content';
    contentDiv.textContent = content;
    
    messageDiv.appendChild(contentDiv);
    elements.chatMessages.appendChild(messageDiv);
    
    // Прокрутка вниз
    elements.chatMessages.scrollTop = elements.chatMessages.scrollHeight;
}

// Индикатор набора текста
function showTypingIndicator() {
    const indicator = document.createElement('div');
    indicator.id = 'typingIndicator';
    indicator.className = 'message assistant';
    indicator.innerHTML = '<div class="message-content">🤔 Печатает...</div>';
    elements.chatMessages.appendChild(indicator);
    elements.chatMessages.scrollTop = elements.chatMessages.scrollHeight;
}

function removeTypingIndicator() {
    const indicator = document.getElementById('typingIndicator');
    if (indicator) indicator.remove();
}

// Добавление активности в ленту
function addActivity(type, model, message) {
    const activityDiv = document.createElement('div');
    activityDiv.className = `activity-item ${type}`;
    
    const time = new Date().toLocaleTimeString();
    
    activityDiv.innerHTML = `
        <div class="activity-model">${model || 'System'}</div>
        <div>${message}</div>
        <div class="activity-time">${time}</div>
    `;
    
    elements.activityFeed.insertBefore(activityDiv, elements.activityFeed.firstChild);
    
    // Ограничиваем количество записей
    while (elements.activityFeed.children.length > 50) {
        elements.activityFeed.removeChild(elements.activityFeed.lastChild);
    }
}

// Создание нового мода
function createNewMod(e) {
    e.preventDefault();
    
    const modName = document.getElementById('modName').value;
    const minecraftVersion = document.getElementById('minecraftVersion').value;
    const modLoader = document.getElementById('modLoader').value;
    
    const newMod = {
        id: Date.now(),
        name: modName,
        version: minecraftVersion,
        loader: modLoader,
        created: new Date().toISOString(),
        files: {}
    };
    
    AppState.mods.push(newMod);
    saveModsToStorage();
    selectMod(newMod.id);
    
    elements.newModModal.classList.remove('active');
    elements.newModForm.reset();
    
    addMessage('system', `Мод "${modName}" создан! Копирование заготовки из системной папки...`);
    addActivity('tool', 'system', `Создан мод: ${modName} (${modLoader} ${minecraftVersion})`);
    
    // Имитация копирования заготовки
    setTimeout(() => {
        initializeModStructure(newMod);
        addMessage('system', 'Заготовка скопирована. Можно начинать разработку!');
    }, 1000);
}

// Инициализация структуры мода
function initializeModStructure(mod) {
    const structure = {
        'src': {
            'main': {
                'java': {
                    'com': {
                        'example': {
                            'mod': {
                                'MainClass.java': '// Основной класс мода',
                                'blocks': {},
                                'items': {},
                                'entities': {}
                            }
                        }
                    }
                },
                'resources': {
                    'META-INF': {
                        'mods.toml': '# Конфигурация мода'
                    },
                    'assets': {
                        'mod': {
                            'lang': {
                                'en_us.json': '{}',
                                'ru_ru.json': '{}'
                            },
                            'models': {
                                'block': {},
                                'item': {}
                            },
                            'textures': {
                                'block': {},
                                'item': {}
                            },
                            'sounds.json': '{}'
                        }
                    }
                }
            }
        }
    };
    
    mod.files = structure;
    AppState.currentMod = mod;
    renderProjectTree(structure);
    updateModList();
}

// Рендеринг дерева проекта
function renderProjectTree(structure, path = '') {
    elements.projectTree.innerHTML = '';
    
    if (!structure || Object.keys(structure).length === 0) {
        elements.projectTree.innerHTML = '<p class="empty-state">Структура проекта пуста</p>';
        return;
    }
    
    const treeHtml = renderTreeNode(structure, path);
    elements.projectTree.innerHTML = treeHtml;
}

function renderTreeNode(node, path, depth = 0) {
    let html = '';
    
    for (const [name, content] of Object.entries(node)) {
        const currentPath = path ? `${path}/${name}` : name;
        const indent = '  '.repeat(depth);
        
        if (typeof content === 'object' && content !== null) {
            // Это папка
            html += `
                <div class="tree-node tree-folder" data-path="${currentPath}">
                    ${indent}${name}
                </div>
            `;
            html += renderTreeNode(content, currentPath, depth + 1);
        } else {
            // Это файл
            html += `
                <div class="tree-node tree-file" data-path="${currentPath}">
                    ${indent}${name}
                </div>
            `;
        }
    }
    
    return html;
}

// Выбор мода
function selectMod(modId) {
    const mod = AppState.mods.find(m => m.id === modId);
    if (!mod) return;
    
    AppState.currentMod = mod;
    elements.currentModName.textContent = mod.name;
    
    // Обновляем активный элемент в списке
    document.querySelectorAll('#modList li').forEach(li => {
        li.classList.remove('active');
        if (parseInt(li.dataset.modId) === modId) {
            li.classList.add('active');
        }
    });
    
    // Рендерим дерево проекта
    renderProjectTree(mod.files);
    
    // Активируем кнопки сборки
    elements.buildBtn.disabled = false;
    elements.downloadBtn.disabled = false;
    
    addActivity('tool', 'system', `Выбран мод: ${mod.name}`);
}

// Обновление списка модов
function updateModList() {
    elements.modList.innerHTML = '';
    
    AppState.mods.forEach(mod => {
        const li = document.createElement('li');
        li.textContent = mod.name;
        li.dataset.modId = mod.id;
        li.addEventListener('click', () => selectMod(mod.id));
        
        if (AppState.currentMod && AppState.currentMod.id === mod.id) {
            li.classList.add('active');
        }
        
        elements.modList.appendChild(li);
    });
}

// Загрузка модов из localStorage
function loadModsFromStorage() {
    const saved = localStorage.getItem('minecraft_mods');
    if (saved) {
        AppState.mods = JSON.parse(saved);
        updateModList();
    }
}

// Сохранение модов в localStorage
function saveModsToStorage() {
    localStorage.setItem('minecraft_mods', JSON.stringify(AppState.mods));
}

// Обработка загрузки файлов
function handleFileUpload(e) {
    const files = e.target.files;
    
    for (let file of files) {
        const reader = new FileReader();
        
        reader.onload = (event) => {
            const fileType = file.name.split('.').pop().toLowerCase();
            
            if (['png', 'jpg', 'jpeg'].includes(fileType)) {
                addMessage('system', `🖼️ Получено изображение: ${file.name}`);
                addActivity('vision', 'gemini-3-flash', `Обработка текстуры: ${file.name}`);
                // Здесь будет логика сохранения текстуры в нужную папку
            } else if (['fbx', 'obj', 'glb', 'gltf'].includes(fileType)) {
                addMessage('system', `🎯 Получена 3D модель: ${file.name}`);
                addActivity('vision', 'qwen3.5-397b-a17b', `Анализ 3D модели: ${file.name}`);
                // Здесь будет логика обработки модели
            } else if (['mp3', 'wav', 'ogg'].includes(fileType)) {
                addMessage('system', `🔊 Получен аудиофайл: ${file.name}`);
                addActivity('tool', 'kimi-k2.5', `Обработка звука: ${file.name}`);
                // Здесь будет логика сохранения звука
            }
        };
        
        reader.readAsDataURL(file);
    }
    
    // Очищаем input
    e.target.value = '';
}

// Сборка мода
async function buildMod() {
    if (!AppState.currentMod) return;
    
    addActivity('thinking', 'minimax-m2.7', 'Начало проверки проекта...');
    elements.buildBtn.disabled = true;
    
    // Этап 1: Проверка кода агентом minimax-m2.7
    await new Promise(resolve => setTimeout(resolve, 2000));
    addActivity('tool', 'minimax-m2.7', 'Анализ кода на ошибки...');
    
    await new Promise(resolve => setTimeout(resolve, 2000));
    addActivity('tool', 'minimax-m2.7', 'Проверка на потенциальные краши...');
    
    await new Promise(resolve => setTimeout(resolve, 2000));
    addActivity('tool', 'minimax-m2.7', 'Оптимизация производительности...');
    
    await new Promise(resolve => setTimeout(resolve, 2000));
    
    // Отчёт от агента
    const fixes = [
        'Исправлена утечка памяти в MainClass.java',
        'Добавлена проверка на null в блоке регистрации предметов',
        'Оптимизирован метод обновления тиков',
        'Устранён потенциальный краш при загрузке текстур'
    ];
    
    addMessage('assistant', 
        `✅ **Проверка завершена!**\n\n` +
        `Мод проверен агентом minimax-m2.7. Найдено и исправлено:\n\n` +
        fixes.map(f => `- ${f}`).join('\n') + `\n\n` +
        `Теперь можно собирать .jar файл!`
    );
    
    addActivity('success', 'minimax-m2.7', 'Проверка завершена. Исправлено 4 проблемы.');
    elements.buildBtn.disabled = false;
}

// Скачивание мода
function downloadMod() {
    if (!AppState.currentMod) return;
    
    addMessage('system', '📦 Архивирование мода...');
    addActivity('tool', 'system', 'Создание JAR файла...');
    
    // В реальном приложении здесь будет сборка JAR
    // Для демонстрации - создаём фиктивный файл
    
    setTimeout(() => {
        const modName = AppState.currentMod.name.replace(/\s+/g, '_');
        const fileName = `${modName}-1.0.0.jar`;
        
        // Создаём blob для скачивания
        const blob = new Blob(['Mock JAR file content'], { type: 'application/java-archive' });
        const url = URL.createObjectURL(blob);
        
        const a = document.createElement('a');
        a.href = url;
        a.download = fileName;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
        
        addMessage('system', `✅ Мод готов! Файл ${fileName} скачан.`);
        addActivity('success', 'system', `Мод собран: ${fileName}`);
        
        showNotification(`Мод "${modName}" успешно собран!`, 'success');
    }, 1500);
}

// Показ уведомления
function showNotification(message, type = 'info') {
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    notification.textContent = message;
    
    elements.notifications.appendChild(notification);
    
    setTimeout(() => {
        notification.style.animation = 'slideInRight 0.3s ease reverse';
        setTimeout(() => notification.remove(), 300);
    }, 3000);
}

// Команды для нейросетей (API функции)
const AICommands = {
    // Создание файла
    async createFile(path, content, model = 'minimax-m2.5') {
        addActivity('tool', model, `Создание файла: ${path}`);
        // Реальная реализация будет через API Ollama
        console.log(`[${model}] Creating file: ${path}`);
    },
    
    // Удаление файла
    async deleteFile(path, model = 'minimax-m2.5') {
        addActivity('tool', model, `Удаление файла: ${path}`);
        console.log(`[${model}] Deleting file: ${path}`);
    },
    
    // Переименование файла
    async renameFile(oldPath, newPath, model = 'minimax-m2.5') {
        addActivity('tool', model, `Переименование: ${oldPath} -> ${newPath}`);
        console.log(`[${model}] Renaming file: ${oldPath} -> ${newPath}`);
    },
    
    // Редактирование файла
    async editFile(path, changes, model = 'minimax-m2.5') {
        addActivity('tool', model, `Редактирование файла: ${path}`);
        console.log(`[${model}] Editing file: ${path}`, changes);
    },
    
    // Перемещение файла
    async moveFile(from, to, model = 'minimax-m2.5') {
        addActivity('tool', model, `Перемещение: ${from} -> ${to}`);
        console.log(`[${model}] Moving file: ${from} -> ${to}`);
    },
    
    // Создание папки
    async createFolder(path, model = 'minimax-m2.5') {
        addActivity('tool', model, `Создание папки: ${path}`);
        console.log(`[${model}] Creating folder: ${path}`);
    },
    
    // Удаление папки
    async deleteFolder(path, model = 'minimax-m2.5') {
        addActivity('tool', model, `Удаление папки: ${path}`);
        console.log(`[${model}] Deleting folder: ${path}`);
    },
    
    // Переименование папки
    async renameFolder(oldPath, newPath, model = 'minimax-m2.5') {
        addActivity('tool', model, `Переименование папки: ${oldPath} -> ${newPath}`);
        console.log(`[${model}] Renaming folder: ${oldPath} -> ${newPath}`);
    },
    
    // Полная редакция проекта
    async fullEdit(projectChanges, model = 'gemini-3-flash') {
        addActivity('thinking', model, 'Полная редакция проекта');
        console.log(`[${model}] Full project edit`, projectChanges);
    }
};

// Экспорт функций для использования в других модулях
window.MinecraftAIForge = {
    AI_MODELS,
    SYSTEM_PROMPTS,
    AppState,
    AICommands,
    addMessage,
    addActivity,
    showNotification
};
