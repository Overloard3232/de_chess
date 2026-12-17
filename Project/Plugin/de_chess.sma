/*
 * de_chess - chess game played by giant pieces on the de_chess map (Counter-Strike 1.6, AMX Mod X)
 * Copyright (C) 2026 OVERLORD
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, version 3.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

#include <amxmodx>
#include <amxmisc>
#include <fakemeta>
#include <hamsandwich>

/* ================= НАСТРОЙКИ ================= */

#define CUBE_ACCESS	ADMIN_ALL	// кто может двигать вручную (ADMIN_KICK - только админы)
#define MOVE_DIST	384.0		// на сколько юнитов двигать вручную
#define MOVE_SPEED	300.0		// скорость ручного движения, юнитов в секунду
#define RAY_STEP	32.0		// шаг между лучами проверки стен
#define RAY_INSET	2.0		// отступ лучей от краёв куба

// --- Шахматная партия ---
#define CHESS_AUTOPLAY		1	// 1 - при старте карты разыгрывать партию, 0 - выключить
#define CHESS_CELL		384.0	// размер клетки доски (юниты)
#define CHESS_BASE		304.0	// размер основания фигуры (юниты)
#define CHESS_START_DELAY	10.0	// пауза от старта карты до первого хода (сек)
#define CHESS_MOVE_PAUSE	0.01	// пауза между ходами (сек)
#define CHESS_SPEED		2400.0	// скорость фигуры по доске (юнитов в секунду)
#define CHESS_LIFT_SPEED	9600.0	// скорость подъёма/спуска при "прыжке" (юнитов в секунду)
#define CHESS_LIFT_MARGIN	16.0	// запас по высоте над чужими фигурами при прыжке
#define CHESS_FADE_STEP		48	// на сколько падает видимость за один тик (из 255)
#define CHESS_FADE_TICK		0.05	// период тика исчезновения (сек)
#define CHESS_CAPTURE_CHANCE	100	// %: если у стороны есть взятие, шанс что она его сделает (100 = всегда)
#define CHESS_MAX_PLIES		1000	// предохранитель: максимум ходов в партии (белые + чёрные)
#define CHESS_DRAW_PLIES	100	// столько ходов подряд без взятий и ходов пешками = ничья
#define CHESS_SHOW_MOVES	0	// 1 - писать каждый ход в чат

// 1 - играть заготовленные партии (список ниже), 0 - случайная партия, как раньше
// CHESS_CAPTURE_CHANCE, CHESS_MAX_PLIES и CHESS_DRAW_PLIES работают только в случайной партии
#define CHESS_SCRIPTED		1
#define CHESS_GAME		0	// какую заготовленную партию играть: 0 - случайную из списка, 1..N - по номеру

// { имя для команды в чате, targetname объекта func_wall на карте }
// Чтобы добавить куб - добавьте строку (не забудьте запятую)
// Имя фигуры для партии: <цвет>_<тип>_<клетка>, например w_pawn_a2 или b_knight_g8
new const g_szCubes[][][] =
{
	// Белые пешки! "w_" флаг что они белые "pawn" - пешка, "a2" адресс начальной точки спавна на шахматной доске
	{ "w_pawn_a2", "w_pawn_a2" },
	{ "w_pawn_b2", "w_pawn_b2" },
	{ "w_pawn_c2", "w_pawn_c2" },
	{ "w_pawn_d2", "w_pawn_d2" },
	{ "w_pawn_e2", "w_pawn_e2" },
	{ "w_pawn_f2", "w_pawn_f2" },
	{ "w_pawn_g2", "w_pawn_g2" },
	{ "w_pawn_h2", "w_pawn_h2" },

	// Белые фигуры! "w_" флаг что они белые "rook" - имя фигуры, "a1" адресс начальной точки спавна на шахматной доске
	{ "w_rook_a1",   "w_rook_a1" },
	{ "w_knight_b1", "w_knight_b1" },
	{ "w_bishop_c1", "w_bishop_c1" },
	{ "w_queen_d1",  "w_queen_d1" },
	{ "w_king_e1",   "w_king_e1" },
	{ "w_bishop_f1", "w_bishop_f1" },
	{ "w_knight_g1", "w_knight_g1" },
	{ "w_rook_h1",   "w_rook_h1" },

	// Черные пешки
	{ "b_pawn_a7", "b_pawn_a7" },
	{ "b_pawn_b7", "b_pawn_b7" },
	{ "b_pawn_c7", "b_pawn_c7" },
	{ "b_pawn_d7", "b_pawn_d7" },
	{ "b_pawn_e7", "b_pawn_e7" },
	{ "b_pawn_f7", "b_pawn_f7" },
	{ "b_pawn_g7", "b_pawn_g7" },
	{ "b_pawn_h7", "b_pawn_h7" },

	// Черные фигуры
	{ "b_rook_a8",   "b_rook_a8" },
	{ "b_knight_b8", "b_knight_b8" },
	{ "b_bishop_c8", "b_bishop_c8" },
	{ "b_queen_d8",  "b_queen_d8" },
	{ "b_king_e8",   "b_king_e8" },
	{ "b_bishop_f8", "b_bishop_f8" },
	{ "b_knight_g8", "b_knight_g8" },
	{ "b_rook_h8",   "b_rook_h8" }

}

// Команды: название, ось (0 = X, 1 = Y, 2 = Z), направление
new const g_szCommands[][] = { "Move Forward", "Move Back", "Move Left", "Move Right", "Move Up", "Move Down" }
new const g_iAxis[] = { 0, 0, 1, 1, 2, 2 }
new const Float:g_flSign[] = { -1.0, 1.0, -1.0, 1.0, 1.0, -1.0 }

/* ================= ЗАГОТОВЛЕННЫЕ ПАРТИИ ================= */

#if CHESS_SCRIPTED

// Ход записывается как <откуда><куда>: "e2e4" - фигура с клетки e2 идёт на e4. Белые ходят первыми, дальше по очереди.
// Рокировку и превращение пешки плагин не умеет, в партиях их быть не должно.
// Каждый ход проверяется на легальность при игре. Если ход невозможен, партия останавливается с сообщением в чат.
// Как добавить партию: нужно сделать ещё один массив g_szGame2 по образцу ниже, добавьте для него "case 1:" в GetScriptMove
// и увеличить GAMES_COUNT.
#define GAMES_COUNT	6

// Партия 1: 52 пары ходов (активный дебют, размены и эндшпиль)
// Партия 1: все фигуры съедают друг друга, в конце остаются только два короля (30 взятий за 49 ходов)
new const g_szGame1[][] =
{
	"e2e4", "d7d5", // 1. e4 d5
	"e4d5", "d8d5", // 2. exd5 Qxd5
	"b1a3", "d5d2", // 3. Na3 Qxd2+
	"e1d2", "b7b5", // 4. Kxd2 b5
	"a3b5", "c7c5", // 5. Nxb5 c5
	"b5a7", "a8a7", // 6. Nxa7 Rxa7
	"f1d3", "a7a2", // 7. Bd3 Rxa2
	"d3h7", "a2b2", // 8. Bxh7 Rxb2
	"c1b2", "h8h7", // 9. Bxb2 Rxh7
	"b2g7", "h7h2", // 10. Bxg7 Rxh2
	"g7f8", "h2h1", // 11. Bxf8 Rxh1
	"f8e7", "g8e7", // 12. Bxe7 Nxe7
	"a1a2", "h1g1", // 13. Ra2 Rxg1
	"d1g1", "e7f5", // 14. Qxg1 Nf5
	"a2a7", "c8e6", // 15. Ra7 Be6
	"a7f7", "e6f7", // 16. Rxf7 Bxf7
	"f2f3", "f7h5", // 17. f3 Bh5
	"g1c5", "h5f3", // 18. Qxc5 Bxf3
	"c5f5", "f3g2", // 19. Qxf5 Bxg2
	"f5c8", "e8f7", // 20. Qc8+ Kf7
	"c8b8", "g2h1", // 21. Qxb8 Bh1
	"b8e8", "f7e8", // 22. Qe8+ Kxe8
	"d2e1", "h1e4", // 23. Ke1 Be4
	"e1d2", "e4c2", // 24. Kd2 Bxc2
	"d2c2"  // 25. Kxc2
}

