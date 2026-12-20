# sim2026npc
Nextgen peaceful household NPCs based on X Mob Core

## 1. Quick impatient start.
1.1. Install X Mob Core https://content.luanti.org/packages/SaKeL/x_mob_core/ and X Player API https://content.luanti.org/packages/SaKeL/x_player_api/    
1.2. Install this mod.    
1.3. Activate mods in main game menu for one world.  
1.4. Run world in Creative mode.  
1.5. Make sure you have privs. Type in game chat: /grantme all  
1.6. Take "sim_egg_3d" and "scepter" from recipe list. Optionally "sim_egg_sprite".    
1.7. Egg -> right-click on anything.  
1.8. Scepter -> right-click on NPC.  
1.9. Have fun.  

## 2. Disclaimers
2.1. Release 20261220 comes with no guarantee of compatibility or stability. Tested only on PC / Windows / Luanti 5.18.1 portable / Minetest Game.  
2.2. Dependence on X* mod family by SaKeL is very high. I have decided to rely upon his promising features, instead of generating own junk code.    
2.3. Yes I'm vibecoder. Marked as 100% coded by AI. Actually <100% but without modern LLM this mod could never be released. Yet, please appreciate my contribution, too: learning Lua, learning Luanti modding, scanning >3000 mods, learning and using LLM, learning and using Git, learning and applying legal (licensing) realm. MANY hours of debugging. Writing this manual manually, all in all :)  
   
## 3. Detailed documentation
Name and conception of this mod inspired by famous game with "sim" in its name form v.1 to v.4.  
Main idea is to simulate peaceful householding life in Luanti worlds. I've studied thousands of mods and found nothing close as of today (Dec.2026). What I have tried, either don't work at all, or operate totally out of my (Player's) control. So I had to build all by myself.  

#### 3.1. Items, models, textures
Items 'sim_egg_3d' and 'sim_egg_sprite' added in game. Textures 'sim_egg_3d.png' and 'sim_egg_sprite' initially AI generated, resized, recolored by myself.    
Item 'scepter' added in game. Texture 'sim_scepter.png' painted by myself.  
Obtain items into player's inventory: Creative mode only.    
With Egg in hand, right-click on any node to spawn an NPC.    
'sim_egg_3d' spawns 3D NPC using SaKeL's "X Player" model. Fully operable.    
'sim_egg_sprite" spawns sprite NPC made of single flat texture. That is ugly-coded proof of concept, kinda walking billboard.    
Textures 'sim_guy1.png' and 'sim_guy2.png' added in game. Initially AI generated, edited by myself.    
Add your NPC textures to \sim2026npc\textures and rename at mask 'npc_*.png' to make texture applicable by this mod.    
Luanti default texture renamed to 'npc_character.png' and located in \sim2026npc\textures for compatibility purposes.    
X Player API default exture renamed to 'npc_x_player_armor_character.png' and located in \sim2026npc\textures for compatibility purposes.    
Right-click Scepter on any node except NPC - calls chunk borders visualization. Just for convenience.    
Right-click Scepter on NPC - calls formspec to control NPC.    
Scepter works only with sim2026npc entities and will not recognize NPCs from other mods.    
Left-click Egg on NPC to despawn. Be careful with your deeply tuned ones: despawn is total deletion of entity. Don't wear Egg in hand if not necessary.

#### 3.2. Formspec control panel
Header is NPC technical ID.    
Changes will not be applied unless you push 'Save changes' button!    
Name field is filled with random default. Edit to custom name.    
Skin is chosen from dropdown list. Remember to add 'npc_' to filename to distinguish NPC skins from other textures and write it to your '\mods\sim2026npc\textures' folder.    
Schedule Job is chosen from dropdown list. In 20261220 version, we have only default actions available.    
'Starts at' is the time to start job. Please input time in format "1" to "24" hours. Wrong formats will be autocorrected by engine. NPC will perform prescribed action forever until has a scheduled command to start new action.    
x, y, z are game coordinates for the job. After you click 'Save changes', NPC starts walking to prescribed coordinates then starts prescribed job. Choose coordinates wisely! If format is incorrect, engine will apply NPC's current position. Coordinate limit is +-29000, thus mod may not work properly on world edges.    
NPCs have some pathfinding IQ but they don't understand doors and ladders, so far.    

#### 3.3. Chat commands.
Type '/sim2026npc_despawnall' if you get tired of those NPCs.    

#### 3.4. Notable code modules.
In \sim2026npc\src\sim_core.lua, play with some parameters in BASE_DEF section to tune the mod for your preferences. E.g. increase 'walk_speed' which is currently 2.0.    
In \sim2026npc\src\formspec.lua there is some visual space left for possible future updates.    
Other files say for themselves, hardcoded.    

## 4. ToDo roadmap
#### 4.1. No's
4.1.1. I don't need any combat & survival mechanics for my NPCs. We already have tons of aggressive monster mobs.  
4.1.2. I don't need any inventory & logistics mechanics for my NPCs. We already have tons of industrial mods to process items.  
4.1.3. My NPCs are more of decoration: they do not actually "starve", they do not actually "work". I feel satisfied with that.  
4.1.4. I don't plan any crafting recipes. In solo, use Creative mode. If you are a server admin, use shop prices from zero to high, you know what to do.  
#### 4.2. Maybe's
4.2.1. Pathfinding. I'd appreciate better NPC's AI (using doors, ladders, 3D thinking) if it wasn't a complicated challenge above my own IQ.    
4.2.2. More jobs / animations. I'm not an artist even more so 3D modeler. If you wish to help, please deliver .glb or .png models and we shall extend mod with them.  
4.2.3. Dialogues? I feel the mod already full of code and burdened interface. More important, I have little ideas how dialogue system should look like.    
4.2.4. Currently all NPC spawn is manual. If you really really want your CPU burned with horde of these guys, let's discuss a random spawn mechanics.  
4.2.5. You still can fork this mod to any direction, as long as you are able to do it and follow Luanti ideology.
