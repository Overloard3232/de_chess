============================================================
  de_chess
  Counter-Strike 1.6 / AMX Mod X / Open source
============================================================

  Русский .... этот README сделан на трёх языках.
  English .... this README is available in three languages.
  Українська . цей README зроблено трьома мовами.

  Это open source проект - он открыт для доработок.
  This is an open source project - it is open for contributions.
  Це open source проєкт - він відкритий для доопрацювань.

  ------------------------------------------------------------
  ДВЕ ВЕРСИИ README / TWO README VERSIONS / ДВІ ВЕРСІЇ README
  ------------------------------------------------------------
  Русский ....  README.txt - краткая версия (быстро и просто),
                README.md  - длинная, подробная версия.
  English ....  README.txt - short version (quick and simple),
                README.md  - long, detailed version.
  Українська .  README.txt - коротка версія (швидко й просто),
                README.md  - довга, докладна версія.

  Ищите заголовки / Look for the headings / Шукайте заголовки:
      === РУССКИЙ ===   === ENGLISH ===   === УКРАЇНСЬКА ===


############################################################
=== РУССКИЙ ===
############################################################

ЧТО ЭТО
-------
Карта-шахматная доска для Counter-Strike 1.6. Пока вы воюете,
гигантские фигуры сами разыгрывают шахматную партию.

Это БЫСТРАЯ версия README. Если хотите более детально
ознакомиться с возможностями плагина - откройте README.md.


БЫСТРАЯ УСТАНОВКА
-----------------
Нужен сервер CS 1.6 с Metamod и AMX Mod X 1.8.2 или новее
(в modules.ini включены fakemeta и hamsandwich).

  1. Закиньте карту de_chess.bsp в папку карт:
         cstrike/maps/

  2. Закиньте плагин de_chess.amxx в папку плагинов:
         cstrike/addons/amxmodx/plugins/

  3. Откройте файл:
         cstrike/addons/amxmodx/configs/plugins.ini
     и допишите в конец отдельной строкой имя плагина:
         de_chess.amxx
     (без ";" в начале - строка со ";" не работает)

  4. Перезапустите сервер или введите в консоли:
         changelevel de_chess

ВСЁ! Можно играть.

  ВАЖНО: самая частая ошибка - забыть шаг 3. Без записи в
  plugins.ini плагин не загрузится, и фигуры будут стоять.

  Подсказка: можно просто скопировать ВСЁ содержимое папки
  cstrike из архива в папку cstrike сервера. Шаг 3 всё равно
  нужно сделать.


ПРОВЕРКА
--------
В консоли сервера введите: amx_plugins
Должна быть строка de_chess (версия 1.6) со статусом running.
Через 10 секунд после начала раунда в чате появится сообщение
"Началась партия".

Не работает?
  - Плагина нет в списке   -> вы не вписали de_chess.amxx в
                              plugins.ini (или стоит ";").
  - Статус bad load        -> включите fakemeta и hamsandwich
                              в modules.ini.
  - running, но фигуры     -> карта должна называться ровно
    стоят                     de_chess.


КАК ИГРАТЬ
----------
 * Абсолютно классическая карта. Есть закупка - можно
   покупать оружие, как на любой другой карте.
 * Бомбу закладывать в центре карты.
 * У каждой команды своё здание, на крыше лежит AWP.
 * Едущие фигуры толкают игроков. Осторожно с конями: конь,
   приземлившийся на игрока или зажавший его, убивает.


ССЫЛКИ И МОЙ СЕРВЕР
-------------------
Более подробно с моими работами вы можете ознакомиться здесь:

  Telegram: https://t.me/VIM_UA
  YouTube:  https://www.youtube.com/@overlord3232
  GitHub:   https://github.com/Overloard3232

МОЙ СЕРВЕР: у меня есть свой сервер - заходите посмотреть
карту в действии!
  IP сервера: 57.128.210.53:27025
  (в консоли игры: connect 57.128.210.53:27025)