// Партия 2: Французская защита. Белые ставят мат на 67-м ходу (133 полухода, 20 взятий)
new const g_szGame2[][] =
{
	"e2e4", "e7e6", // 1. e4 e6
	"d2d4", "d7d5", // 2. d4 d5
	"b1c3", "f8b4", // 3. Nc3 Bb4
	"e4e5", "c7c5", // 4. e5 c5
	"a2a3", "b4c3", // 5. a3 Bxc3+
	"b2c3", "g8e7", // 6. bxc3 Ne7
	"g1f3", "b8c6", // 7. Nf3 Nbc6
	"c1g5", "c5c4", // 8. Bg5 c4
	"h2h3", "a8b8", // 9. h3 Rb8
	"g5f4", "d8c7", // 10. Bf4 Qc7
	"e1e2", "f7f6", // 11. Ke2 f6
	"f4h2", "f6f5", // 12. Bh2 f5
	"h2g3", "c7a5", // 13. Bg3 Qa5
	"d1e1", "h8f8", // 14. Qe1 Rf8
	"g3f4", "c8d7", // 15. Bf4 Bd7
	"e1d2", "e7g6", // 16. Qd2 Ng6
	"e2e3", "g6f4", // 17. Ke3 Nxf4
	"e3f4", "e8f7", // 18. Kxf4 Kf7
	"f1e2", "a5a4", // 19. Be2 Qa4
	"f4g3", "h7h6", // 20. Kg3 h6
	"g3h2", "d7e8", // 21. Kh2 Be8
	"h1b1", "e8d7", // 22. Rhb1 Bd7
	"h2g1", "f7g8", // 23. Kg1 Kg8
	"f3h4", "g8h7", // 24. Nh4 Kh7
	"a1a2", "f5f4", // 25. Ra2 f4
	"e2d1", "a4a5", // 26. Bd1 Qa5
	"d1h5", "c6e7", // 27. Bh5 Ne7
	"h4f3", "a5c7", // 28. Nf3 Qc7
	"h5g4", "f8f7", // 29. Bg4 Rf7
	"a3a4", "h7h8", // 30. a4 Kh8
	"a4a5", "f7f8", // 31. a5 Rff8
	"f3h4", "b8c8", // 32. Nh4 Rbc8
	"d2d1", "c8a8", // 33. Qd1 Ra8
	"d1e2", "g7g6", // 34. Qe2 g6
	"a2b2", "f8b8", // 35. Rab2 Rfb8
	"e2d2", "g6g5", // 36. Qd2 g5
	"h4f3", "b7b5", // 37. Nf3 b5
	"a5a6", "h8h7", // 38. a6 Kh7
	"h3h4", "b8g8", // 39. h4 Rg8
	"h4g5", "h6g5", // 40. hxg5 hxg5
	"g2g3", "c7b6", // 41. g3 Qb6
	"g1g2", "g8g6", // 42. Kg2 Rg6
	"g3f4", "g5f4", // 43. gxf4 gxf4
	"d2f4", "h7g8", // 44. Qxf4 Kg8
	"b1h1", "e7f5", // 45. Rh1 Nf5
	"h1h5", "a8f8", // 46. Rh5 Rf8
	"h5g5", "f5e7", // 47. Rg5 Ne7
	"f4g3", "g6g5", // 48. Qg3 Rxg5
	"f3g5", "e7g6", // 49. Nxg5 Ng6
	"g3h2", "f8f4", // 50. Qh2 Rf4
	"h2h7", "g8f8", // 51. Qh7+ Kf8
	"g4h5", "g6e5", // 52. Bh5 Nxe5
	"h7h8", "f8e7", // 53. Qh8+ Ke7
	"h8e5", "f4f5", // 54. Qxe5 Rf5
	"e5g7", "e7d6", // 55. Qg7+ Kd6
	"h5g4", "f5g5", // 56. Bg4 Rxg5
	"g7g5", "b6a6", // 57. Qxg5 Qxa6
	"b2b1", "a6b7", // 58. Rb1 Qb7
	"b1e1", "d7c8", // 59. Re1 Bc8
	"g5e5", "d6e7", // 60. Qe5+ Ke7
	"e1h1", "b7d7", // 61. Rh1 Qd7
	"g4e6", "b5b4", // 62. Bxe6 b4
	"e6d7", "e7d7", // 63. Bxd7+ Kxd7
	"h1h7", "d7c6", // 64. Rh7+ Kc6
	"e5c7", "c6b5", // 65. Qc7+ Kb5
	"c7c5", "b5a4", // 66. Qc5+ Ka4
	"c5b4"  // 67. Qxb4#
}

// Партия 3: Сицилианская защита, вариант дракона. Чёрные ставят мат на 70-м ходу (140 полуходов, 27 взятий)
new const g_szGame3[][] =
{
	"e2e4", "c7c5", // 1. e4 c5
	"g1f3", "d7d6", // 2. Nf3 d6
	"d2d4", "c5d4", // 3. d4 cxd4
	"f3d4", "g8f6", // 4. Nxd4 Nf6
	"b1c3", "g7g6", // 5. Nc3 g6
	"c1e3", "f8g7", // 6. Be3 Bg7
	"h1g1", "c8d7", // 7. Rg1 Bd7
	"f1c4", "d8c7", // 8. Bc4 Qc7
	"c4b3", "e7e5", // 9. Bb3 e5
	"d4e2", "b8c6", // 10. Nde2 Nc6
	"a2a3", "h7h5", // 11. a3 h5
	"d1d2", "c6a5", // 12. Qd2 Na5
	"c3d5", "f6d5", // 13. Nd5 Nxd5
	"b3d5", "d7e6", // 14. Bxd5 Be6
	"d5e6", "f7e6", // 15. Bxe6 fxe6
	"b2b3", "a5c6", // 16. b3 Nc6
	"a1d1", "e8e7", // 17. Rd1 Ke7
	"g1h1", "h8d8", // 18. Rh1 Rhd8
	"d2c3", "e7f7", // 19. Qc3 Kf7
	"b3b4", "a8c8", // 20. b4 Rac8
	"e3g5", "c6e7", // 21. Bg5 Ne7
	"c3f3", "f7e8", // 22. Qf3+ Ke8
	"c2c3", "c7c4", // 23. c3 Qc4
	"f3e3", "e8f7", // 24. Qe3 Kf7
	"h2h4", "c8c7", // 25. h4 Rc7
	"f2f3", "b7b5", // 26. f3 b5
	"g5e7", "c7e7", // 27. Bxe7 Rxe7
	"g2g4", "d6d5", // 28. g4 d5
	"g4h5", "g6h5", // 29. gxh5 gxh5
	"e3g5", "c4a2", // 30. Qg5 Qa2
	"h1g1", "f7f8", // 31. Rg1 Kf8
	"g5e7", "f8e7", // 32. Qxe7+ Kxe7
	"g1g7", "e7f6", // 33. Rxg7+ Kf6
	"g7a7", "d8g8", // 34. Rxa7 Rg8
	"d1d2", "a2b1", // 35. Rd2 Qb1+
	"e1f2", "d5e4", // 36. Kf2 dxe4
	"d2d7", "b1h1", // 37. Rdd7 Qh1
	"d7f7", "f6g6", // 38. Rf7+ Kg6
	"f2e3", "e4f3", // 39. Ke3 exf3
	"f7f3", "g8d8", // 40. Rxf3 Rd8
	"f3g3", "g6f6", // 41. Rg3+ Kf6
	"a7g7", "h1b1", // 42. Rag7 Qb1
	"g7g5", "d8d3", // 43. R7g5 Rd3+
	"e3f2", "d3g3", // 44. Kf2 Rxg3
	"g5g3", "b1e4", // 45. Rxg3 Qe4
	"g3h3", "f6f7", // 46. Rh3 Kf7
	"f2e1", "e4g2", // 47. Ke1 Qg2
	"h3d3", "g2g4", // 48. Rd3 Qg4
	"d3e3", "g4h4", // 49. Re3 Qxh4+
	"e2g3", "e5e4", // 50. Ng3 e4
	"e1f2", "h4h2", // 51. Kf2 Qh2+
	"f2f1", "h2d2", // 52. Kf1 Qd2
	"e3e2", "d2c3", // 53. Re2 Qxc3
	"g3e4", "c3a3", // 54. Nxe4 Qxa3
	"f1g2", "a3d3", // 55. Kg2 Qd3
	"e4g5", "f7g6", // 56. Ng5+ Kg6
	"e2e5", "d3c2", // 57. Re5 Qc2+
	"g2g1", "c2b1", // 58. Kg1 Qb1+
	"g1f2", "b1b2", // 59. Kf2 Qb2+
	"e5e2", "b2d4", // 60. Re2 Qd4+
	"f2e1", "g6g5", // 61. Ke1 Kxg5
	"e2e6", "d4b4", // 62. Rxe6 Qxb4+
	"e1f1", "b4c4", // 63. Kf1 Qc4+
	"e6e2", "g5f4", // 64. Re2 Kf4
	"f1e1", "f4f3", // 65. Ke1 Kf3
	"e2f2", "f3e3", // 66. Rf2+ Ke3
	"f2f3", "e3f3", // 67. Rf3+ Kxf3
	"e1d2", "h5h4", // 68. Kd2 h4
	"d2d1", "f3e3", // 69. Kd1 Ke3
	"d1e1", "c4c1"  // 70. Ke1 Qc1#
}

