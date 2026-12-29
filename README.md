# Sim 2026 NPC
Nextgen peaceful household NPCs based on X Mob Core.    
'Readme' valid for initial release "20261231".    
Technical name: sim2026npc.    

## 1. Quick impatient start.
1.1. Install X Mob Core https://content.luanti.org/packages/SaKeL/x_mob_core/    
1.2. Install X Player API https://content.luanti.org/packages/SaKeL/x_player_api/    
1.3. Install this mod.    
1.4. Activate mods in main game menu for one world.  
1.5. Run world in Creative mode.  
1.6. Make sure you have privs. Type in game chat: /grantme all  
1.7. Take "sim_egg_3d" and "scepter" from recipe list. Optionally take "sim_egg_sprite".    
1.8. Egg -> right-click on anything.  
1.9. Scepter -> right-click on NPC.  
1.10. Have fun.  

## 2. Disclaimers
2.1. Release 20261231 comes with no guarantee of compatibility or stability or security. Tested only on PC / Windows / Luanti 5.18.1 portable / Minetest Game.  
2.2. Luacheck passed.    
2.3. Elementary security check passed: https://rubenwardy.com/minetest_modding_book/en/quality/security.html    
2.4. Dependence on 'X...' mod family by SaKeL is very high. I have decided to rely upon his promising features, instead of generating own junk code.    
2.5. Only three 3D skins attached from the box, of that 2 default and 1 custom:
2.5.1. Because every skin has individual license and I don't want to deal with them all.    
2.5.2. You can simply drop your skins into /textures folder, rename and use. Without any glance into the code. The mod is designed for that.    
2.5.3. Far smaller download size.    
2.6. Yes I'm vibecoder. Marked as 100% coded by AI. Actually <100% but without modern LLM this mod could never be released. Yet, please appreciate my contribution, too: learning Lua, learning Luanti modding, scanning >3000 mods, learning and using LLM, learning and using Git, learning and applying legal (licensing) realm. MANY hours of debugging. Writing this manual manually, all in all :)  
   
## 3. Detailed documentation
Name and conception of this mod inspired by famous game with "sim" in its name from v.1 to v.4.  
Main idea is to simulate peaceful householding, family and social life in Luanti worlds. I've studied thousands of mods and found nothing close as of today (Dec.2026). What I have tried, either don't work at all, or operate totally out of my (Player's) control. So I had to build all by myself.  
With very simple tools, you can now perform domestic life, shop keeping, factory & farm fuss, HoReCa clintele and much more.

#### 3.1. Items, models, textures
* Items 'sim_egg_3d' and 'sim_egg_sprite' added in game. Textures 'sim_egg_3d.png' and 'sim_egg_sprite' initially AI generated, resized, recolored by myself.    
* Item 'scepter' added in game. Texture 'sim_scepter.png' painted by myself.  
* Obtain items into player's inventory: Creative mode only.    
* With Egg in hand, right-click on any node to spawn an NPC.    
* 'sim_egg_3d' spawns 3D NPC using SaKeL's "X Player" model. Fully operable.    
* 'sim_egg_sprite" spawns sprite NPC made of single flat texture. That's ugly-coded proof of concept, more like a billboard. No limits set for texture: use it for fun or forget.    
* Add your NPC 3D-textures to \sim2026npc\textures\ and rename with mask 'npc_*.png' to make texture visible to this mod.    
* Right-click Scepter on any node except NPC - calls chunk borders visualization. Just for convenience.    
* Right-click Scepter on NPC - calls formspec to control NPC.    
* Scepter works only with sim2026npc entities and will not recognize NPCs from other mods.    
* NPCs have aggression set to zero; no collision with objects (walk through other mobs and Players); immortal.    
* Left-click Egg on NPC to despawn. Be careful with your deeply tuned pets: despawn is total deletion of entity. Don't wear Egg in hand if not necessary.

#### 3.2. Formspec control panel
* Header is NPC technical ID.    
* Changes will not be applied unless you push 'Save changes' button!    
* Name field is filled with random default. Edit to custom name.    
* 3D skin is chosen from dropdown list. Remember to add 'npc_*.png' mask at filename beginning to distinguish NPC skins from other textures, and write it to your '\mods\sim2026npc\textures\' folder.    
* Optionally adjust model size to depict children or giants. Size is only visual. Physical model remains at 1.0. In-game range is set to 0.5...3.0. Range can be extended in formspec.lua code at your risk.
* Schedule Job is chosen from dropdown list. In 20261231 version, we have only default actions available: Idle, Walk, Sprint, Mine, Sit, Lay.    
* 'Starts at' is the time to start job. Please input time in format "0" to "23" hours. Wrong formats will be autocorrected by engine. NPC will perform prescribed action forever until having a scheduled command to start new action.    
* x, y, z are game coordinates for the job. After you click 'Save changes', NPC starts walking to prescribed coordinates then starts prescribed job. Choose coordinates wisely! If format is incorrect, engine will apply NPC's current position. Coordinate range is +-29000, thus mod may not work properly on world edges.    
* NPCs have a crumb of pathfinding IQ, but they don't understand doors and ladders yet.    

#### 3.3. Administrating.
Anyone holding the Scepter can edit any NPC regardless of distance or ownership. This is indifferent for single-player and trusted-server use. For multi-user servers with untrusted players, treat the Scepter as an admin-only item, granting it to responsible players only.    
Type chat command '/sim2026npc_despawnall' if you get tired of all those NPCs.   

#### 3.4. Notable code modules.
In \sim2026npc\src\sim_core.lua, play with some parameters in BASE_DEF section to tune the mod for your preferences. E.g. increase 'walk_speed' which is currently 2.0.    
In \sim2026npc\src\formspec.lua there is some visual space left for possible future updates.    
Other files say for themselves, hardcoded.    

## 4. ToDo roadmap

#### 4.1. No's
4.1.1. I don't want any combat & survival mechanics for my NPCs. We already have tons of aggressive monster mobs.    
4.1.2. I don't want any inventory & logistics mechanics for my NPCs. We already have tons of industrial mods to process items.  
4.1.3. My NPCs are more of decoration: they do not actually "starve", they do not actually "work". I find that alright.    
4.1.4. I don't plan any crafting recipes. In solo, use Creative mode. If you are a server admin - sell or gift eggs and scepters, you know what to do.  
4.1.5. No random spawn mechanics. Populating world is accessible via parent X Mobs Core.

#### 4.2. Maybe's
4.2.1. Pathfinding. I'd appreciate better NPC's AI (using doors, ladders, 3D thinking) if it wasn't a complicated challenge above my own IQ.    
4.2.2. More jobs / animations. I'm not an artist even more so not a 3D modeler. If you wish to help, please deliver .glb models and we shall extend mod with them.  
4.2.3. Dialogues? I feel the mod already full of code and burdened interface. More important, I have little ideas how dialogue system should look like.    
4.2.6. You still can fork this mod to any direction, as long as you are able to do it and follow Luanti ideology.

## 5. Licenses
5.1. Details in LICENSE.txt.    
5.2. sim2026npc mod code: MIT.    
5.3. Third-party media: npc_character.png by Jordach (CC BY-SA 3.0) from Minetest Game, mod player_api. Included unmodified; renamed from character.png.    
5.4. Third-party media: textures/npc_x_player_armor_character.png by SaKeL (CC BY 4.0) from mod x_player_armor. Included unmodified; renamed from x_player_armor_character.png.    
5.5. Preservoir's textures: MIT.    