ДЛЯ РАЗРАБОТЧИКОВ
-----------------
Проект open source, лицензия GNU GPL v3.0. Доработки приветствуются.

 * Папка Project: Map/de_chess - проект карты, Plugin - исходник.
   Исходник плагина также лежит в cstrike/addons/amxmodx/scripting/
   (файл de_chess.sma).
 * Компиляция: положите de_chess.sma в scripting/ и на Windows
   перетащите на compile.exe, на Linux запустите ./compile.sh.
   Готовый de_chess.amxx появится в compiled/ - скопируйте его
   в plugins/.
 * Настройки - это #define в начале de_chess.sma. Главные:
     CHESS_AUTOPLAY    1 - партия стартует сама, 0 - выключено
     CHESS_SCRIPTED    1 - заготовленные партии, 0 - случайная
     CHESS_GAME        0 - случайная из списка, 1..N - по номеру
     CHESS_START_DELAY пауза до первого хода (10 сек)
     CHESS_SPEED       скорость фигур (2400 юнитов/с)
     CHESS_SHOW_MOVES  1 - писать каждый ход в чат
   После изменений перекомпилируйте плагин и перезапустите карту.
 * Как плагин находит фигуры: каждая фигура - func_wall с
   targetname вида <цвет>_<тип>_<клетка>, например w_pawn_e2 или
   b_knight_g8. Всего 32 фигуры. Плагин работает только на карте
   de_chess.
 * Своя партия: 1) создайте массив по образцу g_szGame1 (ходы
   вида "e2e4", белые первые); 2) добавьте case в GetScriptMove;
   3) увеличьте GAMES_COUNT. Без рокировок и превращения пешки.
 * Хотите доделать? Изначально плагин задумывался как настоящие
   шахматы, где игроки сами двигают фигуры. Не доделано: ручные
   команды двигают фигуры в обход правил, нет удобной команды
   хода (вроде e2e4), нет рокировки и превращения пешки.
   Правила, анимация и определение мата/пата уже есть.

Полная версия с таблицами настроек, списком партий и подробностями
- в файле README.md.

Лицензия: GNU GPL v3.0 (файл LICENSE). Текстуры и материалы
CS 1.6 / Half-Life принадлежат Valve; проект с Valve не связан.
Плагин de_chess, версия 1.6, автор - OVERLORD.



############################################################
=== ENGLISH ===
############################################################

WHAT IS THIS
------------
A chessboard map for Counter-Strike 1.6. While you fight, giant
pieces play a chess game by themselves.

This is the QUICK version of the README. If you want to learn
the plugin's features in more detail - open README.md.


QUICK INSTALL
-------------
You need a CS 1.6 server with Metamod and AMX Mod X 1.8.2 or
newer (fakemeta and hamsandwich enabled in modules.ini).

  1. Put the map de_chess.bsp into the maps folder:
         cstrike/maps/

  2. Put the plugin de_chess.amxx into the plugins folder:
         cstrike/addons/amxmodx/plugins/

  3. Open the file:
         cstrike/addons/amxmodx/configs/plugins.ini
     and add the plugin name at the end, on its own line:
         de_chess.amxx
     (no ";" at the start - a line starting with ";" is ignored)

  4. Restart the server or type this in the console:
         changelevel de_chess

DONE! You can play.

  IMPORTANT: the most common mistake is skipping step 3. Without
  the entry in plugins.ini the plugin will not load and the
  pieces will just stand still.

  Tip: you can simply copy ALL the contents of the cstrike folder
  from the archive into your server's cstrike folder. Step 3 is
  still required.


CHECK
-----
Type this in the server console: amx_plugins
You should see de_chess (version 1.6) with the status running.
10 seconds after a round starts, a message "Началась партия"
appears in chat.

Not working?
  - Plugin not in the list -> you did not add de_chess.amxx to
                              plugins.ini (or there is a ";").
  - Status bad load        -> enable fakemeta and hamsandwich in
                              modules.ini.
  - running, but pieces    -> the map must be named exactly
    stand still               de_chess.