// Партия 4: Славянская защита. Ничья: белые с большим перевесом зевают пат на 68-м ходу (135 полуходов, 25 взятий)
new const g_szGame4[][] =
{
	"d2d4", "d7d5", // 1. d4 d5
	"c2c4", "c7c6", // 2. c4 c6
	"g1f3", "g8f6", // 3. Nf3 Nf6
	"b1c3", "d5c4", // 4. Nc3 dxc4
	"a2a4", "c8f5", // 5. a4 Bf5
	"e2e3", "b8d7", // 6. e3 Nbd7
	"f1c4", "e7e6", // 7. Bxc4 e6
	"c4d3", "f8b4", // 8. Bd3 Bb4
	"d3f5", "e6f5", // 9. Bxf5 exf5
	"c1d2", "b4d6", // 10. Bd2 Bd6
	"a4a5", "f6e4", // 11. a5 Ne4
	"e1f1", "d7f6", // 12. Kf1 Ndf6
	"f1g1", "c6c5", // 13. Kg1 c5
	"c3b5", "c5d4", // 14. Nb5 cxd4
	"e3d4", "d8d7", // 15. exd4 Qd7
	"d1b3", "d6c5", // 16. Qb3 Bc5
	"d4c5", "e4c5", // 17. dxc5 Nxc5
	"b3b4", "a8c8", // 18. Qb4 Rc8
	"a1e1", "f6e4", // 19. Re1+ Nfe4
	"b5a7", "c8c7", // 20. Nxa7 Rc7
	"d2f4", "c5d3", // 21. Bf4 Nd3
	"e1e4", "f5e4", // 22. Rxe4+ fxe4
	"b4e4", "e8d8", // 23. Qxe4+ Kd8
	"f4c7", "d8c7", // 24. Bxc7+ Kxc7
	"f3d4", "h8e8", // 25. Nd4 Re8
	"a7b5", "c7b8", // 26. Nab5+ Kb8
	"e4d3", "e8e1", // 27. Qxd3 Re1+
	"d3f1", "e1f1", // 28. Qf1 Rxf1+
	"g1f1", "d7c8", // 29. Kxf1 Qc8
	"g2g3", "c8c5", // 30. g3 Qc5
	"f1g1", "c5e7", // 31. Kg1 Qe7
	"g1g2", "e7b4", // 32. Kg2 Qb4
	"h1a1", "b4b2", // 33. Ra1 Qxb2
	"a1e1", "b8c8", // 34. Re1 Kc8
	"e1e7", "b2a2", // 35. Re7 Qa2
	"e7f7", "a2d5", // 36. Rxf7 Qd5+
	"g2f1", "g7g5", // 37. Kf1 g5
	"f1e2", "c8d8", // 38. Ke2 Kd8
	"f7f5", "d5e4", // 39. Rf5 Qe4+
	"e2d2", "e4g2", // 40. Kd2 Qg2
	"f5f7", "h7h6", // 41. Rf7 h6
	"d2e3", "g2d5", // 42. Ke3 Qd5
	"f7h7", "d5e5", // 43. Rh7 Qe5+
	"e3d3", "e5e1", // 44. Kd3 Qe1
	"h7b7", "e1d1", // 45. Rxb7 Qd1+
	"d3e4", "d1h1", // 46. Ke4 Qh1+
	"f2f3", "h1e1", // 47. f3 Qe1+
	"e4f5", "e1d2", // 48. Kf5 Qd2
	"d4c6", "d8e8", // 49. Nc6+ Ke8
	"f5f6", "d2d5", // 50. Kf6 Qd5
	"b7b8", "e8d7", // 51. Rb8+ Kd7
	"c6e5", "d5e5", // 52. Ne5+ Qxe5+
	"f6e5", "d7c6", // 53. Kxe5 Kc6
	"b8b6", "c6c5", // 54. Rb6+ Kc5
	"b5c3", "c5c4", // 55. Nc3 Kc4
	"c3e4", "h6h5", // 56. Ne4 h5
	"e4g5", "c4c3", // 57. Nxg5 Kc3
	"g5e4", "c3d3", // 58. Ne4+ Kd3
	"b6b5", "d3c4", // 59. Rb5 Kc4
	"b5c5", "c4d3", // 60. Rc5+ Kd3
	"c5d5", "d3e3", // 61. Rd5+ Ke3
	"f3f4", "e3f3", // 62. f4 Kf3
	"f4f5", "f3g2", // 63. f5 Kg2
	"e5f4", "g2h2", // 64. Kf4 Kxh2
	"f4f3", "h2h1", // 65. Kf3 Kh1
	"d5d1", "h1h2", // 66. Rd1+ Kh2
	"e4f2", "h5h4", // 67. Nf2 h4
	"g3h4"  // 68. gxh4
}

// Партия 5: Защита Каро-Канн. Ничья: чёрные дают вечный шах, троекратное повторение на 66-м ходу (132 полухода, 25 взятий)
new const g_szGame5[][] =
{
	"e2e4", "c7c6", // 1. e4 c6
	"d2d4", "d7d5", // 2. d4 d5
	"e4e5", "c8f5", // 3. e5 Bf5
	"b1c3", "e7e6", // 4. Nc3 e6
	"g2g4", "f5g6", // 5. g4 Bg6
	"g1e2", "g8e7", // 6. Nge2 Ne7
	"e2f4", "b8a6", // 7. Nf4 Na6
	"h1g1", "h7h6", // 8. Rg1 h6
	"f1a6", "b7a6", // 9. Bxa6 bxa6
	"a2a4", "a6a5", // 10. a4 a5
	"g1f1", "d8b6", // 11. Rf1 Qb6
	"a1a3", "h8h7", // 12. Ra3 Rh7
	"a3b3", "b6c7", // 13. Rb3 Qc7
	"f1h1", "e8d8", // 14. Rh1 Kd8
	"c1e3", "a8c8", // 15. Be3 Rc8
	"d1e2", "d8e8", // 16. Qe2 Ke8
	"h1g1", "h7h8", // 17. Rg1 Rh8
	"e1d2", "g6h7", // 18. Kd2 Bh7
	"d2c1", "c8d8", // 19. Kc1 Rd8
	"e2a6", "d8d7", // 20. Qa6 Rd7
	"f4d3", "e7g6", // 21. Nd3 Ng6
	"c1b1", "f7f6", // 22. Kb1 f6
	"e5f6", "f8e7", // 23. exf6 Be7
	"g1e1", "e8f7", // 24. Re1 Kf7
	"e3c1", "e7f6", // 25. Bc1 Bxf6
	"d3c5", "d7e7", // 26. Nc5 Re7
	"c1e3", "c7h2", // 27. Be3 Qxh2
	"b3b7", "h2g2", // 28. Rb7 Qg2
	"c5d7", "g2g4", // 29. Nd7 Qxg4
	"a6a7", "g4f5", // 30. Qxa7 Qf5
	"e1h1", "h6h5", // 31. Rh1 h5
	"b7c7", "e6e5", // 32. Rc7 e5
	"d7f6", "g7f6", // 33. Nxf6 gxf6
	"a7a5", "e7c7", // 34. Qxa5 Rxc7
	"a5c7", "g6e7", // 35. Qxc7+ Ne7
	"b1a1", "f5f3", // 36. Ka1 Qf3
	"h1e1", "h7c2", // 37. Re1 Bxc2
	"d4e5", "f6e5", // 38. dxe5 fxe5
	"e3g5", "h8e8", // 39. Bg5 Re8
	"e1e5", "f3f2", // 40. Rxe5 Qxf2
	"e5e7", "e8e7", // 41. Rxe7+ Rxe7
	"c7e7", "f7g6", // 42. Qxe7+ Kg6
	"g5c1", "f2f1", // 43. Bc1 Qf1
	"e7g5", "g6f7", // 44. Qg5+ Kf7
	"g5h5", "c2g6", // 45. Qxh5+ Bg6
	"h5d1", "f1f2", // 46. Qd1 Qf2
	"c1g5", "d5d4", // 47. Bg5 d4
	"c3e2", "f2g2", // 48. Ne2 Qg2
	"d1b3", "f7g7", // 49. Qb3+ Kg7
	"e2f4", "g2g1", // 50. Nf4 Qg1+
	"a1a2", "g6f7", // 51. Ka2 Bf7
	"f4e6", "f7e6", // 52. Ne6+ Bxe6
	"b3e6", "g1g5", // 53. Qxe6 Qxg5
	"e6d7", "g7g8", // 54. Qd7+ Kg8
	"d7c6", "g5f5", // 55. Qxc6 Qf5
	"a2a3", "f5d3", // 56. Ka3 Qd3+
	"b2b3", "g8g7", // 57. b3 Kg7
	"c6g2", "g7f6", // 58. Qg2+ Kf6
	"g2g4", "f6e5", // 59. Qg4 Ke5
	"g4g7", "e5d6", // 60. Qg7+ Kd6
	"g7b7", "d3c3", // 61. Qb7 Qc3
	"b7h1", "c3c5", // 62. Qh1 Qc5+
	"a3a2", "c5c2", // 63. Ka2 Qc2+
	"a2a3", "c2c5", // 64. Ka3 Qc5+
	"a3a2", "c5c2", // 65. Ka2 Qc2+
	"a2a3", "c2c5"  // 66. Ka3 Qc5+
}

// Партия 6: Староиндийская защита. Чёрные ставят мат двумя ладьями на 67-м ходу, на доске ещё 14 фигур (134 полухода, 18 взятий)
new const g_szGame6[][] =
{
	"d2d4", "g8f6", // 1. d4 Nf6
	"c2c4", "g7g6", // 2. c4 g6
	"b1c3", "f8g7", // 3. Nc3 Bg7
	"e2e4", "d7d6", // 4. e4 d6
	"f2f4", "c7c5", // 5. f4 c5
	"d4d5", "e7e6", // 6. d5 e6
	"g1f3", "b8d7", // 7. Nf3 Nbd7
	"h2h4", "a8b8", // 8. h4 Rb8
	"d1a4", "a7a5", // 9. Qa4 a5
	"f1d3", "d8b6", // 10. Bd3 Qb6
	"e1f2", "e6e5", // 11. Kf2 e5
	"a4b5", "e8f8", // 12. Qb5 Kf8
	"f2g1", "f6g4", // 13. Kg1 Ng4
	"h4h5", "g6h5", // 14. h5 gxh5
	"b5b3", "h8g8", // 15. Qb3 Rg8
	"h1h5", "b6b3", // 16. Rxh5 Qxb3
	"a2b3", "d7f6", // 17. axb3 Ndf6
	"h5h1", "b7b6", // 18. Rh1 b6
	"f4f5", "c8b7", // 19. f5 Bb7
	"c3e2", "g8h8", // 20. Ne2 Rh8
	"c1d2", "f8g8", // 21. Bd2 Kg8
	"e2c3", "b8e8", // 22. Nc3 Re8
	"c3b5", "e8d8", // 23. Nb5 Rd8
	"d2g5", "h7h5", // 24. Bg5 h5
	"a1e1", "b7c8", // 25. Re1 Bc8
	"b5a7", "c8d7", // 26. Na7 Bd7
	"e1a1", "d8f8", // 27. Ra1 Rf8
	"g5d2", "g7h6", // 28. Bd2 Bh6
	"d2h6", "h8h6", // 29. Bxh6 Rxh6
	"h1h3", "g8h8", // 30. Rh3 Kh8
	"a7c6", "d7c6", // 31. Nc6 Bxc6
	"d5c6", "f8c8", // 32. dxc6 Rc8
	"a1a4", "h8g7", // 33. Ra4 Kg7
	"a4a2", "c8c6", // 34. Ra2 Rxc6
	"f3h4", "c6c8", // 35. Nh4 Rc8
	"a2a1", "c8b8", // 36. Ra1 Rb8
	"a1a3", "b8h8", // 37. Ra3 Rbh8
	"a3a2", "h8f8", // 38. Ra2 Rf8
	"h3h1", "f8a8", // 39. Rh1 Ra8
	"h1h3", "h6h8", // 40. Rh3 Rhh8
	"a2a4", "g7h7", // 41. Ra4 Kh7
	"h3g3", "a8d8", // 42. Rg3 Rad8
	"a4a2", "d8g8", // 43. Ra2 Rdg8
	"a2a1", "g8c8", // 44. Ra1 Rc8
	"a1c1", "c8a8", // 45. Rc1 Ra8
	"h4f3", "h8g8", // 46. Nf3 Rhg8
	"c1e1", "h7h8", // 47. Re1 Kh8
	"e1c1", "a5a4", // 48. Rc1 a4
	"b3a4", "a8a4", // 49. bxa4 Rxa4
	"c1d1", "a4a2", // 50. Rd1 Ra2
	"d1b1", "g8d8", // 51. Rb1 Rd8
	"d3c2", "a2a7", // 52. Bc2 Ra7
	"g3h3", "d8a8", // 53. Rh3 Rda8
	"b1e1", "h8g8", // 54. Re1 Kg8
	"c2b1", "a7a4", // 55. Bb1 Ra4
	"b1d3", "g8f8", // 56. Bd3 Kf8
	"h3h1", "a4b4", // 57. Rh1 Rb4
	"e1b1", "a8a2", // 58. Rb1 Ra2
	"f3d2", "b4b2", // 59. Nd2 Rbxb2
	"d3f1", "b2d2", // 60. Bf1 Rxd2
	"b1b6", "a2a1", // 61. Rxb6 Ra1
	"h1h4", "d2f2", // 62. Rh4 Rf2
	"h4g4", "f6g4", // 63. Rxg4 Nxg4
	"b6b8", "f8e7", // 64. Rb8+ Ke7
	"b8b7", "e7f6", // 65. Rb7+ Kf6
	"b7b1", "a1b1", // 66. Rb1 Rxb1
	"g1h1", "f2f1"  // 67. Kh1 Rfxf1#
}

