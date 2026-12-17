# DFHack Compendium
A collection of DFHack mods, experiments, and reference notes created while exploring and extending Dwarf Fortress through scripting.

***
*Note: I prefer Adventure Mode to Fortress Mode so the mods may need to be modified to work in Fort Mode.*

## Mods
* **Dynamic Party**: Makes party members more autonomous. As of right now, NPCs will equip the best weapon in their inventory based on their highest melee skill. Its a WIP so it has its quirks.
* **Party Add**: Add any NPC to your adventurer party. Needs a little work as some NPCs will leave the party if they're too far from home or if they can't path to the player.
* **Party Remove**: Removes any NPC from your adventurer party.
* **Random Event** ([usage and configuration](#random-event)). Rolls for an event once or on a timer in Adventure and Fortress Mode. Random Lover is enabled by default. The other events listed below can be enabled in the script.
  - **Random Lover Event.** Two compatible adults with mutual romantic interest can become lovers. The adventurer is excluded by default.
  - **Berserk Event**: A random unit will become berserk.
  - **Give Unit Random Syndrome Event**: A random unit is given a random syndrome. 
  - **Instant Baby Event**: A random adult male/adult female will instantly have a baby.
  - **Make Unit Vampire Event**: Doesn't work. Its supposed to select a random unit and turn them into a vampire. Can still happen with the **Give Unit Random Syndrome Event** though.
  - **Pickpocket Event**: A random unit will have one their items taken by another unit that's within a 1 tile radius of them.
  - **Random Pregnancy Event**: A random adult male/adult female will conceive with a default 9 months gestation.
  - **Random Teleport Event**: A random unit will be teleported to a random x,y,z position.
  - **Unit On Fire Event**: A random unit will be set on fire.
* **Random Pregnancy**: Chooses a random adult male and adult female to have a kid. The child is born 9 months later. It is very random as weird couplings can happen. Perhaps a chipmunk man and an elephant woman shouldn't have kids...
* **Romance** ([usage and installation](#romance)). Build relationships with NPCs through gift quests, propose marriage, and choose a family surname.
* **Set Book Title**: Allows you to change the name of written books.
* **Set Pregnancy**: Allows you to choose another adult for your adventurer to start a family with.

***
## Dynamic Party
* **dynamic-party once**: Will fire the dynamic party script once.
* **dynamic-party start [ticks]**: Will fire the dynamic party script periodically. Example: dynamic-party start 100

### Features & Bugs
* Companions will automatically equip the best weapon available in their inventory based on their highest melee skill level.
* The companion sprites don't automatically update so they may appear to be holding a weapon that they dropped or may not appear to be holding a weapon at all, even though they are.

### Automatic Running
If you want this mod to run automatically without having to call it in the DFHack console, add **dynamic-party start [ticks]** to the **onLoad.init** file inside of **dfhack-config\init**.

*** 
## Party Add / Remove
While examining a NPC enter **party-add** or **party-remove** to add/remove them to/from your party.

***
## Random Event
* **random-event once**: Will try to fire a random event once.
* **random-event start [ticks]**: Will try to fire a random event periodically. Example: random-event start 100
* **random-event stop**: Will stop firing.
* **random-event interval [ticks]**: Updates firing interval. Example: random-event interval 500


### Disabling Events
Edit `ADV_EVENTS` for Adventure Mode or `FORT_EVENTS` for Fortress Mode in [`random-event.lua`](random-event.lua). Uncomment an event to enable it or comment it out to disable it. To let the Random Lover event include the player character in Adventure Mode, set `random_lover_event = true` in `AFFECT_ADVENTURER`. The event uses DFHack’s bundled `set-orientation` script to check mutual interest. A roll can end without creating a relationship if the selected unit has no compatible match. 

### Adding New Events
If you decide to create functions for new events, you'll add them to the appropriate table (ADV_EVENTS or FORT_EVENTS) and they should start occurring.

### Automatic Running
If you want this mod to run automatically without having to call it in the DFHack console, add **random-event start [ticks]** to the **onLoad.init** file inside of **dfhack-config\init**.

***
## Random Pregnancy
If you need a random pregnancy to occur enter **random-pregnancy**.

***
## Romance

In Adventure Mode, examine an NPC and run `romance` in the DFHack console to open the romance menu.

- **Gift quests.** Choose **Give Gift** to request a quest. Bring the requested item and choose **Complete Quest** to improve the relationship. Canceling the quest lowers the relationship.
- **Relationship decay.** Relationship strength decreases over time, which can lead to a breakup.
- **Marriage.** Once your adventurer and the NPC are lovers and both are open to marriage, choose **Get Married** to propose. If the proposal succeeds, you can adopt the adventurer's surname, adopt the NPC's surname, pick one at random, or keep both original surnames. You can also use the configured default. Closing the picker applies that default, which is `maternal` as shipped.
- **Spend the night.** This option can lead to pregnancy for eligible couples.
- **Planned.** NPCs may periodically give the adventurer gifts in a future update.

### Installing Romance

Place these four files from this repository together in your DFHack `dfhack-config/scripts` directory. Keep the filenames as shown so DFHack can load the helpers by name.

| File | Purpose |
| --- | --- |
| [`romance.lua`](romance.lua) | Opens the Adventure Mode romance menu and manages relationships and gift quests. |
| [`marriage.lua`](marriage.lua) | Creates the spouse relationship and applies the selected surname. |
| [`random-reaction-item.lua`](random-reaction-item.lua) | Picks gift requests from reaction products and checks whether items match those requests. |
| [`set-pregnancy.lua`](set-pregnancy.lua) | Provides the pregnancy logic used by **Spend the Night**. |

Romance also uses `set-orientation`, which comes with DFHack.

***
## Set Book Title
While examining a book's description enter **set-book-title -both "New Book Title"** to change the book's title.

<img width="640" height="360" alt="1" src="https://github.com/user-attachments/assets/f0a633aa-3f2e-4682-9ea8-ae092c83e436" />
<img width="640" height="360" alt="2" src="https://github.com/user-attachments/assets/812da6f7-b7c8-447c-80a1-85dbe76083b0" />

***
## Set Pregnancy
Enter **set-pregnancy** while viewing an NPC. You can also set a gestation time with **set-pregnancy [ticks]** or **set-pregnancy 100**.