HOW TO PLAY
-----------
 * An absolutely classic map. It has buy zones - you can buy
   weapons, just like on any other map.
 * Plant the bomb in the center of the map.
 * Each team has its own building with an AWP on the roof.
 * Moving pieces push players. Beware of knights: a knight that
   lands on a player or pins one kills them.


LINKS AND MY SERVER
-------------------
You can find more details about my work here:

  Telegram: https://t.me/VIM_UA
  YouTube:  https://www.youtube.com/@overlord3232
  GitHub:   https://github.com/Overloard3232

MY SERVER: I run my own server - come and see the map in action!
  Server IP: 57.128.210.53:27025
  (in the game console: connect 57.128.210.53:27025)


FOR DEVELOPERS
--------------
Open source project, GNU GPL v3.0 license. Contributions welcome.

 * The Project folder: Map/de_chess is the map project, Plugin is
   the source code. The plugin source is also in
   cstrike/addons/amxmodx/scripting/ (file de_chess.sma).
 * Compiling: put de_chess.sma into scripting/ and on Windows drag
   it onto compile.exe, on Linux run ./compile.sh. The finished
   de_chess.amxx appears in compiled/ - copy it to plugins/.
 * Settings are #defines at the top of de_chess.sma. Main ones:
     CHESS_AUTOPLAY    1 - a game starts by itself, 0 - off
     CHESS_SCRIPTED    1 - prepared games, 0 - random game
     CHESS_GAME        0 - random from the list, 1..N - by number
     CHESS_START_DELAY pause before the first move (10 sec)
     CHESS_SPEED       piece speed (2400 units/s)
     CHESS_SHOW_MOVES  1 - print every move in chat
   After changing them, recompile the plugin and restart the map.
 * How the plugin finds the pieces: each piece is a func_wall with
   a targetname like <color>_<type>_<square>, for example w_pawn_e2
   or b_knight_g8. 32 pieces in total. The plugin works only on
   the map named de_chess.
 * Your own game: 1) create an array modeled on g_szGame1 (moves
   like "e2e4", White first); 2) add a case to GetScriptMove;
   3) increase GAMES_COUNT. No castling or pawn promotion.
 * Want to finish it? The plugin was originally meant to be real
   chess where players move the pieces themselves. Unfinished:
   the manual commands move pieces bypassing the rules, there is
   no convenient move command (like e2e4), and no castling or
   pawn promotion. The rules, animation and checkmate/stalemate
   detection already exist.

The full version with settings tables, the list of games and more
details is in the file README.md.

License: GNU GPL v3.0 (file LICENSE). Textures and materials of
CS 1.6 / Half-Life belong to Valve; the project is not affiliated
with Valve. Plugin de_chess, version 1.6, by OVERLORD.



############################################################
=== УКРАЇНСЬКА ===
############################################################

ЩО ЦЕ
-----
Карта-шахова дошка для Counter-Strike 1.6. Поки ви воюєте,
гігантські фігури самі розігрують шахову партію.

Це ШВИДКА версія README. Якщо хочете докладніше ознайомитися
з можливостями плагіна - відкрийте README.md.


ШВИДКЕ ВСТАНОВЛЕННЯ
-------------------
Потрібен сервер CS 1.6 з Metamod і AMX Mod X 1.8.2 або новішим
(у modules.ini ввімкнені fakemeta і hamsandwich).

  1. Закиньте карту de_chess.bsp до папки карт:
         cstrike/maps/

  2. Закиньте плагін de_chess.amxx до папки плагінів:
         cstrike/addons/amxmodx/plugins/

  3. Відкрийте файл:
         cstrike/addons/amxmodx/configs/plugins.ini
     і допишіть наприкінці окремим рядком ім'я плагіна:
         de_chess.amxx
     (без ";" на початку - рядок зі ";" не працює)

  4. Перезапустіть сервер або введіть у консолі:
         changelevel de_chess

ГОТОВО! Можна грати.

  ВАЖЛИВО: найчастіша помилка - забути крок 3. Без запису в
  plugins.ini плагін не завантажиться, і фігури стоятимуть.

  Підказка: можна просто скопіювати ВЕСЬ вміст папки cstrike
  з архіву до папки cstrike сервера. Крок 3 однаково потрібно
  зробити.