// Ход номер iPly (с нуля) выбранной партии. Пустая строка - ходы кончились
GetScriptMove(iGame, iPly, szMove[], iLen)
{
	szMove[0] = 0

	switch (iGame)
	{
		case 0:
		{
			if (iPly < sizeof g_szGame1)
				copy(szMove, iLen, g_szGame1[iPly])
		}

	case 1:
		{
			if (iPly < sizeof g_szGame2)
				copy(szMove, iLen, g_szGame2[iPly])
		}

	case 2:
		{
			if (iPly < sizeof g_szGame3)
				copy(szMove, iLen, g_szGame3[iPly])
		}

	case 3:
		{
			if (iPly < sizeof g_szGame4)
				copy(szMove, iLen, g_szGame4[iPly])
		}

	case 4:
		{
			if (iPly < sizeof g_szGame5)
				copy(szMove, iLen, g_szGame5[iPly])
		}

	case 5:
		{
			if (iPly < sizeof g_szGame6)
				copy(szMove, iLen, g_szGame6[iPly])
		}
	}
}

#endif

/* ================= ШАХМАТЫ: КОНСТАНТЫ ================= */

#define SIDE_WHITE		0
#define SIDE_BLACK		1

#define PIECE_PAWN		1
#define PIECE_KNIGHT		2
#define PIECE_BISHOP		3
#define PIECE_ROOK		4
#define PIECE_QUEEN		5
#define PIECE_KING		6

#define MV_NORMAL		0
#define MV_CAPTURE		1
#define MV_EP			2	// взятие на проходе
#define MV_DOUBLE		3	// ход пешки на две клетки

#define MAX_LEGAL		256	// больше легальных ходов в шахматах не бывает (максимум 218)
#define RENDER_TRANS_TEXTURE	2
#define EFFECT_NODRAW		128

#define TASK_CHESS_NEXT		7101
#define TASK_CHESS_FADE		7102
#define TASK_CHESS_RETRY	7103

// Код фигуры на доске: тип (1..6), у чёрных плюс 6. 0 - пустая клетка
#define MakeCode(%1,%2)		((%1) + (%2) * 6)
#define SideOf(%1)		(((%1) > 6) ? SIDE_BLACK : SIDE_WHITE)
#define TypeOf(%1)		(((%1) > 6) ? ((%1) - 6) : (%1))

// Направления: чётные - по прямой (ладья), нечётные - по диагонали (слон)
new const g_iDF[8] = { 1, 1, 0, -1, -1, -1, 0, 1 }
new const g_iDR[8] = { 0, 1, 1, 1, 0, -1, -1, -1 }

// Ходы коня
new const g_iNF[8] = { 1, 2, 2, 1, -1, -2, -2, -1 }
new const g_iNR[8] = { 2, 1, -1, -2, -2, -1, 1, 2 }

#if CHESS_SHOW_MOVES
new const g_szPieceName[][] = { "", "пешка", "конь", "слон", "ладья", "ферзь", "король" }
new const g_szSideName[][] = { "Белые", "Чёрные" }
new const g_szTakeMark[][] = { "", " (взятие)" }
#endif

/* ================= СОСТОЯНИЕ ================= */

new g_iEnt[sizeof g_szCubes]		// entity куба (0 = не найден)
new bool:g_bMoving[sizeof g_szCubes]
new Float:g_flTarget[sizeof g_szCubes][3]	// куда едет куб


// Шахматные данные кубов
new g_iPType[sizeof g_szCubes]		// тип фигуры (0 = куб не шахматная фигура)
new g_iPColor[sizeof g_szCubes]		// SIDE_WHITE / SIDE_BLACK
new g_iPSquare[sizeof g_szCubes]	// стартовая клетка 0..63 (a1 = 0, h1 = 7, a8 = 56)
new Float:g_flBotZ[sizeof g_szCubes]	// нижняя точка фигуры
new Float:g_flTopZ[sizeof g_szCubes]	// верхняя точка фигуры
new bool:g_bGone[sizeof g_szCubes]	// фигуру съели

// Доска
new g_iBoard[64]			// код фигуры на клетке (0 = пусто)
new g_iSquareCube[64]			// индекс куба на клетке (-1 = пусто)
new g_iEnPassant = -1			// клетка, на которую можно взять на проходе (-1 = нет)
new g_iSide				// чей ход
new g_iPly				// сколько ходов сыграно
new g_iQuiet				// ходов подряд без взятий и ходов пешками
new bool:g_bGame			// партия идёт
#if CHESS_SCRIPTED
new g_iGame				// какая заготовленная партия играется (0..GAMES_COUNT-1)
#endif

// Как доска лежит в мире (определяется автоматически по положению фигур)
new g_iFileAxis, g_iRankAxis
new Float:g_flFileSign, Float:g_flRankSign

// Список легальных ходов текущей позиции
new g_iMvFrom[MAX_LEGAL], g_iMvTo[MAX_LEGAL], g_iMvFlag[MAX_LEGAL], g_iMoveCnt

// Анимация текущего хода
new g_iMoveCube = -1			// какой куб сейчас едет (-1 = никакой)
new Float:g_flWay[3][3]			// точки пути (origin)
new Float:g_flWaySpeed[3]		// скорость на каждом отрезке
new g_iWayCnt, g_iWayCur
new g_iFadeCube, g_iFadeAlpha

new Float:g_flStartedPos[sizeof g_szCubes][3] // стартовые координаты фигуры на карте


public plugin_init()
{

	register_plugin("de_chess", "1.6", "OVERLORD")

	// Проверка какая сейчас карта! Если не de_chess плагин дальше не идет
	new szMap[64];
	get_mapname(szMap, charsmax(szMap));

	if (!equali(szMap, "de_chess"))
	{
		return; // На других картах дальше не идем
	}

	register_event("HLTV", "event_new_round", "a", "1=0", "2=0") // Отлавливаем начало нового раунда

	register_clcmd("say", "CmdSay")
	register_clcmd("say_team", "CmdSay")

	RegisterHam(Ham_Think, "func_wall", "OnCubeThink")
	RegisterHam(Ham_Blocked, "func_wall", "OnCubeBlocked")

	for (new i = 0; i < sizeof g_szCubes; i++)
		FindCube(i)

	// 	Запоминаем изначальные координаты старта фигур
	for (new i = 0; i < sizeof g_szCubes; i++)
	{
		if (g_iEnt[i] && pev_valid(g_iEnt[i]))
		{
			pev(g_iEnt[i], pev_origin, g_flStartedPos[i])
		}
	}

	if (CHESS_AUTOPLAY && SetupChess())
		set_task(CHESS_START_DELAY, "TaskStartGame")
}

// Функция сброса и старта новой партии
public event_new_round()
{
	// 1. Останавливаем старые таймеры, партии и ретрая, чтобы старые ходы не доигрывалисьв новом раунде
	remove_task(TASK_CHESS_NEXT)
	remove_task(TASK_CHESS_FADE)
	remove_task(TASK_CHESS_RETRY)


	// 2 Ставим партию на паузу до конца 10-секундной задержки
	g_bGame = false 
	g_iMoveCube = -1
	

	// 3. Возрощяем каждуюфигуру на стартовое место  и делаем видимой
	for (new i = 0; i < sizeof g_szCubes; i++)
	{
		g_bMoving[i] = false
		g_bGone[i] = false 

		if (!g_iEnt[i] || !pev_valid(g_iEnt[i]))
			continue 
		// Убираем флаг невидимости (на 164 строке задан EFFECT_NODRAW = 128)
		new effects = pev(g_iEnt[i], pev_effects)

		if (effects & EFFECT_NODRAW)
			set_pev(g_iEnt[i], pev_effects, effects & ~EFFECT_NODRAW)

		// Возрощяем нормальную видимость после затухания/прозрачности
		set_pev(g_iEnt[i], pev_rendermode, kRenderNormal)
		set_pev(g_iEnt[i], pev_renderamt, 255.0)

		// Возрощяем солидность, гасим скорость и ставим на стартовые координаты
		set_pev(g_iEnt[i], pev_solid, SOLID_BSP)
		set_pev(g_iEnt[i], pev_velocity, Float:{0.0, 0.0, 0.0})
		engfunc(EngFunc_SetOrigin, g_iEnt[i], g_flStartedPos[i])
	}

	// 4. Заново раскладываем логическую доску и запускаем партию через CHESS_START_DELAY (10.0 сек)
	if (SetupChess())
	{
		#if CHESS_AUTOPLAY
			set_task(CHESS_START_DELAY, "TaskStartGame")
		#endif
	}
}


