# sim2026npc
Nextgen peaceful household NPCs based on X Mob Core

## 1. Quick impatient start.
1.1. Install X Mob Core https://content.luanti.org/packages/SaKeL/x_mob_core/.  
1.2. Install this mod.
1.3. Activate mods in main game menu for one world.  
1.4. Run world in Creative mode.  
1.5. Make sure you have privs. Type in game chat: /grantme all  
1.6. Take "egg_npc" and "scepter" from recipe list.  
1.7. Egg -> right-click on anything.  
1.8. Scepter -> right-click on NPC.  
1.9. Have fun.  

## 2. Disclaimers
2.1. Release 0.2 comes with no guarantee of compatibility or stability. Tested only on PC / Windows / Luanti 5.18.1 portable / clean Minetest Game.  
2.2. Yes I'm vibecoder. Marked as 100% coded by AI. Actually <100% but without modern LLM this mod could never be released. Yet, please appreciate my contribution, too: learning Lua, learning Luanti modding, scanning >3000 mods, learning and using LLM, learning and using Git, learning and applying legal (licensing) realm. MANY hours of debugging. Writing this manual manually, all in all :)  
   
## 3. Detailed documentation
Name and conception of this mod inspired by famous game with "sim" in its name form v.1 to v.4.  
Main idea is to simulate peaceful householding life in Luanti worlds. I've studied thousands of mods and found nothing close, as of today (Dec.2026). What I have tried, either don't work at all, or operate totally out of my (Player's) control. So I had to build all by myself.  
NPCs tend to "live" inside one mapblock unless resettled by player's direct commands. To learn what is "mapblock" (officially) or conventional synonym "chunk", please refer to Luanti guides https://docs.luanti.org/for-engine-devs/basic-data-structures/).  
Item 'egg_npc' added in game. Texture 'egg_npc.png' initially AI generated, resized, recolored by myself.  
Item 'scepter' added in game. Texture 'scepter.png' painted by myself.  
...

## 4. Roadmap
#### 4.1. No's
4.1.1. I don't need any combat & survival mechanics for my NPCs. We already have tons of aggressive monster mobs.  
4.1.2. I don't need any inventory & logistics mechanics for my NPCs. We already have tons of industrial mods to process items.  
4.1.3. My NPCs are more of decoration: they do not actually "starve", they do not actually "work". I feel satisfied with that.  
4.1.4. I don't plan any crafting recipes. In solo, use Creative mode. If you are a server admin, use shop prices from zero to high, you know what to do.  
#### 4.2. Maybe's
4.2.1. I'm not an artist even more so 3D modeler. If you want new skeletons, textures, animations, commands,- please deliver .glb models and I'll extend mod with them.  
4.2.2. If you really really want your CPU burned with horde of these guys, let's discuss a random NPC spawn mechanics.  
4.2.3. You still can fork this mod to any direction, as long as you are able to do it and follow Luanti ideology.  
#### 4.3. ToDo
4.3.1. More commands / animations.  
4.3.2. Customizable all-day-long personal schedule for each NPC.  
4.3.3. More 3D models, animations, textures, and/or next paragraph.  
4.3.4. Standardized spritesheet-based models for extra easy appending by users.  
4.3.5. SkinsDB integration.  
4.3.6. Naming.  
4.3.7. Dialogues.  
4.3.8. Save status on game shutdown.  
