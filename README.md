# CS50G Project 7: Pokémon

![Lua](https://img.shields.io/badge/Language-Lua-2C2D72?style=flat-square&logo=lua&logoColor=white)
![LÖVE2D](https://img.shields.io/badge/Framework-L%C3%96VE2D-EA316E?style=flat-square)
![Course](https://img.shields.io/badge/Harvard-CS50G-A51C30?style=flat-square)

A turn-based monster-catching RPG built in **Lua** using the **LÖVE2D** game framework for Harvard's *CS50's Introduction to 2D Game Development* (Project 7). This project expands the base battle and overworld engine with dynamic stat progression, a multi-creature party management UI, and a wild Pokémon capture system.

---

## Key Features Implemented

### 1. Post-Battle Level-Up Stat Menu
* Displays stat increases immediately after the level-up dialogue upon defeating an opponent.
* Presents **HP**, **Attack**, **Defense**, and **Speed** gains in an `X + Y = Z` format (previous value + increase = new total).
* Built using a customized, cursor-free GUI `Menu` component (`LevelUpMenuState`).

### 2. Overworld Party Summary UI (`CreatureSummaryState`)
* Accessible anytime in the overworld by pressing **`M`**.
* Displays each party member's front battle sprite, species name, current level, exact stats (`HP`, `Attack`, `Defense`, `Speed`, `EXP`), and visual party slot indicators (`Creature X / Y`).
* Supports seamless cycling across all captured creatures (up to 6) using the **Left** and **Right** arrow keys.

### 3. Wild Pokémon Catch Mechanic
* Added a **`Catch`** command to the battle action menu (`BattleMenuState`).
* **Capture Conditions:**
  * Succeeds only if the wild opponent's HP is **$\le 25\%$** of its maximum HP and the player's party has **fewer than 6 creatures**.
  * If conditions are unmet, displays an informative battle prompt; if the creature breaks free, the opponent takes its turn to attack.
* **Capture Sequence:** Triggers an in-place sprite fade-out animation, adds the creature to the player's party, and concludes combat without awarding EXP.

---

## Controls

| Key | Action |
| :--- | :--- |
| **Arrow Keys** | Move in the overworld / Navigate menus & party summary |
| **Enter / Return** | Confirm menu selection / Advance dialogue |
| **M** | Open / Close the Party Summary screen (in overworld) |
| **ESC** | Close Party Summary / Quit game |
| **P** | Restore party HP (in overworld) |

---

## How to Run Locally

1. Install **[LÖVE2D](https://love2d.org/)** (version 11.x recommended).
2. Clone this repository:
   ```bash
   git clone [https://github.com/akashchampathi3-debug/cs50-pokemon.git](https://github.com/akashchampathi3-debug/cs50-pokemon.git)
   cd cs50-pokemon