FindCube(i)
{
	new ent = -1, szClass[16]

	while ((ent = engfunc(EngFunc_FindEntityByString, ent, "targetname", g_szCubes[i][1])) > 0)
	{
		pev(ent, pev_classname, szClass, charsmax(szClass))

		if (equal(szClass, "func_wall"))
		{
			g_iEnt[i] = ent
			set_pev(ent, pev_movetype, MOVETYPE_PUSH)	// движок сам толкает игроков
			set_pev(ent, pev_solid, SOLID_BSP)
			return
		}
	}
}

GetCubeIndex(ent)
{
	for (new i = 0; i < sizeof g_szCubes; i++)
	{
		if (g_iEnt[i] == ent)
			return i
	}
	return -1
}

// Реальные границы куба (движок расширяет mins/maxs на 1 юнит)
GetBox(ent, Float:flMin[3], Float:flMax[3])
{
	new Float:flOrigin[3]
	pev(ent, pev_origin, flOrigin)
	pev(ent, pev_mins, flMin)
	pev(ent, pev_maxs, flMax)

	for (new k = 0; k < 3; k++)
	{
		flMin[k] += flOrigin[k] + 1.0
		flMax[k] += flOrigin[k] - 1.0
	}
}

/* ================= ПРОВЕРКА ПРЕПЯТСТВИЙ ================= */

// Сколько можно проехать до стены или другого brush-объекта.
// Пускаем сетку лучей от передней грани. Игроки лучами игнорируются.
Float:TraceFree(ent, const Float:flMin[3], const Float:flMax[3], axis, Float:flSign, Float:flDist)
{
	new a = (axis + 1) % 3	// две оси передней грани
	new b = (axis + 2) % 3
	new na = max(floatround((flMax[a] - flMin[a]) / RAY_STEP, floatround_ceil), 1)
	new nb = max(floatround((flMax[b] - flMin[b]) / RAY_STEP, floatround_ceil), 1)

	new Float:flStart[3], Float:flEnd[3], Float:flFraction
	new tr = create_tr2()

	for (new i = 0; i <= na; i++)
	{
		for (new j = 0; j <= nb; j++)
		{
			flStart[a] = flMin[a] + RAY_INSET + (flMax[a] - flMin[a] - RAY_INSET * 2.0) * float(i) / float(na)
			flStart[b] = flMin[b] + RAY_INSET + (flMax[b] - flMin[b] - RAY_INSET * 2.0) * float(j) / float(nb)

			if (flSign > 0.0)
				flStart[axis] = flMax[axis] - RAY_INSET
			else
				flStart[axis] = flMin[axis] + RAY_INSET

			flEnd = flStart
			flEnd[axis] += flSign * (flDist + RAY_INSET)

			engfunc(EngFunc_TraceLine, flStart, flEnd, IGNORE_MONSTERS, ent, tr)

			if (get_tr2(tr, TR_StartSolid))
			{
				flDist = 0.0
			}
			else
			{
				get_tr2(tr, TR_flFraction, flFraction)

				if (flFraction < 1.0)
					flDist = flFraction * (flDist + RAY_INSET) - RAY_INSET
			}
		}
	}

	free_tr2(tr)	// обязательно, иначе утечка памяти
	return flDist
}

// Точная проверка против кубов из списка, в том числе движущихся
Float:CubesFree(idx, const Float:flMin[3], const Float:flMax[3], axis, Float:flSign, Float:flDist)
{
	new a = (axis + 1) % 3
	new b = (axis + 2) % 3
	new Float:flOMin[3], Float:flOMax[3], Float:flOrigin[3], Float:flDelta, Float:flGap

	for (new i = 0; i < sizeof g_szCubes; i++)
	{
		if (i == idx || !g_iEnt[i] || g_bGone[i] || !pev_valid(g_iEnt[i]))
			continue

		GetBox(g_iEnt[i], flOMin, flOMax)

		// Движущийся куб занимает весь свой оставшийся путь
		if (g_bMoving[i])
		{
			pev(g_iEnt[i], pev_origin, flOrigin)

			for (new k = 0; k < 3; k++)
			{
				flDelta = g_flTarget[i][k] - flOrigin[k]

				if (flDelta > 0.0)
					flOMax[k] += flDelta
				else
					flOMin[k] += flDelta
			}
		}

		// Не на пути (касание боками не считается)
		if (flMin[a] >= flOMax[a] - 0.5 || flMax[a] <= flOMin[a] + 0.5)
			continue

		if (flMin[b] >= flOMax[b] - 0.5 || flMax[b] <= flOMin[b] + 0.5)
			continue

		if (flSign > 0.0)
			flGap = flOMin[axis] - flMax[axis]
		else
			flGap = flMin[axis] - flOMax[axis]

		// flGap <= -1.0 значит куб позади нас
		if (flGap > -1.0 && flGap < flDist)
			flDist = flGap
	}
	return flDist
}

/* ================= ДВИЖЕНИЕ (РУЧНОЕ) ================= */

MoveCube(id, i, axis, Float:flSign)
{
	new ent = g_iEnt[i]

	if (!ent || !pev_valid(ent))
	{
		client_print(id, print_chat, "[Cube] %s не найден на карте.", g_szCubes[i][0])
		return
	}

	if (g_bGone[i])
	{
		client_print(id, print_chat, "[Cube] %s уже снята с доски.", g_szCubes[i][0])
		return
	}

	if (g_bMoving[i])
	{
		client_print(id, print_chat, "[Cube] %s уже двигается.", g_szCubes[i][0])
		return
	}

	new Float:flMin[3], Float:flMax[3]
	GetBox(ent, flMin, flMax)

	new Float:flDist = TraceFree(ent, flMin, flMax, axis, flSign, MOVE_DIST)
	flDist = CubesFree(i, flMin, flMax, axis, flSign, flDist)

	if (flDist < 1.0)
	{
		client_print(id, print_chat, "[Cube] %s: путь перекрыт.", g_szCubes[i][0])
		return
	}

	pev(ent, pev_origin, g_flTarget[i])
	g_flTarget[i][axis] += flSign * flDist

	new Float:flVelocity[3]
	flVelocity[axis] = flSign * MOVE_SPEED
	set_pev(ent, pev_velocity, flVelocity)

	// func_wall движется только пока ltime < nextthink
	new Float:flTime
	pev(ent, pev_ltime, flTime)
	set_pev(ent, pev_nextthink, flTime + flDist / MOVE_SPEED)

	g_bMoving[i] = true
}

StopCube(i)
{
	set_pev(g_iEnt[i], pev_velocity, Float:{0.0, 0.0, 0.0})
	set_pev(g_iEnt[i], pev_nextthink, 0.0)
	g_bMoving[i] = false
}

// Куб доехал до цели
public OnCubeThink(ent)
{
	new i = GetCubeIndex(ent)

	if (i != -1 && g_bMoving[i])
	{
		StopCube(i)
		engfunc(EngFunc_SetOrigin, ent, g_flTarget[i])

		// Если это фигура из партии - переходим к следующей точке пути
		if (i == g_iMoveCube)
			GameWaypointReached()
	}
}


// Игрока некуда толкать (зажат) - останавливаемся, чтобы не раздавить
public OnCubeBlocked(ent)
{
	new i = GetCubeIndex(ent)

	if (i != -1 && g_bMoving[i])
	{
		if (g_iPType[i] == PIECE_KNIGHT)
		{
			CrushPlayersWithKnight(i)
		}

		StopCube(i)

		// Фигура из партии не бросает ход, а через полсекунды пробует ещё раз
		if (i == g_iMoveCube)
			set_task(0.5, "TaskRetryMove", TASK_CHESS_RETRY)
	}
}

// Раздавливание игроков конем
CrushPlayersWithKnight(cube_idx)
{
	if (cube_idx < 0 || cube_idx >= sizeof g_szCubes)
		return 0

	// Раздавливает только конь
	if (g_iPType[cube_idx] != PIECE_KNIGHT)
		return 0

	new ent = g_iEnt[cube_idx]
	if (!ent || !pev_valid(ent))
		return 0
	new Float:flMin[3], Float:flMax[3]
	pev(ent, pev_absmin, flMin)
	pev(ent, pev_absmax,flMax)

	// Небольшой запас по сторонам и вверх, чтобы зацепить игрока на/под клеткой
	new Float:pad_xy = 24.0
	flMin[0] -= pad_xy
	flMin[1] -= pad_xy 
	flMax[0] += pad_xy 
	flMax[1] += pad_xy
	flMin[2] -= 16.0 
	flMax[2] += 16.0

	new Float:pl_pos[3]
	new crushed = 0
	new max_players = get_maxplayers()

	for (new id = 1; id <= max_players; id++)
	{
		if (!is_user_alive(id))
			continue

		pev(id, pev_origin, pl_pos)

		// У игрока origin - у ног, высота стоячего ~72 юнита
		new Float:pl_top_z = pl_pos[2] + 72.0

		if (pl_pos[0] >= flMin[0] && 
			pl_pos[0] <= flMax[0] && 
			pl_pos[1] >= flMin[1] && 
			pl_pos[1] <= flMax[1] && 
			pl_top_z >= flMin[2] &&
			pl_pos[2] <= flMax[2])
		{
			user_kill(id, 1)
			crushed++
		}
	}
	return crushed

}

/* ================= КОМАНДЫ ЧАТА ================= */

