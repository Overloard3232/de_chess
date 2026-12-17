<a id="top"></a>

<div align="center">

# ♟ de_chess

**Counter-Strike 1.6 · AMX Mod X · Open source**

</div>

> **Русский · English · Українська**
>
> **RU:** Этот README сделан на трёх языках. Это open source проект — он открыт для доработок.
>
> **EN:** This README is available in three languages. This is an open source project — it is open for contributions.
>
> **UA:** Цей README зроблено трьома мовами. Це open source проєкт — він відкритий для доопрацювань.

> 📄 **Две версии README · Two README versions · Дві версії README**
>
> **RU:** `README.txt` — **краткая** версия (быстро и просто). `README.md` — **длинная**, подробная версия (вы читаете её сейчас).
>
> **EN:** `README.txt` — the **short** version (quick and simple). `README.md` — the **long**, detailed version (the one you are reading now).
>
> **UA:** `README.txt` — **коротка** версія (швидко й просто). `README.md` — **довга**, докладна версія (ви читаєте її зараз).

<div align="center">

**[Русский](#ru)** · **[English](#en)** · **[Українська](#uk)**

</div>

---

<a id="ru"></a>

## Русский

[⬆ К выбору языка](#top)

> **`de_chess`** — карта для Counter-Strike 1.6 и плагин AMX Mod X к ней. Карта сделана как огромная шахматная доска: пока игроки воюют, гигантские фигуры сами разыгрывают шахматную партию.

### ⚡ Быстрая установка

**Что нужно:** сервер Counter-Strike 1.6 (HLDS / ReHLDS) с Metamod и AMX Mod X 1.8.2 или новее. В `addons/amxmodx/configs/modules.ini` должны быть включены модули `fakemeta` и `hamsandwich`.

1. **Карта.** Закиньте `de_chess.bsp` в папку карт:
   `cstrike/maps/`
2. **Плагин.** Закиньте `de_chess.amxx` в папку плагинов:
   `cstrike/addons/amxmodx/plugins/`
3. **Имя плагина в `plugins.ini`.** Откройте файл `cstrike/addons/amxmodx/configs/plugins.ini` и допишите в конец отдельной строкой:
   ```
   de_chess.amxx
   ```
   Без `;` в начале — строка со `;` считается закомментированной.
4. **Запускайте.** Перезапустите сервер или введите в консоли `changelevel de_chess` — и можно играть!

> ⚠️ **Самая частая ошибка — забыть шаг 3.** Без записи в `plugins.ini` плагин не загрузится, и фигуры будут стоять неподвижно.

> 💡 **Быстрый способ:** скопируйте **содержимое** папки `cstrike` из архива в папку `cstrike` вашего сервера — карта и плагин лягут куда нужно. Шаг 3 всё равно сделать обязательно.

**Проверка.** В консоли сервера введите `amx_plugins` — в списке должен быть `de_chess` версии 1.6 со статусом `running`. Через 10 секунд после старта раунда в чате появится сообщение «Началась партия №…».

**Не работает?**

- **Плагина нет в списке `amx_plugins`** — вы не добавили `de_chess.amxx` в `plugins.ini` (или поставили перед ним `;`, или ошиблись в названии).
- **Статус `bad load`** — включите `fakemeta` и `hamsandwich` в `modules.ini`.
- **Статус `running`, но фигуры стоят** — карта должна называться ровно `de_chess`. Посмотрите строки `[Chess]` в логах `addons/amxmodx/logs/`.

**По желанию:** добавьте `de_chess` в `cstrike/mapcycle.txt`; если на сервере включён FastDL (`sv_downloadurl`), загрузите `maps/de_chess.bsp` на FastDL-сервер, иначе игроки будут скачивать карту медленно. Плагин можно не отключать на других картах — он сам работает только на `de_chess`.

### 🎮 Что нужно знать игроку

- Это абсолютно классическая карта (режим закладки бомбы). На ней есть зоны закупки — можно покупать оружие, как на любой другой карте.
- Бомбу нужно закладывать в центре карты.
- У каждой команды есть своё здание, на крыше каждого лежит AWP.
- Едущие фигуры толкают игроков. **Осторожнее с конями:** если конь приземлится на игрока или зажмёт его, игрок погибнет. Остальные фигуры не убивают.

### 🔗 Ссылки и мой сервер

**Более подробно с моими работами вы можете ознакомиться здесь:**

| | |
|---|---|
| ✈️ **Telegram** | [t.me/VIM_UA](https://t.me/VIM_UA) |
| ▶ **YouTube** | [youtube.com/@overlord3232](https://www.youtube.com/@overlord3232) — мой канал |
| 💻 **GitHub** | [github.com/Overloard3232](https://github.com/Overloard3232) — другие проекты для CS 1.6 |

🎮 **Мой сервер.** У меня есть свой сервер — заходите посмотреть карту в действии:

| | |
|---|---|
| **IP сервера** | `57.128.210.53:27025` |
| **Подключиться** | в консоли игры: `connect 57.128.210.53:27025` |

---

### 🛠 Для разработчиков

Проект open source (GNU GPL v3.0). Хотите доработать карту или плагин — берите папку `Project`, правьте и присылайте изменения через GitHub.

#### Состав архива

```
de_chess/
├── cstrike/                          ← для установки на сервер
│   ├── addons/amxmodx/
│   │   ├── plugins/                  ← de_chess.amxx (скомпилированный плагин)
│   │   └── scripting/                ← de_chess.sma  (исходник плагина)
│   └── maps/                         ← de_chess.bsp  (карта)
└── Project/                          ← для разработчиков
    ├── Map/de_chess/                 ← проект карты
    └── Plugin/                       ← исходный код плагина
```

#### Что умеет плагин

- **Автоматическая партия.** Через 10 секунд после старта карты и после начала каждого раунда фигуры сами играют одну из **6 заготовленных партий** (случайную или заданную настройкой).
- **Шахматные правила.** Каждый ход проверяется на легальность (с учётом шаха); есть ход пешки на две клетки и взятие на проходе. Рокировок и превращения пешки нет.
- **Режим случайной партии.** Если выключить заготовленные партии, плагин играет случайно (с предпочтением взятий) и сам определяет мат, пат и ничью.
- **Анимация.** Фигуры едут со скоростью 2400 юнитов/с. Конь прыгает через другие фигуры; съеденная фигура плавно растворяется и становится невидимой и нетвёрдой.
- **Фигуры толкают игроков.** Если игроку некуда отодвинуться, обычная фигура останавливается и через 0,5 с пробует снова. Конь же убивает игрока, на которого приземлился или которого зажал.
- **Сброс в начале раунда.** Все фигуры возвращаются на стартовые клетки, и через 10 секунд стартует новая партия.
- **Лог.** Начало и конец партий и ошибки пишутся в лог AMX Mod X (строки `[Chess] ...`); начало и конец партии объявляются и в чате.

#### Как плагин находит фигуры на карте

- Доска — 8×8 клеток по 384×384 юнита (вся доска 3072×3072, карта 4096).
- Каждая фигура — брашевая сущность **`func_wall`**, у которой **`targetname`** = `<цвет>_<тип>_<клетка>`: `w` — белые, `b` — чёрные; тип — `pawn`, `knight`, `bishop`, `rook`, `queen`, `king`; клетка — стартовая (`a1`…`h8`). Например: `w_pawn_e2`, `b_knight_g8`. Всего 32 фигуры.
- Список фигур — массив `g_szCubes` в `.sma`. Оба короля обязательны, две фигуры на одной клетке не допускаются.
- Направление букв (a–h) и цифр (1–8) определяется автоматически по линиям a1–h1 (или a2–h2) и a1–a8 (или a2–a7), поэтому доску можно поворачивать и отражать в редакторе — но эти фигуры должны быть на карте.
- Плагин работает только на карте `de_chess` (проверка в начале `plugin_init`). Если переименуете карту — измените название и в коде.
- Размер клетки на карте должен совпадать с `CHESS_CELL` (384); при расхождении больше 8 юнитов в лог попадает предупреждение.

<details>
<summary><b>Заготовленные партии</b></summary>

Ходы записаны в плагине, поэтому каждая партия всегда разыгрывается одинаково. «Полуход» — ход одной стороны.

| № | Партия | Итог | Полуходов | Взятий |
|---|---|---|---|---|
| 1 | Активный дебют, массовые размены | Ничья: съедены все фигуры, остаются два короля | 49 | 30 |
| 2 | Французская защита | Мат белыми на 67-м ходу | 133 | 20 |
| 3 | Сицилианская защита, вариант дракона | Мат чёрными на 70-м ходу | 140 | 27 |
| 4 | Славянская защита | Ничья: пат на 68-м ходу | 135 | 25 |
| 5 | Защита Каро-Канн | Ничья: вечный шах, троекратное повторение на 66-м ходу | 132 | 25 |
| 6 | Староиндийская защита | Мат чёрными двумя ладьями на 67-м ходу | 134 | 18 |

</details>

<details>
<summary><b>Настройки (<code>#define</code> в начале <code>de_chess.sma</code>)</b></summary>

После изменения плагин нужно перекомпилировать и перезапустить карту.

| Параметр | По умолчанию | Описание |
|---|---|---|
| `CHESS_AUTOPLAY` | `1` | `1` — партия стартует сама (при загрузке карты и в начале раунда); `0` — автоигра выключена, ручное управление доступно всегда |
| `CHESS_SCRIPTED` | `1` | `1` — играть заготовленные партии, `0` — случайная партия |
| `CHESS_GAME` | `0` | Какую партию играть: `0` — случайную из списка, `1`…`N` — по номеру |
| `CHESS_START_DELAY` | `10.0` | Пауза от старта карты/раунда до первого хода (сек) |
| `CHESS_MOVE_PAUSE` | `0.01` | Пауза между ходами (сек) |
| `CHESS_SPEED` | `2400.0` | Скорость фигуры по доске (юниты/с) |
| `CHESS_LIFT_SPEED` | `9600.0` | Скорость подъёма и спуска коня (юниты/с) |
| `CHESS_LIFT_MARGIN` | `16.0` | Запас по высоте над чужими фигурами при прыжке коня |
| `CHESS_CELL` | `384.0` | Размер клетки (юниты). Должен совпадать с картой |
| `CHESS_BASE` | `304.0` | Размер основания фигуры (юниты), нужен для прыжка коня |
| `CHESS_FADE_STEP` | `48` | На сколько за тик падает непрозрачность съеденной фигуры (из 255) |
| `CHESS_FADE_TICK` | `0.05` | Период тика исчезновения (сек) |
| `CHESS_SHOW_MOVES` | `0` | `1` — писать каждый ход в чат |
| `CHESS_CAPTURE_CHANCE` | `100` | Только для случайной партии: шанс (%) сделать взятие, если оно есть |
| `CHESS_MAX_PLIES` | `1000` | Только для случайной партии: максимум полуходов |
| `CHESS_DRAW_PLIES` | `100` | Только для случайной партии: столько полуходов подряд без взятий и ходов пешками — ничья |
| `CUBE_ACCESS` | `ADMIN_ALL` | Кто может двигать фигуры вручную (`ADMIN_ALL` — все, `ADMIN_KICK` — только админы) |
| `MOVE_DIST` | `384.0` | Длина одного ручного шага (юниты) |
| `MOVE_SPEED` | `300.0` | Скорость ручного движения (юниты/с) |
| `RAY_STEP` | `32.0` | Шаг между лучами проверки стен |
| `RAY_INSET` | `2.0` | Отступ лучей от краёв фигуры |

</details>

#### Как добавить свою партию

1. Создайте массив по образцу `g_szGame1`: ходы записываются как `<откуда><куда>` (например, `"e2e4"`), белые ходят первыми, дальше по очереди.
2. Добавьте для него `case` в функцию `GetScriptMove` (по образцу остальных).
3. Увеличьте `GAMES_COUNT` — он должен равняться числу партий.

В партии не должно быть рокировок и превращений пешки. Если ход невозможен, партия останавливается, а в чат выводится сообщение об ошибке.

#### Компиляция

Положите `de_chess.sma` в `addons/amxmodx/scripting/` и скомпилируйте: на Windows — перетащите файл на `compile.exe`, на Linux — запустите `./compile.sh`. Готовый `de_chess.amxx` появится в папке `compiled/` — скопируйте его в `addons/amxmodx/plugins/`. Можно также воспользоваться онлайн-компилятором на amxmodx.org.

<details>
<summary><b>Ручное управление фигурами (не доделано)</b></summary>

Это наследие первоначальной идеи — играть в шахматы вручную. Команды только физически двигают фигуру и ничего не знают о правилах: нет очерёдности ходов, проверки легальности и взятий, а внутренняя доска плагина не обновляется. Поэтому **пока идёт партия, команды блокируются** («Идёт шахматная партия…»). Они работают после окончания партии и в паузе перед следующей; с `CHESS_AUTOPLAY = 0` — всегда.

Формат команды в обычном или командном чате: `<имя фигуры> <команда>`, например `w_pawn_e2 Move Forward`.

| Команда | Направление (по осям мира) |
|---|---|
| `Move Forward` | −X |
| `Move Back` | +X |
| `Move Left` | −Y |
| `Move Right` | +Y |
| `Move Up` | +Z |
| `Move Down` | −Z |

- Регистр букв не важен.
- Одна команда сдвигает фигуру на 384 юнита (одна клетка) со скоростью 300 юнитов/с. Если путь перекрыт стеной или другой фигурой, сдвиг укорачивается, а при полной блокировке вы получите сообщение «путь перекрыт».
- По умолчанию двигать фигуры может любой игрок (`CUBE_ACCESS = ADMIN_ALL`). Чтобы разрешить это только админам, замените на `ADMIN_KICK` и перекомпилируйте плагин.

</details>

#### Хотите доделать плагин?

Плагин задумывался как **полноценные шахматы в Counter-Strike**: игроки сами двигают фигуры, а плагин следит за правилами. Эта часть не доведена до конца, но основа есть, а проект открыт — любой может продолжить работу.

**Что уже есть:**

- шахматные правила: генерация легальных ходов (`GenMoves`, `AddIfLegal`), проверка шаха (`IsAttacked`), взятие на проходе, обновление доски (`ApplyMove`), определение мата и пата (`TaskNextPly`);
- анимация хода с прыжком коня и исчезновением съеденной фигуры (`StartMoveAnim`);
- автоопределение положения доски на карте;
- ручное перемещение фигур командами чата (`CmdSay`, `MoveCube`).

**Чего не хватает для игры людей:**

- ручные команды (`MoveCube`) двигают фигуру в обход шахматных правил, а внутренняя доска (`g_iBoard`) не обновляется;
- удобный способ сделать ход (например, команда вида `e2e4`), который проходил бы через проверку правил и ту же анимацию, что уже использует автоигра;
- рокировка и превращение пешки — отдельная часть работы.

<details>
<summary><b>История версий и известные ограничения</b></summary>

**1.6**

- `CHESS_AUTOPLAY = 0` теперь действительно отключает автоигру: партия не запускается и в начале раунда (раньше отключался только запуск при загрузке карты).
- Зона поражения коня расширена со всех четырёх сторон (раньше с одной стороны, +Y, расширения не было).

**1.5**

- Плагин работает только на карте `de_chess`: на других картах он ничего не делает.
- Исправлено количество партий: шестая партия теперь тоже участвует в случайном выборе и доступна по номеру (`CHESS_GAME 6`).
- Исправлено имя автора: OVERLORD.

**Известные ограничения**

- Рокировка и превращение пешки не поддерживаются (в заготовленных партиях их нет).
- Сообщения в чате и логе — только на русском языке (прописаны прямо в коде).
- В режиме заготовленных партий плагин в конце пишет «Партия закончена.» (в партии 1 — сообщение о двух королях) и не объявляет мат или пат: эти сообщения есть только в режиме случайной партии.

</details>

#### Лицензия и автор

Исходный код плагина (`de_chess.sma`), проект карты и этот README распространяются по лицензии **GNU GPL v3.0** — полный текст в файле [`LICENSE`](LICENSE). Проект можно свободно использовать, изменять и распространять, но любая изменённая или производная версия тоже должна распространяться под GPL-3.0 с открытым исходным кодом и сохранением указания авторства.

Текстуры и другие стандартные материалы Counter-Strike 1.6 / Half-Life принадлежат Valve, и эта лицензия на них не распространяется. Проект не связан с Valve; Counter-Strike и Half-Life — торговые марки Valve.

Плагин `de_chess`, версия 1.6, автор — **OVERLORD**.

[⬆ К выбору языка](#top)

---

<a id="en"></a>

## English

[⬆ Back to language selection](#top)

> **`de_chess`** is a map for Counter-Strike 1.6 and the AMX Mod X plugin that goes with it. The map is a giant chessboard: while players fight, giant pieces play a chess game by themselves.

### ⚡ Quick install

**You need:** a Counter-Strike 1.6 server (HLDS / ReHLDS) with Metamod and AMX Mod X 1.8.2 or newer. The `fakemeta` and `hamsandwich` modules must be enabled in `addons/amxmodx/configs/modules.ini`.

1. **The map.** Put `de_chess.bsp` into the maps folder:
   `cstrike/maps/`
2. **The plugin.** Put `de_chess.amxx` into the plugins folder:
   `cstrike/addons/amxmodx/plugins/`
3. **Plugin name in `plugins.ini`.** Open `cstrike/addons/amxmodx/configs/plugins.ini` and add this line at the end, on its own:
   ```
   de_chess.amxx
   ```
   No `;` at the start — a line starting with `;` is a comment.
4. **Start it.** Restart the server or type `changelevel de_chess` in the console — and you can play!

> ⚠️ **The most common mistake is skipping step 3.** Without the entry in `plugins.ini` the plugin will not load, and the pieces will just stand still.

> 💡 **Shortcut:** copy the **contents** of the `cstrike` folder from the archive into your server's `cstrike` folder — the map and the plugin will land in the right places. Step 3 is still required.

**Check.** Type `amx_plugins` in the server console — `de_chess` version 1.6 should be listed with the status `running`. 10 seconds after a round starts, a "Началась партия №…" message appears in chat.

**Not working?**

- **The plugin is missing from the `amx_plugins` list** — you did not add `de_chess.amxx` to `plugins.ini` (or put a `;` in front of it, or misspelled the name).
- **Status `bad load`** — enable `fakemeta` and `hamsandwich` in `modules.ini`.
- **Status `running`, but the pieces stand still** — the map must be named exactly `de_chess`. Look at the `[Chess]` lines in the logs (`addons/amxmodx/logs/`).

**Optional:** add `de_chess` to `cstrike/mapcycle.txt`; if your server uses FastDL (`sv_downloadurl`), upload `maps/de_chess.bsp` to your FastDL server, otherwise players will download the map slowly. You do not have to disable the plugin on other maps — it works only on `de_chess` by itself.

### 🎮 What a player should know

- It is an absolutely classic map (bomb-defusal mode). It has buy zones — you can buy weapons, just like on any other map.
- The bomb must be planted in the center of the map.
- Each team has its own building, with an AWP on the roof of each.
- Moving pieces push players. **Watch out for knights:** if a knight lands on a player or pins one, that player is killed. The other pieces do not kill.

### 🔗 Links and my server

**You can find more details about my work here:**

| | |
|---|---|
| ✈️ **Telegram** | [t.me/VIM_UA](https://t.me/VIM_UA) |
| ▶ **YouTube** | [youtube.com/@overlord3232](https://www.youtube.com/@overlord3232) — my channel |
| 💻 **GitHub** | [github.com/Overloard3232](https://github.com/Overloard3232) — more CS 1.6 projects |

🎮 **My server.** I run my own server — come and see the map in action:

| | |
|---|---|
| **Server IP** | `57.128.210.53:27025` |
| **Connect** | in the game console: `connect 57.128.210.53:27025` |

---

### 🛠 For developers

The project is open source (GNU GPL v3.0). Want to improve the map or the plugin — take the `Project` folder, make your changes and send them back via GitHub.

#### Package contents

```
de_chess/
├── cstrike/                          ← for server installation
│   ├── addons/amxmodx/
│   │   ├── plugins/                  ← de_chess.amxx (compiled plugin)
│   │   └── scripting/                ← de_chess.sma  (plugin source)
│   └── maps/                         ← de_chess.bsp  (the map)
└── Project/                          ← for developers
    ├── Map/de_chess/                 ← map project
    └── Plugin/                       ← plugin source code
```

#### What the plugin does

- **Automatic game.** 10 seconds after the map starts, and after the start of every round, the pieces play one of **6 prepared games** by themselves (a random one, or the one set in the settings).
- **Chess rules.** Every move is checked for legality (check is taken into account); the two-square pawn move and en passant are supported. There is no castling and no pawn promotion.
- **Random game mode.** If you turn off the prepared games, the plugin plays randomly (preferring captures) and detects checkmate, stalemate and draws on its own.
- **Animation.** Pieces slide across the board at 2400 units/s. The knight jumps over other pieces; a captured piece fades out and becomes invisible and non-solid.
- **Pieces push players.** If a player has nowhere to go, an ordinary piece stops and tries again after 0.5 s. A knight, however, kills a player it lands on or pins.
- **Reset at the start of a round.** All pieces return to their starting squares, and a new game starts 10 seconds later.
- **Logging.** The start and end of games and any errors are written to the AMX Mod X log (`[Chess] ...` lines); the start and end of a game are also announced in chat.

#### How the plugin finds the pieces on the map

- The board is 8×8 cells of 384×384 units (the whole board is 3072×3072, the map is 4096).
- Every piece is a **`func_wall`** brush entity whose **`targetname`** = `<color>_<type>_<square>`: `w` — white, `b` — black; type is `pawn`, `knight`, `bishop`, `rook`, `queen`, `king`; square is the starting one (`a1`…`h8`). For example: `w_pawn_e2`, `b_knight_g8`. 32 pieces in total.
- The list of pieces is the `g_szCubes` array in the `.sma`. Both kings are required; two pieces on one square are not allowed.
- The direction of the letters (a–h) and numbers (1–8) is detected automatically from the lines a1–h1 (or a2–h2) and a1–a8 (or a2–a7), so the board can be rotated or mirrored in the editor — but these pieces must be on the map.
- The plugin works only on a map named `de_chess` (checked at the start of `plugin_init`). If you rename the map, change the name in the code as well.
- The cell size on the map must match `CHESS_CELL` (384); if it differs by more than 8 units, a warning is written to the log.

<details>
<summary><b>Prepared games</b></summary>

The moves are stored in the plugin, so each game is always played out the same way. A "ply" is one move by one side.

| # | Game | Result | Plies | Captures |
|---|---|---|---|---|
| 1 | Active opening, mass exchanges | Draw: every piece is captured, only two kings remain | 49 | 30 |
| 2 | French Defence | White checkmates on move 67 | 133 | 20 |
| 3 | Sicilian Defence, Dragon Variation | Black checkmates on move 70 | 140 | 27 |
| 4 | Slav Defence | Draw: stalemate on move 68 | 135 | 25 |
| 5 | Caro-Kann Defence | Draw: perpetual check, threefold repetition on move 66 | 132 | 25 |
| 6 | Old Indian Defence | Black checkmates with two rooks on move 67 | 134 | 18 |

</details>

<details>
<summary><b>Settings (<code>#define</code>s at the top of <code>de_chess.sma</code>)</b></summary>

After changing them, recompile the plugin and restart the map.

| Setting | Default | Description |
|---|---|---|
| `CHESS_AUTOPLAY` | `1` | `1` — a game starts by itself (on map load and at the start of every round); `0` — autoplay is off, manual control is always available |
| `CHESS_SCRIPTED` | `1` | `1` — play the prepared games, `0` — random game |
| `CHESS_GAME` | `0` | Which game to play: `0` — a random one from the list, `1`…`N` — by number |
| `CHESS_START_DELAY` | `10.0` | Pause from map/round start to the first move (sec) |
| `CHESS_MOVE_PAUSE` | `0.01` | Pause between moves (sec) |
| `CHESS_SPEED` | `2400.0` | Piece speed across the board (units/s) |
| `CHESS_LIFT_SPEED` | `9600.0` | Knight's rise and descent speed (units/s) |
| `CHESS_LIFT_MARGIN` | `16.0` | Height margin above other pieces during the knight's jump |
| `CHESS_CELL` | `384.0` | Cell size (units). Must match the map |
| `CHESS_BASE` | `304.0` | Piece base size (units), used for the knight's jump |
| `CHESS_FADE_STEP` | `48` | How much a captured piece's opacity drops per tick (out of 255) |
| `CHESS_FADE_TICK` | `0.05` | Fade-out tick period (sec) |
| `CHESS_SHOW_MOVES` | `0` | `1` — print every move in chat |
| `CHESS_CAPTURE_CHANCE` | `100` | Random game only: chance (%) to make a capture when one is available |
| `CHESS_MAX_PLIES` | `1000` | Random game only: maximum number of plies |
| `CHESS_DRAW_PLIES` | `100` | Random game only: this many plies in a row without captures or pawn moves is a draw |
| `CUBE_ACCESS` | `ADMIN_ALL` | Who can move pieces manually (`ADMIN_ALL` — everyone, `ADMIN_KICK` — admins only) |
| `MOVE_DIST` | `384.0` | Length of one manual step (units) |
| `MOVE_SPEED` | `300.0` | Manual movement speed (units/s) |
| `RAY_STEP` | `32.0` | Spacing between the wall-check rays |
| `RAY_INSET` | `2.0` | Inset of the rays from the piece edges |

</details>

#### How to add your own game

1. Create an array modeled on `g_szGame1`: moves are written as `<from><to>` (for example `"e2e4"`), White moves first, then the sides alternate.
2. Add a `case` for it to the `GetScriptMove` function (following the existing ones).
3. Increase `GAMES_COUNT` — it must equal the number of games.

A game must not contain castling or pawn promotion. If a move is impossible, the game stops and an error message is printed to chat.

#### Compiling

Put `de_chess.sma` into `addons/amxmodx/scripting/` and compile it: on Windows, drag the file onto `compile.exe`; on Linux, run `./compile.sh`. The finished `de_chess.amxx` appears in the `compiled/` folder — copy it to `addons/amxmodx/plugins/`. You can also use the online compiler at amxmodx.org.

<details>
<summary><b>Manual piece control (unfinished)</b></summary>

This is a legacy of the original idea — playing chess by hand. The commands only move a piece physically and know nothing about the rules: there is no turn order, no legality check and no captures, and the plugin's internal board is not updated. That is why **commands are blocked while a game is in progress** ("Идёт шахматная партия…"). They work after a game has finished and during the pause before the next one; with `CHESS_AUTOPLAY = 0`, always.

Command format in normal or team chat: `<piece name> <command>`, for example `w_pawn_e2 Move Forward`.

| Command | Direction (world axes) |
|---|---|
| `Move Forward` | −X |
| `Move Back` | +X |
| `Move Left` | −Y |
| `Move Right` | +Y |
| `Move Up` | +Z |
| `Move Down` | −Z |

- Letter case does not matter.
- One command moves the piece by 384 units (one cell) at 300 units/s. If a wall or another piece is in the way, the move is shortened; if the path is completely blocked, you get a "путь перекрыт" ("path blocked") message.
- By default any player can move pieces (`CUBE_ACCESS = ADMIN_ALL`). To allow only admins, change it to `ADMIN_KICK` and recompile the plugin.

</details>

#### Want to finish the plugin?

The plugin was originally conceived as **full chess inside Counter-Strike**: players move the pieces themselves, and the plugin enforces the rules. That part was never finished, but the foundation is there, and the project is open source — anyone can pick it up.

**What already exists:**

- chess rules: legal move generation (`GenMoves`, `AddIfLegal`), check detection (`IsAttacked`), en passant, board update (`ApplyMove`), checkmate and stalemate detection (`TaskNextPly`);
- move animation with the knight's jump and the fading of captured pieces (`StartMoveAnim`);
- automatic board orientation detection;
- manual piece movement with chat commands (`CmdSay`, `MoveCube`).

**What is missing for human play:**

- the manual commands (`MoveCube`) bypass the chess rules, and the internal board (`g_iBoard`) is not updated;
- a convenient way for a player to make a move (for example, a command like `e2e4`) that goes through the rules check and the same animation the autoplay already uses;
- castling and pawn promotion — a separate piece of work.

<details>
<summary><b>Version history and known limitations</b></summary>

**1.6**

- `CHESS_AUTOPLAY = 0` now really turns autoplay off: a game is not started at the beginning of a round either (before, it only disabled the start on map load).
- The knight's kill zone is now expanded on all four sides (before, one side, +Y, was not expanded).

**1.5**

- The plugin works only on the `de_chess` map: on other maps it does nothing.
- The number of games is fixed: the sixth game now takes part in the random choice and can be selected by number (`CHESS_GAME 6`).
- The author name is corrected: OVERLORD.

**Known limitations**

- Castling and pawn promotion are not supported (the prepared games contain neither).
- Chat and log messages are in Russian only (they are written directly in the code).
- In the prepared-games mode the plugin ends with "Партия закончена." (game 1 gets the two-kings message) and does not announce checkmate or stalemate: those messages exist only in the random-game mode.

</details>

#### License and author

The plugin source code (`de_chess.sma`), the map project and this README are released under the **GNU GPL v3.0** — the full text is in the [`LICENSE`](LICENSE) file. You are free to use, modify and distribute the project, but any modified or derived version must also be distributed under GPL-3.0 with its source code open and the original attribution kept.

The textures and other stock materials of Counter-Strike 1.6 / Half-Life belong to Valve and are not covered by this license. The project is not affiliated with Valve; Counter-Strike and Half-Life are trademarks of Valve.

Plugin `de_chess`, version 1.6, by **OVERLORD**.

[⬆ Back to language selection](#top)

---

<a id="uk"></a>

## Українська

[⬆ До вибору мови](#top)

> **`de_chess`** — карта для Counter-Strike 1.6 та плагін AMX Mod X до неї. Карту зроблено як величезну шахову дошку: поки гравці воюють, гігантські фігури самі розігрують шахову партію.

### ⚡ Швидке встановлення

**Що потрібно:** сервер Counter-Strike 1.6 (HLDS / ReHLDS) з Metamod і AMX Mod X 1.8.2 або новішим. У `addons/amxmodx/configs/modules.ini` мають бути ввімкнені модулі `fakemeta` і `hamsandwich`.

1. **Карта.** Закиньте `de_chess.bsp` до папки карт:
   `cstrike/maps/`
2. **Плагін.** Закиньте `de_chess.amxx` до папки плагінів:
   `cstrike/addons/amxmodx/plugins/`
3. **Ім'я плагіна в `plugins.ini`.** Відкрийте файл `cstrike/addons/amxmodx/configs/plugins.ini` і допишіть наприкінці окремим рядком:
   ```
   de_chess.amxx
   ```
   Без `;` на початку — рядок зі `;` вважається закоментованим.
4. **Запускайте.** Перезапустіть сервер або введіть у консолі `changelevel de_chess` — і можна грати!

> ⚠️ **Найчастіша помилка — забути крок 3.** Без запису в `plugins.ini` плагін не завантажиться, і фігури стоятимуть нерухомо.

> 💡 **Швидкий спосіб:** скопіюйте **вміст** папки `cstrike` з архіву до папки `cstrike` вашого сервера — карта й плагін ляжуть куди потрібно. Крок 3 однаково зробити обов'язково.

**Перевірка.** У консолі сервера введіть `amx_plugins` — у списку має бути `de_chess` версії 1.6 зі статусом `running`. Через 10 секунд після початку раунду в чаті з'явиться повідомлення «Началась партия №…».

**Не працює?**

- **Плагіна немає в списку `amx_plugins`** — ви не додали `de_chess.amxx` до `plugins.ini` (або поставили перед ним `;`, або помилилися в назві).
- **Статус `bad load`** — увімкніть `fakemeta` і `hamsandwich` у `modules.ini`.
- **Статус `running`, але фігури стоять** — карта має називатися рівно `de_chess`. Подивіться рядки `[Chess]` у логах `addons/amxmodx/logs/`.

**За бажанням:** додайте `de_chess` до `cstrike/mapcycle.txt`; якщо на сервері ввімкнено FastDL (`sv_downloadurl`), завантажте `maps/de_chess.bsp` на FastDL-сервер, інакше гравці завантажуватимуть карту повільно. Плагін можна не вимикати на інших картах — він сам працює лише на `de_chess`.

### 🎮 Що потрібно знати гравцеві

- Це абсолютно класична карта (режим закладання бомби). На ній є зони закупівлі — можна купувати зброю, як на будь-якій іншій карті.
- Бомбу потрібно закладати в центрі карти.
- У кожної команди є своя будівля, на даху кожної лежить AWP.
- Фігури, що рухаються, штовхають гравців. **Обережно з кіньми:** якщо кінь приземлиться на гравця або затисне його, гравець загине. Інші фігури не вбивають.

### 🔗 Посилання та мій сервер

**Докладніше з моїми роботами ви можете ознайомитися тут:**

| | |
|---|---|
| ✈️ **Telegram** | [t.me/VIM_UA](https://t.me/VIM_UA) |
| ▶ **YouTube** | [youtube.com/@overlord3232](https://www.youtube.com/@overlord3232) — мій канал |
| 💻 **GitHub** | [github.com/Overloard3232](https://github.com/Overloard3232) — інші проєкти для CS 1.6 |

🎮 **Мій сервер.** У мене є власний сервер — заходьте подивитися карту в дії:

| | |
|---|---|
| **IP сервера** | `57.128.210.53:27025` |
| **Підключитися** | у консолі гри: `connect 57.128.210.53:27025` |

---

### 🛠 Для розробників

Проєкт має відкритий код (GNU GPL v3.0). Хочете доопрацювати карту чи плагін — беріть папку `Project`, вносьте зміни й надсилайте їх через GitHub.

#### Склад архіву

```
de_chess/
├── cstrike/                          ← для встановлення на сервер
│   ├── addons/amxmodx/
│   │   ├── plugins/                  ← de_chess.amxx (скомпільований плагін)
│   │   └── scripting/                ← de_chess.sma  (вихідний код плагіна)
│   └── maps/                         ← de_chess.bsp  (карта)
└── Project/                          ← для розробників
    ├── Map/de_chess/                 ← проєкт карти
    └── Plugin/                       ← вихідний код плагіна
```

#### Що вміє плагін

- **Автоматична партія.** Через 10 секунд після старту карти та після початку кожного раунду фігури самі грають одну з **6 заготовлених партій** (випадкову або задану в налаштуваннях).
- **Шахові правила.** Кожен хід перевіряється на легальність (з урахуванням шаху); є хід пішака на дві клітинки та взяття на проході. Рокіровки й перетворення пішака немає.
- **Режим випадкової партії.** Якщо вимкнути заготовлені партії, плагін грає випадково (віддаючи перевагу взяттям) і сам визначає мат, пат і нічию.
- **Анімація.** Фігури їдуть зі швидкістю 2400 юнітів/с. Кінь перестрибує через інші фігури; з'їдена фігура плавно розчиняється й стає невидимою та нетвердою.
- **Фігури штовхають гравців.** Якщо гравцю нікуди відступити, звичайна фігура зупиняється й через 0,5 с пробує знову. Кінь же вбиває гравця, на якого приземлився або якого затиснув.
- **Скидання на початку раунду.** Усі фігури повертаються на стартові клітинки, а через 10 секунд починається нова партія.
- **Лог.** Початок і закінчення партій та помилки пишуться в лог AMX Mod X (рядки `[Chess] ...`); початок і закінчення партії оголошуються й у чаті.

#### Як плагін знаходить фігури на карті

- Дошка — 8×8 клітинок по 384×384 юніти (уся дошка 3072×3072, карта 4096).
- Кожна фігура — брашева сутність **`func_wall`**, у якої **`targetname`** = `<колір>_<тип>_<клітинка>`: `w` — білі, `b` — чорні; тип — `pawn`, `knight`, `bishop`, `rook`, `queen`, `king`; клітинка — стартова (`a1`…`h8`). Наприклад: `w_pawn_e2`, `b_knight_g8`. Усього 32 фігури.
- Список фігур — масив `g_szCubes` у `.sma`. Обидва королі обов'язкові, дві фігури на одній клітинці не допускаються.
- Напрямок літер (a–h) і цифр (1–8) визначається автоматично за лініями a1–h1 (або a2–h2) і a1–a8 (або a2–a7), тому дошку можна повертати й віддзеркалювати в редакторі — але ці фігури мають бути на карті.
- Плагін працює лише на карті `de_chess` (перевірка на початку `plugin_init`). Якщо перейменуєте карту — змініть назву й у коді.
- Розмір клітинки на карті має збігатися з `CHESS_CELL` (384); у разі розбіжності понад 8 юнітів у лог потрапляє попередження.

<details>
<summary><b>Заготовлені партії</b></summary>

Ходи записано в плагіні, тому кожна партія завжди розігрується однаково. «Піврух» — хід однієї зі сторін.

| № | Партія | Підсумок | Піврухів | Взяттів |
|---|---|---|---|---|
| 1 | Активний дебют, масові розміни | Нічия: з'їдено всі фігури, лишаються два королі | 49 | 30 |
| 2 | Французький захист | Мат білими на 67-му ході | 133 | 20 |
| 3 | Сицилійський захист, варіант Дракона | Мат чорними на 70-му ході | 140 | 27 |
| 4 | Слов'янський захист | Нічия: пат на 68-му ході | 135 | 25 |
| 5 | Захист Каро-Канн | Нічия: вічний шах, триразове повторення на 66-му ході | 132 | 25 |
| 6 | Староіндійський захист | Мат чорними двома турами на 67-му ході | 134 | 18 |

</details>

<details>
<summary><b>Налаштування (<code>#define</code> на початку <code>de_chess.sma</code>)</b></summary>

Після зміни плагін потрібно перекомпілювати й перезапустити карту.

| Параметр | За замовчуванням | Опис |
|---|---|---|
| `CHESS_AUTOPLAY` | `1` | `1` — партія стартує сама (під час завантаження карти та на початку раунду); `0` — автогру вимкнено, ручне керування доступне завжди |
| `CHESS_SCRIPTED` | `1` | `1` — грати заготовлені партії, `0` — випадкова партія |
| `CHESS_GAME` | `0` | Яку партію грати: `0` — випадкову зі списку, `1`…`N` — за номером |
| `CHESS_START_DELAY` | `10.0` | Пауза від старту карти/раунду до першого ходу (сек) |
| `CHESS_MOVE_PAUSE` | `0.01` | Пауза між ходами (сек) |
| `CHESS_SPEED` | `2400.0` | Швидкість фігури по дошці (юніти/с) |
| `CHESS_LIFT_SPEED` | `9600.0` | Швидкість підйому й спуску коня (юніти/с) |
| `CHESS_LIFT_MARGIN` | `16.0` | Запас по висоті над чужими фігурами під час стрибка коня |
| `CHESS_CELL` | `384.0` | Розмір клітинки (юніти). Має збігатися з картою |
| `CHESS_BASE` | `304.0` | Розмір основи фігури (юніти), потрібен для стрибка коня |
| `CHESS_FADE_STEP` | `48` | На скільки за тік падає непрозорість з'їденої фігури (з 255) |
| `CHESS_FADE_TICK` | `0.05` | Період тіка зникнення (сек) |
| `CHESS_SHOW_MOVES` | `0` | `1` — писати кожен хід у чат |
| `CHESS_CAPTURE_CHANCE` | `100` | Лише для випадкової партії: шанс (%) зробити взяття, якщо воно є |
| `CHESS_MAX_PLIES` | `1000` | Лише для випадкової партії: максимум піврухів |
| `CHESS_DRAW_PLIES` | `100` | Лише для випадкової партії: стільки піврухів поспіль без взяттів і ходів пішаків — нічия |
| `CUBE_ACCESS` | `ADMIN_ALL` | Хто може рухати фігури вручну (`ADMIN_ALL` — усі, `ADMIN_KICK` — лише адміни) |
| `MOVE_DIST` | `384.0` | Довжина одного ручного кроку (юніти) |
| `MOVE_SPEED` | `300.0` | Швидкість ручного руху (юніти/с) |
| `RAY_STEP` | `32.0` | Крок між променями перевірки стін |
| `RAY_INSET` | `2.0` | Відступ променів від країв фігури |

</details>

#### Як додати власну партію

1. Створіть масив за зразком `g_szGame1`: ходи записуються як `<звідки><куди>` (наприклад, `"e2e4"`), білі ходять першими, далі по черзі.
2. Додайте для нього `case` у функцію `GetScriptMove` (за зразком інших).
3. Збільште `GAMES_COUNT` — він має дорівнювати кількості партій.

У партії не має бути рокіровок і перетворень пішака. Якщо хід неможливий, партія зупиняється, а в чат виводиться повідомлення про помилку.

#### Компіляція

Покладіть `de_chess.sma` у `addons/amxmodx/scripting/` і скомпілюйте: на Windows — перетягніть файл на `compile.exe`, на Linux — запустіть `./compile.sh`. Готовий `de_chess.amxx` з'явиться в папці `compiled/` — скопіюйте його до `addons/amxmodx/plugins/`. Також можна скористатися онлайн-компілятором на amxmodx.org.

<details>
<summary><b>Ручне керування фігурами (не доопрацьовано)</b></summary>

Це спадок первісної ідеї — грати в шахи вручну. Команди лише фізично рухають фігуру й нічого не знають про правила: немає черговості ходів, перевірки легальності та взяттів, а внутрішня дошка плагіна не оновлюється. Тому **поки триває партія, команди блокуються** («Идёт шахматная партия…»). Вони працюють після закінчення партії та в паузі перед наступною; з `CHESS_AUTOPLAY = 0` — завжди.

Формат команди у звичайному або командному чаті: `<ім'я фігури> <команда>`, наприклад `w_pawn_e2 Move Forward`.

| Команда | Напрямок (за осями світу) |
|---|---|
| `Move Forward` | −X |
| `Move Back` | +X |
| `Move Left` | −Y |
| `Move Right` | +Y |
| `Move Up` | +Z |
| `Move Down` | −Z |

- Регістр літер не має значення.
- Одна команда зсуває фігуру на 384 юніти (одна клітинка) зі швидкістю 300 юнітів/с. Якщо шлях перекрито стіною чи іншою фігурою, зсув скорочується, а за повного блокування ви отримаєте повідомлення «путь перекрыт».
- За замовчуванням рухати фігури може будь-який гравець (`CUBE_ACCESS = ADMIN_ALL`). Щоб дозволити це лише адмінам, замініть на `ADMIN_KICK` і перекомпілюйте плагін.

</details>

#### Хочете доробити плагін?

Плагін замислювався як **повноцінні шахи в Counter-Strike**: гравці самі рухають фігури, а плагін стежить за правилами. Цю частину не доведено до кінця, але основа є, а проєкт відкритий — будь-хто може продовжити роботу.

**Що вже є:**

- шахові правила: генерація легальних ходів (`GenMoves`, `AddIfLegal`), перевірка шаху (`IsAttacked`), взяття на проході, оновлення дошки (`ApplyMove`), визначення мату й пату (`TaskNextPly`);
- анімація ходу зі стрибком коня та зникненням з'їденої фігури (`StartMoveAnim`);
- автовизначення положення дошки на карті;
- ручне переміщення фігур командами чату (`CmdSay`, `MoveCube`).

**Чого бракує для гри людей:**

- ручні команди (`MoveCube`) рухають фігуру в обхід шахових правил, а внутрішня дошка (`g_iBoard`) не оновлюється;
- зручний спосіб зробити хід (наприклад, команда виду `e2e4`), який проходив би через перевірку правил і ту саму анімацію, що вже використовує автогра;
- рокіровка та перетворення пішака — окрема частина роботи.

<details>
<summary><b>Історія версій і відомі обмеження</b></summary>

**1.6**

- `CHESS_AUTOPLAY = 0` тепер справді вимикає автогру: партія не запускається й на початку раунду (раніше вимикався лише запуск під час завантаження карти).
- Зону ураження коня розширено з усіх чотирьох боків (раніше з одного боку, +Y, розширення не було).

**1.5**

- Плагін працює лише на карті `de_chess`: на інших картах він нічого не робить.
- Виправлено кількість партій: шоста партія тепер теж бере участь у випадковому виборі й доступна за номером (`CHESS_GAME 6`).
- Виправлено ім'я автора: OVERLORD.

**Відомі обмеження**

- Рокіровка та перетворення пішака не підтримуються (у заготовлених партіях їх немає).
- Повідомлення в чаті та лозі — лише російською мовою (прописані прямо в коді).
- У режимі заготовлених партій плагін наприкінці пише «Партия закончена.» (у партії 1 — повідомлення про двох королів) і не оголошує мат чи пат: ці повідомлення є лише в режимі випадкової партії.

</details>

#### Ліцензія та автор

Вихідний код плагіна (`de_chess.sma`), проєкт карти та цей README поширюються за ліцензією **GNU GPL v3.0** — повний текст у файлі [`LICENSE`](LICENSE). Проєкт можна вільно використовувати, змінювати й поширювати, але будь-яка змінена або похідна версія теж має поширюватися під GPL-3.0 з відкритим вихідним кодом і збереженням зазначення авторства.

Текстури й інші стандартні матеріали Counter-Strike 1.6 / Half-Life належать Valve, і ця ліцензія на них не поширюється. Проєкт не пов'язаний із Valve; Counter-Strike і Half-Life — торгові марки Valve.

Плагін `de_chess`, версія 1.6, автор — **OVERLORD**.

[⬆ До вибору мови](#top)