ПЕРЕВІРКА
---------
У консолі сервера введіть: amx_plugins
Має бути рядок de_chess (версія 1.6) зі статусом running.
Через 10 секунд після початку раунду в чаті з'явиться
повідомлення "Началась партия".

Не працює?
  - Плагіна немає в списку -> ви не вписали de_chess.amxx до
                              plugins.ini (або стоїть ";").
  - Статус bad load        -> увімкніть fakemeta і hamsandwich
                              у modules.ini.
  - running, але фігури    -> карта має називатися рівно
    стоять                    de_chess.


ЯК ГРАТИ
--------
 * Абсолютно класична карта. Є закупівля - можна купувати
   зброю, як на будь-якій іншій карті.
 * Бомбу закладати в центрі карти.
 * У кожної команди своя будівля, на даху лежить AWP.
 * Фігури, що рухаються, штовхають гравців. Обережно з кіньми:
   кінь, що приземлився на гравця або затиснув його, вбиває.


ПОСИЛАННЯ ТА МІЙ СЕРВЕР
-----------------------
Докладніше з моїми роботами ви можете ознайомитися тут:

  Telegram: https://t.me/VIM_UA
  YouTube:  https://www.youtube.com/@overlord3232
  GitHub:   https://github.com/Overloard3232

МІЙ СЕРВЕР: у мене є власний сервер - заходьте подивитися
карту в дії!
  IP сервера: 57.128.210.53:27025
  (у консолі гри: connect 57.128.210.53:27025)


ДЛЯ РОЗРОБНИКІВ
---------------
Проєкт з відкритим кодом, ліцензія GNU GPL v3.0. Доопрацювання
вітаються.

 * Папка Project: Map/de_chess - проєкт карти, Plugin - вихідний
   код. Вихідний код плагіна також лежить у
   cstrike/addons/amxmodx/scripting/ (файл de_chess.sma).
 * Компіляція: покладіть de_chess.sma у scripting/ і на Windows
   перетягніть на compile.exe, на Linux запустіть ./compile.sh.
   Готовий de_chess.amxx з'явиться в compiled/ - скопіюйте його
   до plugins/.
 * Налаштування - це #define на початку de_chess.sma. Головні:
     CHESS_AUTOPLAY    1 - партія стартує сама, 0 - вимкнено
     CHESS_SCRIPTED    1 - заготовлені партії, 0 - випадкова
     CHESS_GAME        0 - випадкова зі списку, 1..N - за номером
     CHESS_START_DELAY пауза до першого ходу (10 сек)
     CHESS_SPEED       швидкість фігур (2400 юнітів/с)
     CHESS_SHOW_MOVES  1 - писати кожен хід у чат
   Після змін перекомпілюйте плагін і перезапустіть карту.
 * Як плагін знаходить фігури: кожна фігура - func_wall з
   targetname виду <колір>_<тип>_<клітинка>, наприклад w_pawn_e2
   або b_knight_g8. Усього 32 фігури. Плагін працює лише на карті
   de_chess.
 * Власна партія: 1) створіть масив за зразком g_szGame1 (ходи
   виду "e2e4", білі перші); 2) додайте case до GetScriptMove;
   3) збільште GAMES_COUNT. Без рокіровок і перетворення пішака.
 * Хочете доробити? Спочатку плагін задумувався як справжні
   шахи, де гравці самі рухають фігури. Не доопрацьовано: ручні
   команди рухають фігури в обхід правил, немає зручної команди
   ходу (на кшталт e2e4), немає рокіровки й перетворення пішака.
   Правила, анімація та визначення мату/пату вже є.

Повна версія з таблицями налаштувань, списком партій та
подробицями - у файлі README.md.

Ліцензія: GNU GPL v3.0 (файл LICENSE). Текстури й матеріали
CS 1.6 / Half-Life належать Valve; проєкт із Valve не пов'язаний.
Плагін de_chess, версія 1.6, автор - OVERLORD.