// Формат: <имя куба> <команда>, например: w_pawn_a2 Move Forward
public CmdSay(id)
{
	new szText[64]
	read_args(szText, charsmax(szText))
	remove_quotes(szText)
	trim(szText)

	for (new i = 0; i < sizeof g_szCubes; i++)
	{
		new iLen = strlen(g_szCubes[i][0])

		if (!equali(szText, g_szCubes[i][0], iLen) || szText[iLen] != ' ')
			continue

		for (new c = 0; c < sizeof g_szCommands; c++)
		{
			if (equali(szText[iLen + 1], g_szCommands[c]))
			{
				if (g_bGame)
					client_print(id, print_chat, "[Cube] Идёт шахматная партия, ручное управление отключено.")
				else if (access(id, CUBE_ACCESS))
					MoveCube(id, i, g_iAxis[c], g_flSign[c])
				else
					client_print(id, print_chat, "[Cube] Нет доступа.")

				return PLUGIN_HANDLED
			}
		}
	}
	return PLUGIN_CONTINUE
}

/* ================= ШАХМАТЫ: ПОДГОТОВКА ================= */

// Разбор имени "w_pawn_a2" -> цвет, тип фигуры, клетка (a1 = 0 ... h8 = 63)
bool:ParseChessName(const szName[], &iColor, &iType, &iSquare)
{
	new iLen = strlen(szName)
	new iWord

	if (iLen < 9 || szName[1] != '_')
		return false

	if (szName[0] == 'w')
		iColor = SIDE_WHITE
	else if (szName[0] == 'b')
		iColor = SIDE_BLACK
	else
		return false

	if (equal(szName[2], "pawn_", 5))
	{
		iType = PIECE_PAWN
		iWord = 5
	}
	else if (equal(szName[2], "knight_", 7))
	{
		iType = PIECE_KNIGHT
		iWord = 7
	}
	else if (equal(szName[2], "bishop_", 7))
	{
		iType = PIECE_BISHOP
		iWord = 7
	}
	else if (equal(szName[2], "rook_", 5))
	{
		iType = PIECE_ROOK
		iWord = 5
	}
	else if (equal(szName[2], "queen_", 6))
	{
		iType = PIECE_QUEEN
		iWord = 6
	}
	else if (equal(szName[2], "king_", 5))
	{
		iType = PIECE_KING
		iWord = 5
	}
	else
		return false

	// после типа должны идти ровно две буквы/цифры клетки
	if (iLen != 2 + iWord + 2)
		return false

	new iFile = szName[iLen - 2] - 'a'
	new iRank = szName[iLen - 1] - '1'

	if (iFile < 0 || iFile > 7 || iRank < 0 || iRank > 7)
		return false

	iSquare = iRank * 8 + iFile
	return true
}

// По двум фигурам определяет, вдоль какой оси мира (X или Y) и в какую сторону идёт линия от клетки A к клетке B
bool:CalcAxis(iSquareA, iSquareB, iCells, &iAxis, &Float:flSign)
{
	new a = g_iSquareCube[iSquareA]
	new b = g_iSquareCube[iSquareB]

	if (a < 0 || b < 0)
		return false

	new Float:flMinA[3], Float:flMaxA[3], Float:flMinB[3], Float:flMaxB[3]
	GetBox(g_iEnt[a], flMinA, flMaxA)
	GetBox(g_iEnt[b], flMinB, flMaxB)

	// разница центров фигур по X и Y
	new Float:flD[2]

	for (new k = 0; k < 2; k++)
		flD[k] = (flMinB[k] + flMaxB[k] - flMinA[k] - flMaxA[k]) * 0.5

	new iMajor = 1
	if (floatabs(flD[0]) >= floatabs(flD[1]))
		iMajor = 0

	new iMinor = 1 - iMajor

	// фигуры должны стоять в ряд вдоль одной из осей
	if (floatabs(flD[iMajor]) < CHESS_CELL * 3.0 || floatabs(flD[iMinor]) > CHESS_CELL * 0.5)
		return false

	new Float:flStep = floatabs(flD[iMajor]) / float(iCells)

	if (floatabs(flStep - CHESS_CELL) > 8.0)
		log_amx("[Chess] размер клетки на карте %.1f, а в настройках %.1f", flStep, CHESS_CELL)

	iAxis = iMajor

	if (flD[iMajor] > 0.0)
		flSign = 1.0
	else
		flSign = -1.0

	return true
}

FindKing(iSide)
{
	new iCode = MakeCode(PIECE_KING, iSide)

	for (new iSq = 0; iSq < 64; iSq++)
	{
		if (g_iBoard[iSq] == iCode)
			return iSq
	}
	return -1
}

// Расставляет фигуры на логической доске и определяет, как доска лежит в мире. 1 - всё готово, 0 - ошибка
SetupChess()
{
	new i, iSq
	new Float:flMin[3], Float:flMax[3]

	for (iSq = 0; iSq < 64; iSq++)
	{
		g_iBoard[iSq] = 0
		g_iSquareCube[iSq] = -1
	}

	for (i = 0; i < sizeof g_szCubes; i++)
	{
		g_iPType[i] = 0

		if (!g_iEnt[i] || !ParseChessName(g_szCubes[i][1], g_iPColor[i], g_iPType[i], g_iPSquare[i]))
		{
			g_iPType[i] = 0
			continue
		}

		iSq = g_iPSquare[i]

		if (g_iSquareCube[iSq] != -1)
		{
			log_amx("[Chess] две фигуры на одной клетке: %s", g_szCubes[i][1])
			g_iPType[i] = 0
			continue
		}

		g_iBoard[iSq] = MakeCode(g_iPType[i], g_iPColor[i])
		g_iSquareCube[iSq] = i

		GetBox(g_iEnt[i], flMin, flMax)
		g_flBotZ[i] = flMin[2]
		g_flTopZ[i] = flMax[2]
		g_bGone[i] = false
	}

	if (FindKing(SIDE_WHITE) == -1 || FindKing(SIDE_BLACK) == -1)
	{
		log_amx("[Chess] не найден король, партия отключена")
		return 0
	}

	// Линии a1-h1 и a2-h2 идут вдоль букв, линии a1-a8 и a2-a7 - вдоль цифр
	if (!CalcAxis(0, 7, 7, g_iFileAxis, g_flFileSign) && !CalcAxis(8, 15, 7, g_iFileAxis, g_flFileSign))
	{
		log_amx("[Chess] не удалось определить направление букв (a-h), партия отключена")
		return 0
	}

	if (!CalcAxis(0, 56, 7, g_iRankAxis, g_flRankSign) && !CalcAxis(8, 48, 5, g_iRankAxis, g_flRankSign))
	{
		log_amx("[Chess] не удалось определить направление цифр (1-8), партия отключена")
		return 0
	}

	if (g_iFileAxis == g_iRankAxis)
	{
		log_amx("[Chess] буквы и цифры лежат на одной оси, партия отключена")
		return 0
	}

	return 1
}

/* ================= ШАХМАТЫ: ПРАВИЛА ================= */

// Атакует ли сторона iBy клетку iSq
bool:IsAttacked(iSq, iBy)
{
	new iF = iSq & 7
	new iR = iSq >> 3
	new nf, nr, d, iCode, iType

	// пешки
	nr = iR + 1
	if (iBy == SIDE_WHITE)
		nr = iR - 1

	if (nr >= 0 && nr < 8)
	{
		for (d = -1; d <= 1; d += 2)
		{
			nf = iF + d

			if (nf >= 0 && nf < 8 && g_iBoard[nr * 8 + nf] == MakeCode(PIECE_PAWN, iBy))
				return true
		}
	}

	// кони и король
	for (d = 0; d < 8; d++)
	{
		nf = iF + g_iNF[d]
		nr = iR + g_iNR[d]

		if (nf >= 0 && nf < 8 && nr >= 0 && nr < 8 && g_iBoard[nr * 8 + nf] == MakeCode(PIECE_KNIGHT, iBy))
			return true

		nf = iF + g_iDF[d]
		nr = iR + g_iDR[d]

		if (nf >= 0 && nf < 8 && nr >= 0 && nr < 8 && g_iBoard[nr * 8 + nf] == MakeCode(PIECE_KING, iBy))
			return true
	}

	// ладья, слон, ферзь
	for (d = 0; d < 8; d++)
	{
		nf = iF + g_iDF[d]
		nr = iR + g_iDR[d]

		while (nf >= 0 && nf < 8 && nr >= 0 && nr < 8)
		{
			iCode = g_iBoard[nr * 8 + nf]

			if (iCode)
			{
				if (SideOf(iCode) == iBy)
				{
					iType = TypeOf(iCode)

					if (iType == PIECE_QUEEN || (iType == PIECE_BISHOP && (d & 1)) || (iType == PIECE_ROOK && !(d & 1)))
						return true
				}
				break
			}

			nf += g_iDF[d]
			nr += g_iDR[d]
		}
	}
	return false
}

// Добавляет ход в список, если после него свой король не под шахом
AddIfLegal(iFrom, iTo, iSpecial)
{
	new iMoved = g_iBoard[iFrom]
	new iTaken = g_iBoard[iTo]
	new iSide = SideOf(iMoved)
	new iEpSq = -1
	new iEpCode = 0
	new iFlag = iSpecial

	if (iSpecial == MV_EP)
	{
		iEpSq = (iFrom & 56) | (iTo & 7)	// клетка съедаемой пешки
		iEpCode = g_iBoard[iEpSq]

		if (iEpCode != MakeCode(PIECE_PAWN, 1 - iSide))
			return
	}
	else if (iTaken)
		iFlag = MV_CAPTURE

	// пробуем сделать ход
	g_iBoard[iTo] = iMoved
	g_iBoard[iFrom] = 0

	if (iEpSq != -1)
		g_iBoard[iEpSq] = 0

	new iKing = iTo

	if (TypeOf(iMoved) != PIECE_KING)
		iKing = FindKing(iSide)

	new bool:bLegal = !IsAttacked(iKing, 1 - iSide)

	// откатываем
	g_iBoard[iFrom] = iMoved
	g_iBoard[iTo] = iTaken

	if (iEpSq != -1)
		g_iBoard[iEpSq] = iEpCode

	if (bLegal && g_iMoveCnt < MAX_LEGAL)
	{
		g_iMvFrom[g_iMoveCnt] = iFrom
		g_iMvTo[g_iMoveCnt] = iTo
		g_iMvFlag[g_iMoveCnt] = iFlag
		g_iMoveCnt++
	}
}

// Список всех легальных ходов стороны. Без рокировки и без превращения пешек
GenMoves(iSide)
{
	new iSq, iCode, iType, iF, iR, nf, nr, d, iTarget
	new iDir = -1
	new iStartRank = 6

	if (iSide == SIDE_WHITE)
	{
		iDir = 1
		iStartRank = 1
	}

	g_iMoveCnt = 0

	for (iSq = 0; iSq < 64; iSq++)
	{
		iCode = g_iBoard[iSq]

		if (!iCode || SideOf(iCode) != iSide)
			continue

		iType = TypeOf(iCode)
		iF = iSq & 7
		iR = iSq >> 3

		if (iType == PIECE_PAWN)
		{
			nr = iR + iDir

			if (nr < 0 || nr > 7)
				continue

			// вперёд
			if (!g_iBoard[nr * 8 + iF])
			{
				AddIfLegal(iSq, nr * 8 + iF, MV_NORMAL)

				if (iR == iStartRank && !g_iBoard[(nr + iDir) * 8 + iF])
					AddIfLegal(iSq, (nr + iDir) * 8 + iF, MV_DOUBLE)
			}

			// по диагонали: взятие или взятие на проходе
			for (d = -1; d <= 1; d += 2)
			{
				nf = iF + d

				if (nf < 0 || nf > 7)
					continue

				iTarget = nr * 8 + nf

				if (g_iBoard[iTarget])
				{
					if (SideOf(g_iBoard[iTarget]) != iSide)
						AddIfLegal(iSq, iTarget, MV_NORMAL)
				}
				else if (iTarget == g_iEnPassant)
					AddIfLegal(iSq, iTarget, MV_EP)
			}
		}
		else if (iType == PIECE_KNIGHT || iType == PIECE_KING)
		{
			for (d = 0; d < 8; d++)
			{
				if (iType == PIECE_KNIGHT)
				{
					nf = iF + g_iNF[d]
					nr = iR + g_iNR[d]
				}
				else
				{
					nf = iF + g_iDF[d]
					nr = iR + g_iDR[d]
				}

				if (nf < 0 || nf > 7 || nr < 0 || nr > 7)
					continue

				iTarget = nr * 8 + nf

				if (!g_iBoard[iTarget] || SideOf(g_iBoard[iTarget]) != iSide)
					AddIfLegal(iSq, iTarget, MV_NORMAL)
			}
		}
		else
		{
			// слон, ладья, ферзь
			for (d = 0; d < 8; d++)
			{
				if ((d & 1) && iType == PIECE_ROOK)
					continue

				if (!(d & 1) && iType == PIECE_BISHOP)
					continue

				nf = iF + g_iDF[d]
				nr = iR + g_iDR[d]

				while (nf >= 0 && nf < 8 && nr >= 0 && nr < 8)
				{
					iTarget = nr * 8 + nf

					if (g_iBoard[iTarget])
					{
						if (SideOf(g_iBoard[iTarget]) != iSide)
							AddIfLegal(iSq, iTarget, MV_NORMAL)

						break
					}

					AddIfLegal(iSq, iTarget, MV_NORMAL)

					nf += g_iDF[d]
					nr += g_iDR[d]
				}
			}
		}
	}
}

// Выбор хода: если есть взятия - берём (с шансом CHESS_CAPTURE_CHANCE), иначе любой случайный
stock ChooseMove()
{
	new i
	new iCaps = 0
	new iNth

	for (i = 0; i < g_iMoveCnt; i++)
	{
		if (g_iMvFlag[i] == MV_CAPTURE || g_iMvFlag[i] == MV_EP)
			iCaps++
	}

	if (iCaps && random(100) < CHESS_CAPTURE_CHANCE)
	{
		iNth = random(iCaps)

		for (i = 0; i < g_iMoveCnt; i++)
		{
			if (g_iMvFlag[i] != MV_CAPTURE && g_iMvFlag[i] != MV_EP)
				continue

			if (iNth == 0)
				return i

			iNth--
		}
	}

	return random(g_iMoveCnt)
}

// Меняет логическую доску. iVictimSq - клетка съеденной фигуры (-1, если взятия нет)
ApplyMove(iFrom, iTo, iFlag, iVictimSq)
{
	new iCode = g_iBoard[iFrom]

	if (iVictimSq != -1 || TypeOf(iCode) == PIECE_PAWN)
		g_iQuiet = 0
	else
		g_iQuiet++

	if (iVictimSq != -1)
	{
		g_iBoard[iVictimSq] = 0
		g_iSquareCube[iVictimSq] = -1
	}

	g_iBoard[iTo] = iCode
	g_iSquareCube[iTo] = g_iSquareCube[iFrom]
	g_iBoard[iFrom] = 0
	g_iSquareCube[iFrom] = -1

	// после хода пешки на две клетки её можно взять на проходе
	if (iFlag == MV_DOUBLE)
		g_iEnPassant = (iFrom + iTo) / 2
	else
		g_iEnPassant = -1
}

// Для партии с одними королями или королём и одной лёгкой фигурой мат невозможен
stock bool:IsInsufficientMaterial()
{
	new iSq, iType
	new iMinor = 0

	for (iSq = 0; iSq < 64; iSq++)
	{
		if (!g_iBoard[iSq])
			continue

		iType = TypeOf(g_iBoard[iSq])

		if (iType == PIECE_KING)
			continue

		if (iType == PIECE_KNIGHT || iType == PIECE_BISHOP)
			iMinor++
		else
			return false
	}
	return (iMinor <= 1)
}

// Ищет среди легальных ходов тот, что записан строкой "e2e4". -1 - такого хода нет
stock FindScriptMove(const szMove[])
{
	for (new k = 0; k < 4; k += 2)
	{
		if (szMove[k] < 'a' || szMove[k] > 'h' || szMove[k + 1] < '1' || szMove[k + 1] > '8')
			return -1
	}

	new iFrom = (szMove[1] - '1') * 8 + (szMove[0] - 'a')
	new iTo = (szMove[3] - '1') * 8 + (szMove[2] - 'a')

	for (new i = 0; i < g_iMoveCnt; i++)
	{
		if (g_iMvFrom[i] == iFrom && g_iMvTo[i] == iTo)
			return i
	}
	return -1
}

// Сколько всего фигур на доске (вместе с королями)
stock CountPieces()
{
	new iCount = 0

	for (new iSq = 0; iSq < 64; iSq++)
	{
		if (g_iBoard[iSq])
			iCount++
	}
	return iCount
}

EndGame(const szText[])
{
	g_bGame = false
	client_print(0, print_chat, "[Шахматы] %s", szText)
	log_amx("[Chess] %s (ходов: %d)", szText, g_iPly)
}

/* ================= ШАХМАТЫ: ГЕОМЕТРИЯ ПРЫЖКА ================= */

// Условие |p + u*d| < K для u из [flLo, flHi], K - половина суммы размеров двух оснований в клетках.
// Сужает [flLo, flHi]. false - решений нет.
bool:ClipRange(Float:flP, Float:flD, &Float:flLo, &Float:flHi)
{
	new Float:flK = CHESS_BASE / CHESS_CELL

	if (floatabs(flD) < 0.0001)
		return (floatabs(flP) < flK)

	new Float:flU1 = (0.0 - flK - flP) / flD
	new Float:flU2 = (flK - flP) / flD
	new Float:flTmp

	if (flU1 > flU2)
	{
		flTmp = flU1
		flU1 = flU2
		flU2 = flTmp
	}

	if (flU1 > flLo)
		flLo = flU1

	if (flU2 < flHi)
		flHi = flU2

	return (flLo < flHi)
}

// Заденет ли фигура, едущая из (flF0, flR0) на (flDF, flDR) клеток, фигуру на клетке (flCF, flCR).
// Основания 304 в клетке 384, поэтому по прямой соседи не задеваются, а по диагонали и у коня - задеваются.
bool:SegmentHits(Float:flF0, Float:flR0, Float:flDF, Float:flDR, Float:flCF, Float:flCR)
{
	new Float:flLo = 0.0
	new Float:flHi = 1.0

	if (!ClipRange(flF0 - flCF, flDF, flLo, flHi))
		return false

	if (!ClipRange(flR0 - flCR, flDR, flLo, flHi))
		return false

	return (flLo < flHi - 0.001)
}

// На сколько юнитов поднять фигуру, чтобы она перелетела через задетые по пути фигуры (0 - не нужно)
// Вызывается только для коня, остальные фигуры всегда едут по доске
Float:CalcLift(iFrom, iTo, iVictimSq, iMover)
{
	new Float:flF0 = float(iFrom & 7)
	new Float:flR0 = float(iFrom >> 3)
	new Float:flDF = float((iTo & 7) - (iFrom & 7))
	new Float:flDR = float((iTo >> 3) - (iFrom >> 3))
	new Float:flTop = 0.0
	new bool:bHit = false
	new iSq, iCube

	for (iSq = 0; iSq < 64; iSq++)
	{
		// съеденная фигура к этому моменту уже исчезла, поэтому ей можно не мешать
		if (!g_iBoard[iSq] || iSq == iFrom || iSq == iTo || iSq == iVictimSq)
			continue

		if (!SegmentHits(flF0, flR0, flDF, flDR, float(iSq & 7), float(iSq >> 3)))
			continue

		iCube = g_iSquareCube[iSq]

		if (!bHit || g_flTopZ[iCube] > flTop)
		{
			flTop = g_flTopZ[iCube]
			bHit = true
		}
	}

	if (!bHit)
		return 0.0

	return flTop - g_flBotZ[iMover] + CHESS_LIFT_MARGIN
}

/* ================= ШАХМАТЫ: АНИМАЦИЯ ================= */

// Спрятать съеденную фигуру: невидимая и не твёрдая
HideCube(i)
{
	new ent = g_iEnt[i]
	new Float:flOrigin[3]

	set_pev(ent, pev_solid, SOLID_NOT)
	set_pev(ent, pev_effects, pev(ent, pev_effects) | EFFECT_NODRAW)

	// перелинковка, чтобы движок сразу учёл смену solid
	pev(ent, pev_origin, flOrigin)
	engfunc(EngFunc_SetOrigin, ent, flOrigin)

	g_bGone[i] = true
}

// Плавное исчезновение съеденной фигуры
StartFade(i)
{
	g_iFadeCube = i
	g_iFadeAlpha = 255

	set_pev(g_iEnt[i], pev_rendermode, RENDER_TRANS_TEXTURE)
	set_pev(g_iEnt[i], pev_renderamt, 255.0)

	set_task(CHESS_FADE_TICK, "TaskFade", TASK_CHESS_FADE, _, _, "b")
}

public TaskFade()
{
	new ent = g_iEnt[g_iFadeCube]

	g_iFadeAlpha -= CHESS_FADE_STEP

	if (g_iFadeAlpha > 0 && pev_valid(ent))
	{
		set_pev(ent, pev_renderamt, float(g_iFadeAlpha))
		return
	}

	// фигура исчезла - теперь едет съедающая
	remove_task(TASK_CHESS_FADE)
	HideCube(g_iFadeCube)
	GameGoToWaypoint()
}

// Едем к текущей точке пути g_flWay[g_iWayCur]
GameGoToWaypoint()
{
	if (g_iMoveCube < 0)
		return

	new i = g_iMoveCube
	new ent = g_iEnt[i]
	new Float:flOrigin[3], Float:flDir[3], Float:flVel[3], Float:flTime
	new Float:flDist = 0.0
	new Float:flSpeed = g_flWaySpeed[g_iWayCur]

	pev(ent, pev_origin, flOrigin)

	for (new k = 0; k < 3; k++)
	{
		flDir[k] = g_flWay[g_iWayCur][k] - flOrigin[k]
		flDist += flDir[k] * flDir[k]
	}

	flDist = floatsqroot(flDist)

	// уже на месте
	if (flDist < 1.0)
	{
		engfunc(EngFunc_SetOrigin, ent, g_flWay[g_iWayCur])
		GameWaypointReached()
		return
	}

	for (new k = 0; k < 3; k++)
	{
		g_flTarget[i][k] = g_flWay[g_iWayCur][k]
		flVel[k] = flDir[k] / flDist * flSpeed
	}

	set_pev(ent, pev_velocity, flVel)

	// func_wall движется только пока ltime < nextthink
	pev(ent, pev_ltime, flTime)
	set_pev(ent, pev_nextthink, flTime + flDist / flSpeed)

	g_bMoving[i] = true
}

// Доехали до точки пути
GameWaypointReached()
{
	if (g_iMoveCube >= 0)
	{
		CrushPlayersWithKnight(g_iMoveCube)
	}

	g_iWayCur++

	if (g_iWayCur < g_iWayCnt)
		GameGoToWaypoint()
	else
		GameMoveDone()
}

// Ход закончен - ждём и делаем следующий
GameMoveDone()
{
	g_iMoveCube = -1

	if (g_bGame)
		set_task(CHESS_MOVE_PAUSE, "TaskNextPly", TASK_CHESS_NEXT)
}

// Если игрок помешал, пробуем доехать ещё раз
public TaskRetryMove()
{
	if (g_iMoveCube >= 0 && !g_bMoving[g_iMoveCube])
		GameGoToWaypoint()
}

// Собирает путь фигуры и запускает ход (сначала исчезает съеденная фигура, потом едет съедающая)
StartMoveAnim(iMover, iFrom, iTo, iVictim, Float:flLift)
{
	new Float:flOrigin[3], Float:flDelta[3]

	pev(g_iEnt[iMover], pev_origin, flOrigin)

	flDelta[g_iFileAxis] += g_flFileSign * CHESS_CELL * float((iTo & 7) - (iFrom & 7))
	flDelta[g_iRankAxis] += g_flRankSign * CHESS_CELL * float((iTo >> 3) - (iFrom >> 3))

	if (flLift > 0.0)
	{
		// прыжок: вверх, через фигуры, вниз
		g_iWayCnt = 3

		for (new k = 0; k < 3; k++)
		{
			g_flWay[0][k] = flOrigin[k]
			g_flWay[1][k] = flOrigin[k] + flDelta[k]
			g_flWay[2][k] = flOrigin[k] + flDelta[k]
		}

		g_flWay[0][2] += flLift
		g_flWay[1][2] += flLift

		g_flWaySpeed[0] = CHESS_LIFT_SPEED
		g_flWaySpeed[1] = CHESS_SPEED
		g_flWaySpeed[2] = CHESS_LIFT_SPEED
	}
	else
	{
		g_iWayCnt = 1

		for (new k = 0; k < 3; k++)
			g_flWay[0][k] = flOrigin[k] + flDelta[k]

		g_flWaySpeed[0] = CHESS_SPEED
	}

	g_iMoveCube = iMover
	g_iWayCur = 0

	if (iVictim >= 0)
		StartFade(iVictim)
	else
		GameGoToWaypoint()
}

/* ================= ШАХМАТЫ: ХОД ПАРТИИ ================= */

public TaskStartGame()
{
	g_bGame = true
	g_iSide = SIDE_WHITE
	g_iPly = 0
	g_iQuiet = 0
	g_iEnPassant = -1
	g_iMoveCube = -1

#if CHESS_SCRIPTED
#if CHESS_GAME > 0
	g_iGame = CHESS_GAME - 1
#else
	g_iGame = random(GAMES_COUNT)
#endif

	if (g_iGame >= GAMES_COUNT)
		g_iGame = 0

	client_print(0, print_chat, "[Шахматы] Началась партия №%d: белые против чёрных!", g_iGame + 1)
	log_amx("[Chess] партия %d началась", g_iGame + 1)
#else
	client_print(0, print_chat, "[Шахматы] Началась случайная партия: белые против чёрных!")
	log_amx("[Chess] партия началась")
#endif

	TaskNextPly()
}

public TaskNextPly()
{
	if (!g_bGame)
		return

#if CHESS_SCRIPTED
	// ход берём из заготовленной партии
	new szMove[8]
	GetScriptMove(g_iGame, g_iPly, szMove, charsmax(szMove))

	if (!szMove[0])
	{
		if (CountPieces() == 2)
			EndGame("Все фигуры съели друг друга, остались только два короля. Ничья.")
		else
			EndGame("Партия закончена.")

		return
	}
#else
	if (IsInsufficientMaterial())
	{
		EndGame("Ничья: на доске не хватает фигур для мата.")
		return
	}

	if (g_iQuiet >= CHESS_DRAW_PLIES || g_iPly >= CHESS_MAX_PLIES)
	{
		EndGame("Ничья: партия слишком затянулась.")
		return
	}
#endif

	GenMoves(g_iSide)

	if (!g_iMoveCnt)
	{
		if (!IsAttacked(FindKing(g_iSide), 1 - g_iSide))
			EndGame("Пат - ничья.")
		else if (g_iSide == SIDE_WHITE)
			EndGame("Мат! Победили чёрные.")
		else
			EndGame("Мат! Победили белые.")

		return
	}

#if CHESS_SCRIPTED
	new iPick = FindScriptMove(szMove)

	if (iPick == -1)
	{
		new szError[96]
		formatex(szError, charsmax(szError), "Ошибка: ход %d (%s) сделать нельзя, партия остановлена.", g_iPly + 1, szMove)
		EndGame(szError)
		return
	}
#else
	new iPick = ChooseMove()
#endif
	new iFrom = g_iMvFrom[iPick]
	new iTo = g_iMvTo[iPick]
	new iFlag = g_iMvFlag[iPick]
	new iVictimSq = -1

	if (iFlag == MV_CAPTURE)
		iVictimSq = iTo
	else if (iFlag == MV_EP)
		iVictimSq = (iFrom & 56) | (iTo & 7)

	new iMover = g_iSquareCube[iFrom]
	new iVictim = -1

	if (iVictimSq != -1)
		iVictim = g_iSquareCube[iVictimSq]

	if (iMover < 0 || !pev_valid(g_iEnt[iMover]))
	{
		EndGame("Ошибка: фигура пропала с карты, партия остановлена.")
		return
	}

	if (iVictim >= 0 && !pev_valid(g_iEnt[iVictim]))
		iVictim = -1

	// всё считаем до того, как меняем доску
	// Взлетает над фигурами только конь, остальные ползут по поверхности доски
	new Float:flLift = 0.0

	if (TypeOf(g_iBoard[iFrom]) == PIECE_KNIGHT)
		flLift = CalcLift(iFrom, iTo, iVictimSq, iMover)

#if CHESS_SHOW_MOVES
	new iType = TypeOf(g_iBoard[iFrom])
	new iTake = 0

	if (iVictimSq != -1)
		iTake = 1
#endif

	ApplyMove(iFrom, iTo, iFlag, iVictimSq)
	g_iPly++
	g_iSide = 1 - g_iSide

#if CHESS_SHOW_MOVES
	client_print(0, print_chat, "[Шахматы] %d. %s: %s %c%d-%c%d%s", g_iPly, g_szSideName[1 - g_iSide], g_szPieceName[iType], 'a' + (iFrom & 7), (iFrom >> 3) + 1, 'a' + (iTo & 7), (iTo >> 3) + 1, g_szTakeMark[iTake])
#endif

	StartMoveAnim(iMover, iFrom, iTo, iVictim, flLift)
}


