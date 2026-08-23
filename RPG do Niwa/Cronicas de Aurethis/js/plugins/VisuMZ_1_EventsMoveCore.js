//=============================================================================
// VisuStella MZ - Events & Movement Core
// VisuMZ_1_EventsMoveCore.js
//=============================================================================

var Imported = Imported || {};
Imported.VisuMZ_1_EventsMoveCore = true;

var VisuMZ = VisuMZ || {};
VisuMZ.EventsMoveCore = VisuMZ.EventsMoveCore || {};
VisuMZ.EventsMoveCore.version = 1.66;

//=============================================================================
 /*:
 * @target MZ
 * @plugindesc [RPG Maker MZ] [Tier 1] [Version 1.66] [EventsMoveCore]
 * @author VisuStella
 * @url http://www.yanfly.moe/wiki/Events_and_Movement_Core_VisuStella_MZ
 * @orderAfter VisuMZ_0_CoreEngine
 *
 * @help
 * ============================================================================
 * Introduction
 * ============================================================================
 *
 * The Events & Movement Core plugin adds a lot of new functionality in terms
 * of event flexibility and movement options to RPG Maker MZ. These range from
 * adding in old capabilities from previous iterations of RPG Maker to more
 * mainstream techniques found in other game engines. Movement options are also
 * expanded to support 8-directional movement as well as sprite sheets provided
 * that the VisuStella 8 format is used.
 *
 * Features include all (but not limited to) the following:
 * 
 * * Event commands expanded upon to include old and new functions.
 * * Event templates for Copying Events, Morphing Events, and Spawning Events.
 * * 8-directional movement option available and sprite sheet support.
 * * Aesthetics for tilting the sprite when dashing and having shadows below.
 * * Pathfinding support for event movement through custom Move Route commands.
 * * Advanced switches and variable support to run code automatically.
 * * Turn regular Switches and Variables into Self Switches and Self Variables.
 * * Put labels and icons over events.
 * * Allow numerous ways to trigger events, through clicking, proximity, or by
 *   usage of Regions.
 * * Change the hitbox sizes of events to larger in any direction.
 * * Synchronize event movement options to move when player/other events move.
 * * The ability for the player to turn in place.
 *
 * ============================================================================
 * Requirements
 * ============================================================================
 *
 * This plugin is made for RPG Maker MZ. This will not work in other iterations
 * of RPG Maker.
 *
 * ------ Tier 1 ------
 *
 * This plugin is a Tier 1 plugin. Place it under other plugins of lower tier
 * value on your Plugin Manager list (ie: 0, 1, 2, 3, 4, 5). This is to ensure
 * that your plugins will have the best compatibility with the rest of the
 * VisuStella MZ library.
 *
 * ============================================================================
 * Features: Advanced Switches and Variables
 * ============================================================================
 *
 * Switches and variables can now run JavaScript code and return values
 * instantly. While at first glance, this may seem no different from using
 * the Control Variables event command's Script option, this can be used to
 * instantly set up Switch and/or Variable conditions for Parallel Common
 * Events, Event Page Conditions, Enemy Skill Conditions, and Troop Page
 * Conditions instantly without needing to make an event command to do so.
 *
 * ---
 *
 * <JS> code </JS>
 * - Used for: Switch and Variable names
 * - Replace 'code' with JavaScript code on what value to return.
 *
 * ---
 *
 * NOTE: Tagged Switches/Variables are mutually exclusive from one another.
 * You cannot tag them with <JS>, <Self>, <Map>, or <Global> simultaneously.
 *
 * ============================================================================
 * Features: Self Switches and Variables
 * ============================================================================
 *
 * RPG Maker MZ by default has 4 Self Switches: A, B, C, D. For some types of
 * games, this isn't enough. This plugin gives you the ability convert regular
 * Switches into Self Switches so you could have more.
 *
 * Self Variables also do not exist in RPG Maker MZ by default. Just like with
 * Switches, you can turn regular Variables into Self Variables.
 *
 * ---
 *
 * <Self>
 * - Used for: Switch and Variable names
 * - Converts the Switch/Variable into a Self Switch/Variable.
 *
 * ---
 *
 * After, just use them like you would for normal Switches and Variables in an
 * event's page conditions. If the <Self> tag is present inside the Switch or
 * Variable's name, then it will use data unique to only that event.
 *
 * NOTE: Tagged Switches/Variables are mutually exclusive from one another.
 * You cannot tag them with <JS>, <Self>, <Map>, or <Global> simultaneously.
 * 
 * ---
 * 
 * If you need to use a script call to get a Self Switch or Self Variable's
 * value, you can use the following script calls.
 * 
 *   ---
 * 
 *   Get Self Switch Values:
 * 
 *   getSelfSwitchValue(mapID, eventID, switchID)
 *   - Replace 'mapID' with the map ID the target event is located on.
 *   - Replace 'eventID' with the ID of the target event.
 *   - Replace 'switchID' with the ID number if it is a Self Switch made with
 *     <Self> or a capital letter surrounded by quotes if it's A, B, C, or D.
 *   - This will return the true/false value of the Self Switch.
 *   - Example: getSelfSwitchValue(12, 34, 56)
 *   - Example: getSelfSwitchValue(12, 34, 'B')
 * 
 *   ---
 * 
 *   Get Self Variable Values:
 * 
 *   getSelfVariableValue(mapID, eventID, variableID)
 *   - Replace 'mapID' with the map ID the target event is located on.
 *   - Replace 'eventID' with the ID of the target event.
 *   - Replace 'variableID' with the ID number of the Self Variable.
 *   - This will return whatever stored value is found in the Self Variable.
 *   - Example: getSelfVariableValue(12, 34, 56)
 * 
 *   ---
 * 
 *   Set Self Switch Values:
 * 
 *   setSelfSwitchValue(mapID, eventID, switchID, value)
 *   - Replace 'mapID' with the map ID the target event is located on.
 *   - Replace 'eventID' with the ID of the target event.
 *   - Replace 'switchID' with the ID number if it is a Self Switch made with
 *     <Self> or a capital letter surrounded by quotes if it's A, B, C, or D.
 *   - Replace 'value' with either 'true' or 'false' for ON/OFF respectively.
 *     Do not use quotes.
 *   - This will change the Self Switch's value to true/false.
 *     - Example: setSelfSwitchValue(12, 34, 56, false)
 *     - Example: setSelfSwitchValue(12, 34, 'B', true)
 * 
 *   ---
 * 
 *   Set Self Variable Values:
 * 
 *   setSelfVariableValue(mapID, eventID, variableID, value)
 *   - Replace 'mapID' with the map ID the target event is located on.
 *   - Replace 'eventID' with the ID of the target event.
 *   - Replace 'variableID' with the ID number of the Self Variable.
 *   - Replace 'value' with the value you want to set the Self Variable to.
 *   - Example: setSelfVariableValue(12, 34, 56, 88888)
 * 
 *   ---
 * 
 * ---
 *
 * ============================================================================
 * Features: Map Switches and Variables
 * ============================================================================
 * 
 * Similar to Self Switches and Self Variables, Map Switches and Map Variables
 * are switches and variables that retain data based on the map the player is
 * currently located in. In other words, they're self switches and variables
 * but for maps instead!
 * 
 * These features do not exist in RPG Maker MZ by default. Just like with the
 * Self Switches and Self Variables, you can turn regular Switches or Variables
 * into Map Switches and Map Variables using the following name tag:
 * 
 * ---
 * 
 * <Map>
 * - Used for: Switch and Variable names
 * - Converts the Switch/Variable into a Map Switch/Variable.
 * 
 * ---
 *
 * After, just use them like you would for normal Switches and Variables in an
 * event's page conditions. If the <Map> tag is present inside the Switch or
 * Variable's name, then it will use data unique to only that map.
 *
 * NOTE: Tagged Switches/Variables are mutually exclusive from one another.
 * You cannot tag them with <JS>, <Self>, <Map>, or <Global> simultaneously.
 * 
 * ---
 * 
 * If you need to use a script call to get a Map Switch or Map Variable's
 * value, you can use the following script calls:
 * 
 *   ---
 * 
 *   Get Map Switch Values:
 * 
 *   getMapSwitchValue(mapID, switchID)
 *   - Replace 'mapID' with the map ID the switch is located on.
 *   - Replace 'switchID' with the ID number of the switch to get data.
 *   - Example: getMapSwitchValue(4, 20)
 * 
 *   ---
 * 
 *   Get Variable Switch Values:
 * 
 *   getMapVariableValue(mapID, variableID)
 *   - Replace 'mapID' with the map ID the switch is located on.
 *   - Replace 'variableID' with the ID number of the variable to get data.
 *   - Example: getMapVariableValue(6, 9)
 * 
 *   ---
 * 
 *   Set Map Switch Values:
 * 
 *   setMapSwitchValue(mapID, switchID, value)
 *   - Replace 'mapID' with the map ID the switch is located on.
 *   - Replace 'switchID' with the ID number of the switch to get data.
 *   - Replace 'value' with either 'true' or 'false' for ON/OFF respectively.
 *     Do not use quotes.
 *   - Example: setMapSwitchValue(4, 20, true)
 *   - Example: setMapSwitchValue(6, 9, false)
 * 
 *   ---
 * 
 *   Set Map Variable Values:
 * 
 *   setMapVariableValue(mapID, variableID, value)
 *   - Replace 'mapID' with the map ID the switch is located on.
 *   - Replace 'variableID' with the ID number of the variable to get data.
 *   - Replace 'value' with the value you want to set the Map Variable to.
 *   - Example: setMapVariableValue(6, 9, 420)
 * 
 *   ---
 * 
 * ---
 *
 * ============================================================================
 * Features: Reference Switches and Reference Variables
 * ============================================================================
 * 
 * Reference Switches and Reference Variables are added in version 1.62 of this
 * plugin. These switches and variables allow you to reference them through
 * strings when using script calls.
 * 
 * By simply naming your switch or variable ((Reference Name)), you can use
 * that 'reference name' in a string to call them for script calls. This is
 * just so you don't need to remember the ID's of every other Switch/Variable.
 * 
 * When referencing the strings in the script calls, case does not matter,
 * which means you can use all capitals or all lower case and they'll still
 * reference the same switch or variable.
 * 
 * ---
 * 
 * For example:
 * 
 *   ---
 * 
 *   Switch 10 Name: ((Priscilla Joined))
 * 
 *   Script Call: $gameSwitches.value('Priscilla Joined')
 *                $gameSwitches.setValue('Priscilla Joined', true)
 * 
 *   ---
 * 
 *   Variable 20 Name: Total ((Goblins Slain))
 * 
 *   Script Call: $gameVariables.value('Goblins Slain')
 *                $gameVariables.setValue('Goblins Slain', 50)
 * 
 *   ---
 * 
 * Remember to put quotes around the name for the script call!
 * 
 * This only applies for the $gameSwitches and $gameVariables functions of
 * value(id) and setValue(id, value). They do not apply to the other
 * $gameSwitches and $gameVariables functions.
 * 
 * ---
 *
 * ============================================================================
 * Features: Character Sprite Filename Tags
 * ============================================================================
 * 
 * For the files located inside of your project's /img/characters/ folder, if
 * the filenames themselves have specific "tags" in them, special properties
 * will be applied to them. These tags can be combined together with a few
 * exceptions.
 * 
 * Some of these are new to VisuStella MZ, while others are default to MZ.
 * 
 * ---
 * 
 *   !filename.png
 *   - Tag: !
 *   - Causes this character's sprite to align with the tile grid instead of
 *     being lifted a few pixels higher.
 *   - This is primarily used for things like doors, chests, and floor plates.
 *   - Default to RPG Maker MZ.
 * 
 * ---
 * 
 *   $filename.png
 *   - Tag: $
 *   - Causes this character's sprite to use the "big character" format.
 *   - Primarily used for sprites like the big monsters and such which only
 *     have 3x4 cells as opposed to 12x8 cells that regular sprite sheets have.
 *   - Cannot be combined with the [VS8] tag.
 *   - Default to RPG Maker MZ.
 * 
 * ---
 * 
 *   filename[Invisible].png
 *   - Tag: [Invisible] or [Inv]
 *   - This character's sprite will become invisible on the map screen in-game
 *     while almost everything else about it is visible.
 *   - This is used for those who wish to use sprite labels for things such as
 *     autorun and parallel events.
 * 
 * ---
 * 
 *   filename[VS8].png
 *   - Tag: [VS8]
 *   - Converts this sprite into a VisuStella-Style 8-Direction Sprite Sheet.
 *   - Refer to the section below.
 *   - Cannot be combined with the $ tag.
 * 
 * ---
 *
 * ============================================================================
 * Features: VisuStella-Style 8-Directional Sprite Sheets
 * ============================================================================
 *
 * This plugin provides support for the VisuStella-Style 8-Directional Sprite
 * Sheets, also know as VS8. VS8 sprite sheets offer support for walking
 * frames, dashing frames, carrying frames, and emotes.
 *
 * ---
 *
 * To designate a sprite sheet as VS8, simply add [VS8] to the filename.
 * Something like Actor1.png would become Actor1_[VS8].png.
 *
 * ---
 *
 * VS8 sprites are formatted as such. Each block below is a set of 3 frames.
 *
 * Walk Down    Walk DL     Dash Down   Dash DL
 * Walk Left    Walk DR     Dash Left   Dash DR
 * Walk Right   Walk UL     Dash Right  Dash UL
 * Walk Up      Walk UR     Dash Up     Dash UR
 *
 * Carry Down   Carry DL    Ladder      Emotes 3
 * Carry Left   Carry DR    Rope        Emotes 4
 * Carry Right  Carry UL    Emotes 1    Emotes 5
 * Carry Up     Carry UR    Emotes 2    Emotes 6
 *
 * ---
 *
 * Here are how each of the emote sets are grouped from left to right.
 *
 * Emotes 1: Item, Hmph, Victory
 * Emotes 2: Hurt, Kneel, Collapse
 * Emotes 3: !, ?, Music Note
 * Emotes 4: Heart, Anger, Sweat
 * Emotes 5: Cobweb, ..., Light Bulb
 * Emotes 6: Sleep0, Sleep1, Sleep2
 *
 * ---
 *
 * ============================================================================
 * Features: Weighted Random Movement
 * ============================================================================
 * 
 * When creating events to place on the map, you can determine what type of
 * autonomous movement the event will have. When selecting "Random", the event
 * will move randomly across the map.
 * 
 * However, with the way "Random" movement works with the RPG Maker MZ default
 * code, the event is more likely to hit a wall and then hug the said wall as
 * it maps laps around the map's outer borders making it feel very unnatural
 * for any player who's been on the map long enough.
 * 
 * This is where "Weighted Random Movement" comes in. It changes up the random
 * movement behavior to function where the farther the event is, the more
 * likely the event is to step back towards its "home" position (aka where it
 * spawned upon loading the map). This is so that a housewife NPC doesn't
 * suddenly wander off into the middle of an army's training grounds on the
 * same town map.
 * 
 * The event will stay closer to its home value depending on how high the
 * weight's value is. There are a number of ways to adjust the weighted value.
 * 
 * ---
 * 
 * Plugin Parameters > Movement > Event Movement > Random Move Weight
 * 
 * This Plugin Parameter setting allows you to set the default weight for all
 * events with "Random" autonomous movement. It is set at a default value of
 * 0.10 to give the event an understandable degree of freedom.
 * 
 * Lower numbers give events more freedom to move. Larger numbers will make the
 * events stick closer to home.
 * 
 * Change this value to 0 to disable it.
 * 
 * ---
 * 
 * You can customize this individually per event by using Notetags and/or
 * Comment Tags for the events.
 * 
 * <Random Move Weight: x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - If this tag is used on an event with random-type autonomous movement, then
 *   the event will stick closer to their home location (where they are located
 *   upon spawning on the map). How close they stick to their home location
 *   will depend on the weighted 'x' value.
 * - Replace 'x' with a number between 0 and 1. Numbers closer to 0 give the
 *   event more freedom when moving randomly while numbers closer to 1 cause
 *   the event to stick closer to their home position.
 * 
 * <True Random Move>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - If this tag is used on an event with random-type autonomous movement, then
 *   that event will ignore the effects of weighted randomized movement.
 * 
 * ---
 *
 * ============================================================================
 * Notetags and Comment Tags
 * ============================================================================
 *
 * The following are notetags that have been added through this plugin. These
 * notetags will not work with your game if this plugin is OFF or not present.
 *
 * Some of these are comment tags. Comment tags are used for events to mark and
 * affect individual event pages rather than the whole event.
 *
 * === Map Notetags ===
 *
 * The following notetags are used for maps only. While some of these options
 * are also available in the Plugin Parameters, some of these notetags extend
 * usage to specific maps marked by these notetags as well.
 *
 * ---
 *
 * <Diagonal Movement: On>
 * <Diagonal Movement: Off>
 *
 * - Used for: Map Notetags
 * - Turns on/off diagonal movement for those maps.
 * - If notetag isn't present, use Plugin Parameter setting.
 *
 * ---
 *
 * <type Allow Region: x>
 * <type Allow Region: x, x, x>
 *
 * <type Forbid Region: x>
 * <type Forbid Region: x, x, x>
 *
 * <type Dock Region: x>
 * <type Dock Region: x, x, x>
 *
 * - Used for: Map Notetags
 * - Replace 'type' with 'All', 'Walk', 'Player', 'Event', 'Vehicle', 'Boat',
 *   'Ship', or 'Airship'.
 * - 'Allow' notetag variants allow that type to pass through them no matter
 *   what other passability settings are in place.
 * - 'Forbid' notetag variants forbid that type from passing through at all.
 * - 'Dock' notetag variants allow vehicles to dock there. Boats and ships must
 *   face the region direction while airships must land directly on top.
 *
 * ---
 * 
 * <Map Load Common Event: x>
 * <Map Load Common Events: x, x, x>
 * 
 * - Used for: Map Notetags
 * - When this map is loaded, run the specified Common Events once available.
 *   - Does NOT trigger if you transfer to a different part of the same map.
 * - Replace 'x' with a number representing the ID of the Common Event you wish
 *   to reserve and run once ready.
 * 
 * ---
 *
 * <Save Event Locations>
 *
 * - Used for: Maps Notetags
 * - Saves the locations of all events on the map so that when you return to
 *   that map at a later point, the events will be in the position they were
 *   last in.
 *
 * ---
 * 
 * <Hide Player>
 * <Show Player>
 * 
 * - Used for: Map Notetags
 * - Forcefully hides or shows the player sprite. This is so you don't need to
 *   manually turn the setting on/off each time you enter a specific map.
 * - These settings will take priority over the event commands.
 * - If the player sprite is hidden, so are the player's followers.
 * - If the player sprite is visible, the player's followers will still depend
 *   on their settings.
 * - These notetags are mutually exclusive from each other.
 * 
 * ---
 * 
 * <Hide Followers>
 * <Show Followers>
 * 
 * - Used for: Map Notetags
 * - Forcefully hides or shows the player's followers. This is so you don't
 *   need to manually turn them on/off each time you enter a specific map.
 * - These settings will take priority over the event commands.
 * - These notetags are mutually exclusive from each other.
 * 
 * ---
 * 
 * === JavaScript Notetag: Map Effects ===
 * 
 * ---
 * 
 * <JS On Map Load>
 *  code
 *  code
 * </JS On Map Load>
 * 
 * - Used for: Map Notetags
 * - Replace 'code' with JavaScript code to run the moment the map finishes
 *   loading and before fading in.
 * 
 * ---
 * 
 * <JS On Map Exit>
 *  code
 *  code
 * </JS On Map Exit>
 * 
 * - Used for: Map Notetags
 * - Replace 'code' with JavaScript code to run the moment the player transfers
 *   to a different map and the screen completely fades out.
 * 
 * ---
 * 
 * === Page Comment Tags ===
 * 
 * The following comment tags are to be put inside of the pages of events,
 * troops, and common events for them to work!
 * 
 * ---
 * 
 * <Page Conditions>
 *   conditions
 *   conditions
 *   conditions
 * </Page Conditions>
 * 
 * - Used for: Map Event Page, Troop Page, and Common Event Page Comment Tags
 * - This allows you to create custom page conditions that utilize the
 *   Conditional Branch event command to see if the additional page conditions
 *   are met.
 * 
 * ---
 * 
 * <Conditions Met>
 * - Used for: Map Event Page, Troop Page, and Common Event Page Comment Tags
 * - If used between the <Page Conditions> and </Page Conditions> comment tag,
 *   upon reaching this part of event command list, the custom page conditions
 *   will be considered met.
 * 
 * ---
 * 
 * Example:
 * 
 * ◆Comment：<Page Conditions>
 * ◆If：Reid has equipped Potion Sword
 *   ◆Comment：If Reid has equipped the Potion Sword
 * ：       ：<Condition Met>
 *   ◆
 * ：End
 * ◆Comment：</Page Conditions>
 * 
 * If Reid has the "Potion Sword" weapon equipped, then the additional custom
 * page conditions are met and the event page will be present/active.
 * 
 * If this is a troop condition, the troop page event will activate.
 * 
 * If this is a common event, there will be a parallel common event active.
 * 
 * ---
 *
 * === Event and Event Page Notetags ===
 *
 * The following notetags have comment tag variants (with a few exceptions).
 * If a notetag is used for an event, it will affect the event constantly.
 * If a comment tag is used, it will only affect the page the comment tag is
 * on and only that page.
 *
 * ---
 *
 * <Activation Region: x>
 * <Activation Regions: x,x,x>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Allows this event to be remotely activated as long as the player is
 *   standing within a tile marked by a designated region.
 * - Replace 'x' with the regions you wish to remotely activate this event in.
 *   - Action Button: Player must press OK while being in the region.
 *   - Player/Event Touch: Player must step onto the region.
 *   - Autorun/Parallel: Player be in the region.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * - NOTE: This cannot be used with any other activation tags.
 *
 * ---
 *
 * <Activation Square: x>
 * <Activation Circle: x>
 * <Activation Delta: x>
 * <Activation Row: x>
 * <Activation Column: x>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Allows this event to be remotely activated as long as the player is
 *   within range of its activation type.
 * - Replace 'x' with a number stating the range in tiles.
 *   - Square: A square-shaped range with the event at the center.
 *   - Circle: A circle-shaped range with the event at the center.
 *   - Delta: A diamond-shaped range with the event at the center.
 *   - Row: Spans horizontally across the map. 'x' expands up and down.
 *   - Column: Spans vertically across the map. 'x' expands left and right.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * - NOTE: This cannot be used with any other activation tags.
 *
 * ---
 *
 * <Always Update Movement>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Events normally have to be within screen range for them to update their
 *   self movement. If this tag is present, the event is always updating.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Click Trigger>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Allows this event to activate upon being clicked on with the mouse.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Copy Event: Map x, Event y>
 * <Copy Event: x, y>
 *
 * <Copy Event: template>
 *
 * - Used for: Event Notetags ONLY
 * - Makes this event copy all of the event settings from a different event
 *   that can be found on a different map (as long as that map is registered
 *   inside of Plugin Parameters => Event Template Settings => Preloaded Maps).
 * - Replace 'x' with a number representing the copied event's Map ID.
 *   - If '0' is used for the Map ID, reference the current map.
 * - Replace 'y' with a number representing the copied event's Event ID.
 * - For the 'template' variant, replace 'template' with the name of the
 *   template made in Plugin Parameters => Event Template Settings =>
 *   Event Template List.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 *
 * ---
 * 
 * <Custom Z: x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Replace 'x' with a number value to determine the event sprite's Z value
 *   relative to the tilemap.
 * - For reference from rmmz_core.js:
 *   - 0 : Lower tiles
 *   - 1 : Lower characters
 *   - 3 : Normal characters
 *   - 4 : Upper tiles
 *   - 5 : Upper characters
 *   - 6 : Airship shadow
 *   - 7 : Balloon
 *   - 8 : Animation
 *   - 9 : Destination
 * - You can use numbers below 0 and above 9.
 *   - Values under 0 go below the tilemap.
 *   - Values above 9 go above everything else on the tilemap.
 *   - These values do NOT go below or above other screen objects that are
 *     NOT attached to the tilemap layer such as parallaxes or weather or
 *     windows because that's simply not how z-axis work with sprite layers.
 * 
 * ---
 * 
 * <Encounter Half Square: x>
 * <Encounter Half Circle: x>
 * <Encounter Half Delta: x>
 * <Encounter Half Row: x>
 * <Encounter Half Column: x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - If the player is within the 'x' area effect of this event, the random
 *   encounter rate will be halved.
 * - Replace 'x' with a number stating the range in tiles.
 *   - Square: A square-shaped range with the event at the center.
 *   - Circle: A circle-shaped range with the event at the center.
 *   - Delta: A diamond-shaped range with the event at the center.
 *   - Row: Spans horizontally across the map. 'x' expands up and down.
 *   - Column: Spans vertically across the map. 'x' expands left and right.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * 
 * Script Call Check:
 * 
 *   $isTileEncounterHalf(x, y)
 * 
 * - This can be used to check if a certain map tile (x, y) has an encounter
 *   rate halving effect on it.
 * - Returns a boolean (true or false) when used.
 * 
 * ---
 * 
 * <Encounter None Square: x>
 * <Encounter None Circle: x>
 * <Encounter None Delta: x>
 * <Encounter None Row: x>
 * <Encounter None Column: x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - If the player is within the 'x' area effect of this event, the random
 *   encounter rate will be suppressed completely.
 * - Replace 'x' with a number stating the range in tiles.
 *   - Square: A square-shaped range with the event at the center.
 *   - Circle: A circle-shaped range with the event at the center.
 *   - Delta: A diamond-shaped range with the event at the center.
 *   - Row: Spans horizontally across the map. 'x' expands up and down.
 *   - Column: Spans vertically across the map. 'x' expands left and right.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * 
 * Script Call Check:
 * 
 *   $isTileEncounterNone(x, y)
 * 
 * - This can be used to check if a certain map tile (x, y) has an encounter
 *   rate suppression effect on it.
 * - Returns a boolean (true or false) when used.
 * 
 * ---
 * 
 * <Erase if Encounter Half>
 * <Erase if Encounter None>
 * 
 * - Used for: Event Notetags ONLY
 * - Automatically erase this event if the player's party has an encounter half
 *   or encounter none effect, or if the event has spawned in an encounter half
 *   or encounter none area.
 * - This check only occurs in two situations: when the map is first loaded
 *   after being teleported into or when the player leaves a menu and returns
 *   back to the map.
 * - Events that have been erased due to this effect will NOT return even if
 *   the encounter half/none effect is removed while the player is still on the
 *   map. The event will return if the player exits the map and comes back.
 * 
 * ---
 * 
 * <Exit Reset Self Data>
 * 
 * - Used for: Event Notetags ONLY
 * - When the player leaves the current map, all Self Switches and Self
 *   Variables related to this event will be reset.
 * 
 * ---
 *
 * <Hitbox Left: x>
 * <Hitbox Right: x>
 * <Hitbox Up: x>
 * <Hitbox Down: x>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Replace 'x' with a number to extend the hitbox of the event by that many
 *   tiles towards the listed direction.
 * - Use multiples of this notetag to extend them to different directions.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Icon: x>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Replace 'x' with the Icon ID you wish to put above this event.
 * - This will not override any Icons designated to the ID through a
 *   Plugin Command.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Icon Buffer X: +x>
 * <Icon Buffer X: -x>
 *
 * <Icon Buffer Y: +x>
 * <Icon Buffer Y: -x>
 *
 * <Icon Buffer: +x, +y>
 * <Icon Buffer: -x, -y>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Allows you to adjust the positions of the icon on the envent by buffers.
 * - Replace 'x' and 'y' with the values to adjust the position buffers by.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Label: text>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Puts a label over the event's head displaying 'text'.
 * - Text codes can be used.
 *   - If text codes are used, avoid text codes that use < and > wrappers.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Label>
 * text
 * text
 * </Label>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Puts a label over the event's head displaying 'text'.
 * - This can display multiple lines.
 * - Text codes can be used.
 *   - You can use text codes with < and > wrappers.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Label Range: x>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Sets a range requirement for the player to be in order for the event's
 *   label to appear.
 * - Replace 'x' with a number value depicting the range in tiles.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * - If this tag is not used, refer to the default plugin parameter settings.
 *
 * ---
 * 
 * <Label Range Type: Square>
 * <Label Range Type: Circle>
 * <Label Range Type: Diamond>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Sets a range type for the label to appear visible for.
 *   - Square: A square-shaped range with the event at the center.
 *   - Circle: A circle-shaped range with the event at the center.
 *   - Diamond: A diamond-shaped range with the event at the center.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * - If this tag is not used, refer to the default plugin parameter settings.
 * 
 * ---
 *
 * <Label Offset X: +x>
 * <Label Offset X: -x>
 *
 * <Label Offset Y: +x>
 * <Label Offset Y: -x>
 *
 * <Label Offset: +x, +y>
 * <Label Offset: -x, -y>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Allows you to adjust the positions of the label on the envent by offsets.
 * - Replace 'x' and 'y' with the values to adjust the position offsets by.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 * 
 * <Label Hue Shift: +x>
 * <Label Hue Shift: -x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Changes the hue of the event label by +x or -x every frame.
 *   - Keep in mind that since this is changing hue, this will appear to have
 *     no effect if you are using black and white labels.
 *   - Use labels with text codes that add color to them like '\C[4]text'
 * - This only works with the sprite version of event labels and does not work
 *   with the legacy version.
 * 
 * ---
 * 
 * <Location X: +x>
 * <Location X: -x>
 * 
 * <Location Y: +x>
 * <Location Y: -x>
 * 
 * <Location: +x, +y>
 * <Location: +x, -y>
 * <Location: -x, +y>
 * <Location: -x, -y>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Adjusts the initial location of this event by +x and +y (or -x and -y).
 * - This allows you to stack events on top of each other or even move them to
 *   various places of the map.
 * - Replace 'x' with a number that represents the horizontal tiles to adjust
 *   the initial starting location by.
 * - Replace 'y' with a number that represents the vertical tiles to adjust
 *   the initial starting location by.
 * 
 * ---
 * 
 * <Mirror Sprite>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - The event sprite's visual appearance is mirrored.
 * 
 * ---
 * 
 * <Move Only Region: x>
 * <Move Only Regions: x,x,x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Sets the move range of this event to only the region(s) marked by the
 *   notetag(s) or comment tag(s).
 * - This will bypass terrain passability.
 * - This will not bypass event collision.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * 
 * ---
 *
 * <Move Synch Target: Player>
 *
 * <Move Synch Target: Event x>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Synchronizes the movement of this event with a target (either the player
 *   or another event). This event will only move whenever the synchronized
 *   target moves.
 * - For 'Event x' variant, replace 'x' with the ID of the event to synch to.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Move Synch Type: Random>
 * <Move Synch Type: Approach>
 * <Move Synch Type: Away>
 * <Move Synch Type: Custom>
 *
 * <Move Synch Type: Mimic>
 * <Move Synch Type: Reverse Mimic>
 *
 * <Move Synch Type: Mirror Horizontal>
 * <Move Synch Type: Mirror Vertical>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Choose the type of movement the event will have if it is synchronized to
 *   a target.
 *   - Random: Move to a random position.
 *   - Approach: Approaches target.
 *   - Away: Flees from target.
 *   - Custom: Follows a custom move route.
 *   - Mimic: Imitates the target's movement style.
 *   - Reverse Mimic: Does the opposite of the target's movement.
 *   - Mirror Horizontal: Moves as if a mirror is placed horizontally.
 *   - Mirror Vertical: Moves as if a mirror is placed vertically.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Move Synch Delay: x>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - If this tag is present, the event will wait a bit after each move before
 *   moving again.
 * - Replace 'x' with the number of movement instances in between.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 * 
 * <Move Synch Distance Opacity: x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Changes the opacity of the event based on the distance between it and its
 *   move synched target. Closer means more opaque. Further away means more
 *   transparent.
 * - Replace 'x' with a number representing the opacity change per pixel
 *   distance away. 'x' can use decimal values like 1.05 and 1.5.
 * 
 * ---
 * 
 * <Picture Filename: filename>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Applies a picture graphic from the /img/pictures/ folder of your project.
 * - This graphic will be on top of the character sprite but below the event
 *   icon sprite.
 *   - The picture priority will be the same as the event's priority.
 *   - If it is "below characters", the player can walk on top of it.
 *   - If it is "above characters", the player will behind it.
 *   - If it is "same as characters", the priority will be based on the
 *     current relative Y position. This also means, if the picture is big
 *     enough, it can clip into the top of tree tiles and such.
 * - Replace 'filename' with a filename from the game project's /img/pictures/
 *   folder. This is case sensitive. Do NOT include the file extension.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * 
 * ---
 * 
 * <Picture Type: Enemy>
 * <Picture Type: SV Enemy>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Used with <Picture Filename: filename> notetag.
 * - Will use /img/enemies/ or /img/sv_enemies/ instead of /img/pictures/ to
 *   grab a picture graphic from.
 * - Other picture graphic sprite related notetags will apply as normal.
 * 
 * ---
 * 
 * <Picture Max Size: x>
 * <Picture Scale: y%>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Used with <Picture Filename: filename> notetag.
 * - If the "Max Size" or "Scale" supplementary notetags are used, the picture
 *   graphic will be scaled proportionally to fit either the exact pixel size
 *   for "Max Size" or the "Scale" ratio.
 *   - Both the "Max Size" and "Scale" notetags require the "Filename" notetag.
 * - Replace 'x' with a number value representing the exact pixel size for the
 *   "Max Size" notetag.
 * - Replace 'y' with a number value representing the scale on which to shrink
 *   or enlarge the picture. 100% is normal size. 50% is half size. 200% is
 *   double size.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * 
 * ---
 *
 * <Picture Offset X: +x>
 * <Picture Offset X: -x>
 *
 * <Picture Offset Y: +x>
 * <Picture Offset Y: -x>
 *
 * <Picture Offset: +x, +y>
 * <Picture Offset: -x, -y>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Used with <Picture Filename: filename> notetag.
 * - Offsets the X and Y position of the event picture relative to the event
 *   sprite's own position.
 * - Replace 'x' and 'y' with numbers indicating the offset in pixels.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * 
 * ---
 * 
 * <Picture Wait Frames: x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Used with <Picture Filename: filename> notetag.
 * - Requires VisuMZ_4_AnimatedPictures!
 * - "Wait Frames" is used with VisuMZ's Animated Pictures plugin. This
 *   determines the delay inbetween frame changes.
 * - Replace 'x' with a number representing the amount of frames to wait
 *   inbetween frame changes.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * 
 * ---
 * 
 * <Playtest>
 * 
 * - Used for: Event Notetags.
 * - This does NOT work when it's in the Event Page Comment Tags.
 * - If this notetag is found in the event's notebox (NOT comments), then the
 *   event will only appear during a playtest session. It will not appear in a
 *   deployed game where the playtest flag is not on.
 * 
 * ---
 * 
 * <Random Move Weight: x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - If this tag is used on an event with random-type autonomous movement, then
 *   the event will stick closer to their home location (where they are located
 *   upon spawning on the map). How close they stick to their home location
 *   will depend on the weighted 'x' value.
 * - Replace 'x' with a number between 0 and 1. Numbers closer to 0 give the
 *   event more freedom when moving randomly while numbers closer to 1 cause
 *   the event to stick closer to their home position.
 * 
 * ---
 * 
 * <True Random Move>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - If this tag is used on an event with random-type autonomous movement, then
 *   that event will ignore the effects of weighted randomized movement.
 * 
 * ---
 *
 * <Save Event Location>
 *
 * - Used for: Event Notetags ONLY
 * - Saves the locations of the event on the map so that when you return to
 *   that map at a later point, the event will be in the position it was
 *   last in.
 *
 * ---
 *
 * <Hide Shadow>
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Hides the shadow for the event.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 * 
 * <Scale: x%>
 * 
 * <Scale X: x%>
 * <Scale Y: y%>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Changes the scale of the sprite to the designated size.
 * - For <Scale: x%> variant: replace 'x' with a number representing the
 *   scaling overall percentage to be used.
 * - For <Scale X: x%> variant, replace 'x' with a number representing the x
 *   factor for the horizontal scaling percentage to be used.
 * - For <Scale Y: y%> variant, replace 'y' with a number representing the y
 *   factor for the vertical scaling percentage to be used.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 * 
 * ---
 *
 * <Shadow Filename: filename>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Replaces the shadow graphic used with 'filename' found in the
 *   img/system/ project folder.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Sprite Offset X: +x>
 * <Sprite Offset X: -x>
 *
 * <Sprite Offset Y: +x>
 * <Sprite Offset Y: -x>
 *
 * <Sprite Offset: +x, +y>
 * <Sprite Offset: -x, -y>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Changes how much the event's sprite is visibly offset by.
 * - Replace 'x' and 'y' with numbers indicating the offset in pixels.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 *
 * <Step Pattern: Left to Right>
 * <Step Pattern: Right to Left>
 *
 * <Step Pattern: Spin Clockwise>
 * <Step Pattern: Spin CW>
 *
 * <Step Pattern: Spin CounterClockwise>
 * <Step Pattern: Spin CCW>
 * <Step Pattern: Spin AntiClockwise>
 * <Step Pattern: Spin ACW>
 *
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Changes the way the event animates if a tag is present.
 *   - Left to Right: Makes the event sprite's step behavior go from frame 0 to
 *     1 to 2, then back to 0 instead of looping backward.
 *   - Right to Left: Makes the event sprite's step behavior go from frame 2 to
 *     1 to 0, then back to 2 instead of looping forward.
 *   - Spin Clockwise: Makes the event sprite's step behavior spin CW.
 *   - Spin CounterClockwise: Makes the event sprite's step behavior spin CCW.
 * - If this is placed in a notetag, the effect will be present across
 *   all event pages used.
 * - If this is placed inside a page's comment, the effect will only occur
 *   if that event page is currently active.
 *
 * ---
 * 
 * <Tile Expand Up: x>
 * <Tile Expand Down: x>
 * <Tile Expand Left: x>
 * <Tile Expand Right: x>
 * 
 * - Used for: Event Notetags and Event Page Comment Tags
 * - Used for events with tile graphics. Expands the graphic up, down, left, or
 *   right from the spritesheet.
 *   - This does NOT expand the hitbox.
 * - The graphic will be anchored to the tile it's expanded from. This means
 *   even if you expanded downward, the actual event's position will still be
 *   the current event's X/Y coordinates. It's just grown more vertically and
 *   is still centered horizontally.
 * - This is primarily used to save on having to use too many events for tiles
 *   that expanded past 1x1 tile sizes.
 * 
 * ---
 *
 * ============================================================================
 * Plugin Commands
 * ============================================================================
 *
 * The following are Plugin Commands that come with this plugin. They can be
 * accessed through the Plugin Command event command.
 *
 * ---
 * 
 * === Auto Movement Plugin Commands ===
 * 
 * ---
 *
 * Auto Movement: Events
 * - Allow/stop events from auto movement.
 *
 *   Value:
 *   - Allow events to move automatically?
 *
 * ---
 * 
 * === Call Event Plugin Commands ===
 * 
 * ---
 *
 * Call Event: Remote Read
 * - Runs the page of a different event remotely.
 * - This will run the page of the target event on the CURRENT event.
 * - This means that any "This Event" commands will be applied to the event
 *   using this Plugin Command and NOT the target event that page data is being
 *   retrieved from.
 * - Think of it as the current event using the target called event as a
 *   Common Event ala how RPG Maker 2003 works (for those familiar with it).
 *
 *   Map ID:
 *   - Target event's map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the event to remotely run.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 *   Page ID:
 *   - The page of the remote event to run.
 *   - You may use JavaScript code.
 *
 * ---
 * 
 * Call Event: Same Event (Page #)
 * - Calls a different page of the same event.
 * - References the page number.
 * 
 *   Page ID:
 *   - The page of the same event to run.
 *   - You may use JavaScript code.
 * 
 * ---
 * 
 * Call Event: Same Event (Page Name)
 * - Calls a different page of the same event.
 * - Looks for <Page Name: string> comment tag.
 * 
 *   Page Name:
 *   - Searches the pages of the same event for comment tag:
 *     <Page Name: string>
 * 
 * ---
 * 
 * === Dash Plugin Commands ===
 * 
 * ---
 *
 * Dash Enable: Toggle
 * - Enable/Disable Dashing on maps.
 *
 *   Value:
 *   - What do you wish to change dashing to?
 *
 * ---
 * 
 * === Event Icon Plugin Commands ===
 * 
 * ---
 *
 * Event Icon: Change (Temporary)
 * - Change the icon that appears on an event.
 * - This change is temporary and resets upon new events.
 *
 *   Map ID:
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 *   Icon Index:
 *   - Icon index used for the icon.
 *   - You may use JavaScript code.
 *
 *   Buffer X:
 *   - How much to shift the X position by?
 *   - You may use JavaScript code.
 *
 *   Buffer Y:
 *   - How much to shift the Y position by?
 *   - You may use JavaScript code.
 *
 *   Blend Mode:
 *   - What kind of blend mode do you wish to apply to the icon sprite?
 *
 * ---
 *
 * Event Icon: Change (Forced)
 * - Change the icon that appears on an event.
 * - This change is forced and needs to be restored.
 *
 *   Map ID:
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 *   Icon Index:
 *   - Icon index used for the icon.
 *   - You may use JavaScript code.
 *
 *   Buffer X:
 *   - How much to shift the X position by?
 *   - You may use JavaScript code.
 *
 *   Buffer Y:
 *   - How much to shift the Y position by?
 *   - You may use JavaScript code.
 *
 *   Blend Mode:
 *   - What kind of blend mode do you wish to apply to the icon sprite?
 *
 * ---
 *
 * Event Icon: Delete
 * - Delete the icon that appears on an event.
 * - This will remain deleted and invisible for events.
 *
 *   Map ID:
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 * ---
 * 
 * Event Icon: Restore
 * - Restores a deleted or forced icon that appears on an event.
 * 
 *   Map ID: 
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 * 
 * ---
 * 
 * === Event Label Plugin Commands ===
 * 
 * ---
 *
 * Event Label: Refresh
 * - Refresh all Event Labels on screen.
 * - This is used to refresh page conditions for map changes that don't
 *   force a refresh.
 *
 * ---
 *
 * Event Label: Visible
 * - Change the visibility of Event Labels.
 *
 *   Visibility:
 *   - What do you wish to change visibility to?
 *
 * ---
 * 
 * === Event Location Plugin Commands ===
 * 
 * ---
 *
 * Event Location: Save
 * - Memorize an event's map location so it reappears there the next time the
 *   map is loaded.
 *
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 * ---
 *
 * Event Location: Delete
 * - Deletes an event's saved map location.
 * - The event will reappear at its default location.
 *
 *   Map ID:
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 *   
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 * ---
 *
 * Event Location: Create
 * - Creates a custom spawn location for a specific map's event so it appears
 *   there the next time the map is loaded.
 *
 *   Map ID:
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 *   X Coordinate:
 *   - The X coordinate of the event.
 *   - You may use JavaScript code.
 *
 *   Y Coordinate:
 *   - The Y coordinate of the event.
 *   - You may use JavaScript code.
 *
 *   Direction:
 *   - The direction the event will be facing.
 *
 *   Optional:
 *
 *     Page ID:
 *     - The page of the event to set the move route to.
 *     - You may use JavaScript code.
 *
 *     Move Route Index:
 *     - The point in the move route for this event to be at if the page ID
 *       matches the rest of the page conditions.
 *
 * ---
 * 
 * === Event Popup Plugin Commands ===
 * 
 * ---
 * 
 * Event Popup: Player
 * - Makes a centered event popup on the player sprite.
 * - Requires VisuMZ_1_MessageCore!
 * - Cannot be used in battle!
 * 
 *   Message Text:
 *   - Insert the text to be displayed.
 *   - Text codes can be used.
 * 
 *   Message Duration:
 *   - What is the frame duration of the event popup?
 *   - 60 frames = 1 second. You may use code.
 * 
 *   Popup Settings:
 *   - These settings let you adjust how the popup animates.
 *   - See "Popup Settings" section below.
 * 
 * ---
 * 
 * Event Popup: Follower
 * - Makes a centered event popup on target follower sprite.
 * - Requires VisuMZ_1_MessageCore!
 * - Cannot be used in battle!
 * 
 *   Follower Index:
 *   - Which follower index to play popup?
 *   - Index starts at 0.
 *   - You may use JavaScript code.
 * 
 *   Message Text:
 *   - Insert the text to be displayed.
 *   - Text codes can be used.
 * 
 *   Message Duration:
 *   - What is the frame duration of the event popup?
 *   - 60 frames = 1 second.
 *   - You may use code.
 * 
 *   Popup Settings:
 *   - These settings let you adjust how the popup animates.
 *   - See "Popup Settings" section below.
 * 
 * ---
 * 
 * Event Popup: Event
 * - Makes a centered event popup on target event sprite.
 * - Requires VisuMZ_1_MessageCore!
 * - Cannot be used in battle!
 * 
 *   Event ID:
 *   - The ID of the event to play popup on.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 * 
 *   Message Text:
 *   - Insert the text to be displayed.
 *   - Text codes can be used.
 * 
 *   Message Duration:
 *   - What is the frame duration of the event popup?
 *   - 60 frames = 1 second. You may use code.
 * 
 *   Popup Settings:
 *   - These settings let you adjust how the popup animates.
 *   - See "Popup Settings" section below.
 * 
 * ---
 * 
 * Event Popup: Target Tile
 * - Makes a centered event popup on target tile.
 * - Requires VisuMZ_1_MessageCore!
 * - Cannot be used in battle!
 * 
 *   Map Tile X:
 *   Map Tile Y:
 *   - The x/y coordinate of the map tile.
 *   - You may use JavaScript code.
 * 
 *   Message Text:
 *   - Insert the text to be displayed.
 *   - Text codes can be used.
 * 
 *   Message Duration:
 *   - What is the frame duration of the event popup?
 *   - 60 frames = 1 second. You may use code.
 * 
 *   Popup Settings:
 *   - These settings let you adjust how the popup animates.
 *   - See "Popup Settings" section below.
 * 
 * ---
 * 
 * Popup Settings
 * 
 *   Fade Settings:
 * 
 *     Fade In Duration:
 *     - How many frames does it take to fade in?
 *     - 60 frames = 1 second.
 * 
 *     Fade Out Duration:
 *     - How many frames does it take to fade out?
 *     - 60 frames = 1 second.
 * 
 *   Offset Settings:
 * 
 *     Starting Offset X:
 *     - Offsets the starting x position.
 *     - Negative: left. Positive: right.
 *     - You may use code.
 * 
 *     Starting Offset Y:
 *     - Offsets the starting y position. 
 *     - Negative: up. Positive: down.
 *     - You may use code.
 * 
 *     Ending Offset X:
 *     - Offsets the ending x position. 
 *     - Negative: left. Positive: right.
 *     - You may use code.
 * 
 *     Ending Offset Y:
 *     - Offsets the ending y position. 
 *     - Negative: up. Positive: down.
 *     - You may use code.
 * 
 *   Scaling Settings:
 * 
 *     Starting Scale X:
 *     - What is the starting scale x?
 *     - 0.0 = 0%, 0.5 = 50%, 1.0 = 100%
 *     - You may use code.
 * 
 *     Starting Scale Y:
 *     - What is the starting scale y?
 *     - 0.0 = 0%, 0.5 = 50%, 1.0 = 100%
 *     - You may use code.
 * 
 *     Ending Scale X:
 *     - What is the ending scale x?
 *     - 0.0 = 0%, 0.5 = 50%, 1.0 = 100%
 *     - You may use code.
 * 
 *     Ending Scale Y:
 *     - What is the ending scale y?
 *     - 0.0 = 0%, 0.5 = 50%, 1.0 = 100%
 *     - You may use code.
 * 
 *   Angle Settings:
 * 
 *     Starting Offset Angle:
 *     - What is the starting angle offset?
 *     - Use numbers between 0 and 360.
 *     - You may use code.
 * 
 *     Ending Offset Angle:
 *     - What is the ending angle offset?
 *     - Use numbers between 0 and 360.
 *     - You may use code.
 * 
 *   Misc Settings:
 * 
 *     Arc Peak:
 *     - This is the height of the popup's trajectory arc in pixels.
 *     - Positive: up. Negative: down.
 *     - You may use code.
 * 
 * ---
 * 
 * === Event Timer Plugin Commands ===
 * 
 * ---
 *
 * Event Timer: Change Speed
 * - Changes the timer frame decrease (or increase) speed.
 *
 *   Speed:
 *   - How many 1/60ths of a second does each frame increase or decrease by?
 *   - Negative decreases.
 *   - Positive increases.
 *   - JavaScript allowed.
 *
 * ---
 *
 * Event Timer: Expire Event Assign
 * - Sets a Common Event to run upon expiration.
 * - Bypasses the default code if one is set.
 *
 *   Common Event ID:
 *   - Select the Common Event to run upon the timer's expiration.
 *
 * ---
 *
 * Event Timer: Expire Event Clear
 * - Clears any set to expire Common Event and instead, run the default
 *   Game_Timer expiration code.
 *
 * ---
 *
 * Event Timer: Frames Gain
 * - Chooses how many frames, seconds, minutes, or hours are gained or lost for
 *   the event timer.
 *
 *   Frames:
 *   - How many 1/60ths of a second are gained/lost?
 *   - Positive for gain.
 *   - Negative for lost.
 *   - JavaScript allowed.
 *
 *   Seconds:
 *   - How many seconds are gained/lost?
 *   - Positive for gain.
 *   - Negative for lost.
 *   - JavaScript allowed.
 *
 *   Minutes:
 *   - How many minutes are gained/lost?
 *   - Positive for gain.
 *   - Negative for lost.
 *   - JavaScript allowed.
 *
 *   Hours:
 *   - How many hours are gained/lost?
 *   - Positive for gain.
 *   - Negative for lost.
 *   - JavaScript allowed.
 *
 * ---
 *
 * Event Timer: Frames Set
 * - Chooses how many frames, seconds, minutes, or hours are set for the event
 *   timer.
 *
 *   Frames:
 *   - Set frame count to this value.
 *   - Each frame is 1/60th of a second.
 *   - JavaScript allowed.
 *
 *   Seconds:
 *   - Set seconds to this value.
 *   - JavaScript allowed.
 *
 *   Minutes:
 *   - Set minutes to this value.
 *   - Each minute is 60 seconds.
 *   - JavaScript allowed.
 *
 *   Hours:
 *   - Set hours to this value.
 *   - Each hour is 60 minutes.
 *   - JavaScript allowed.
 *
 * ---
 *
 * Event Timer: Pause
 * - Pauses the current event timer, but does not stop it.
 *
 * ---
 *
 * Event Timer: Resume
 * - Resumes the current event timer from the paused state.
 *
 * ---
 * 
 * === Follower Control Plugin Commands ===
 * 
 * ---
 *
 * Follower: Set Global Chase
 * - Disables all followers from chasing the player or reenables it.
 *
 *   Chase:
 *   - Sets all followers to chase the player or not.
 *
 * ---
 *
 * Follower: Set Target Chase
 * - Disables target follower from chasing the player or reenables it.
 *
 *   Follower ID:
 *   - Select which follower ID to disable/reenable chasing for.
 *
 *   Chase:
 *   - Sets target follower to chase its target or not.
 *
 * ---
 *
 * Follower: Set Control
 * - Sets the event commands to target a follower when "Player" is selected as
 *   the target.
 *
 *   Follower ID:
 *   - Select which follower ID to control.
 *   - 0 is the player.
 *
 * ---
 *
 * Follower: Reset
 * - Resets all follower controls. Event Commands that target the "Player"
 *   return to normal and followers chase again.
 *
 * ---
 * 
 * === Global Switch Plugin Commands ===
 * 
 * ---
 * 
 * Global Switch: Get Self Switch A B C D
 * - Gets the current ON/OFF value from a Self Switch and stores it onto a
 *   Global Switch.
 * 
 *   Map ID:
 *   - The map the source map. Use 0 for current map.
 *   - You may use JavaScript code.
 * 
 *   Event ID:
 *   - The ID of the source event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 * 
 *   Letter:
 *   - Letter of the target event's Self Switch to obtain data from.
 * 
 *   -
 * 
 *   Target Switch ID:
 *   - The ID of the target switch.
 * 
 * ---
 * 
 * Global Switch: Get Self Switch ID
 * - Gets the current ON/OFF value from a Self Switch and stores it onto a
 *   Global Switch.
 * 
 *   Map ID:
 *   - The map the source map. Use 0 for current map.
 *   - You may use JavaScript code.
 * 
 *   Event ID:
 *   - The ID of the source event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 * 
 *   Switch ID:
 *   - The ID of the source switch.
 * 
 *   -
 * 
 *   Target Switch ID:
 *   - The ID of the target switch.
 * 
 * ---
 * 
 * === Global Variable Plugin Commands ===
 * 
 * ---
 * 
 * Global Variable: Get Self Variable ID
 * - Gets the current stored value from a Self Variable and stores it onto a
 *   Global Variable.
 * 
 *   Map ID:
 *   - The map the source map. Use 0 for current map.
 *   - You may use JavaScript code.
 * 
 *   Event ID:
 *   - The ID of the source event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 * 
 *   Variable ID:
 *   - The ID of the source variable.
 * 
 *   -
 * 
 *   Target Variable ID:
 *   - The ID of the target variable.
 * 
 * ---
 * 
 * === Morph Event Plugin Commands ===
 * 
 * ---
 *
 * Morph Event: Change
 * - Runs the page of a different event remotely.
 *
 *   Step 1:
 *
 *     Map ID:
 *     - Target event's map. Use 0 for current map.
 *     - You may use JavaScript code.
 *
 *     Event ID:
 *     - The ID of the target event.
 *     - Use 0 for current event.
 *     - You may use JavaScript code.
 *
 *   Step 2:
 *
 *     Template Name:
 *     - Name of the target event template to morph into.
 *     - Ignored if this is called "Untitled".
 *
 *     Map ID:
 *     - Target event's map. Use 0 for current map.
 *     - You may use JavaScript code.
 *
 *     Event ID:
 *     - The ID of the target event.
 *     - Use 0 for current event.
 *     - You may use JavaScript code.
 *
 *     Preserve Morph:
 *     - Is the morph effect preserved?
 *     - Or does it expire upon leaving the map?
 *
 * ---
 *
 * Morph Event: Remove
 * - Remove the morph status of an event.
 *
 *   Map ID:
 *   - Target event's map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the event to remotely run.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 *   Remove Preservation:
 *   - Also remove the preservation effect?
 *
 * ---
 * 
 * === Player Icon Plugin Commands ===
 * 
 * ---
 *
 * Player Icon: Change
 * - Change the icon that appears on on the player.
 *
 *   Icon Index:
 *   - Icon index used for the icon.
 *   - You may use JavaScript code.
 *
 *   Buffer X:
 *   - How much to shift the X position by?
 *   - You may use JavaScript code.
 *
 *   Buffer Y:
 *   - How much to shift the Y position by?
 *   - You may use JavaScript code.
 *
 *   Blend Mode:
 *   - What kind of blend mode do you wish to apply to the icon sprite?
 *
 * ---
 *
 * Player Icon: Delete
 * - Delete the icon that appears on the player.
 *
 * ---
 * 
 * === Player Movement Plugin Commands ===
 * 
 * ---
 * 
 * Player Movement: Control
 * - Enable or disable player control over the player character's movement.
 * 
 *   Enable?:
 *   - Let the player control where the player character moves?
 * 
 * ---
 * 
 * Player Movement: Diagonal
 * - Override settings to for player diagonal movement.
 * 
 *   Setting:
 *   - How do you want to change diagonal movement?
 *   - Default: Whatever the Map Uses
 *   - Forcefully Disable Diagonal Movement
 *   - Forcefully Enable Diagonal Movement
 * 
 * ---
 * 
 * === Self Data Plugin Commands ===
 * 
 * ---
 * 
 * Self Data: Reset All
 * - Reset the Self Switch and Self Variable data of all events within the
 *   specified map.
 * 
 *   Map ID:
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 * 
 * ---
 * 
 * === Self Switch Plugin Commands ===
 * 
 * ---
 *
 * Self Switch: A B C D
 * - Change the Self Switch of a different event.
 *
 *   Map ID:
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 *   Letter:
 *   - Letter of the target event's Self Switch to change.
 *
 *   Value:
 *   - What value do you want to set the Self Switch to?
 *
 * ---
 *
 * Self Switch: Switch ID
 * - Change the Self Switch of a different event.
 *
 *   Map ID:
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 *   Switch ID:
 *   - The ID of the target switch.
 *
 *   Value:
 *   - What value do you want to set the Self Switch to?
 *
 * ---
 * 
 * === Self Variable Plugin Commands ===
 * 
 * ---
 *
 * Self Variable: Variable ID
 * - Change the Self Variable of a different event.
 *
 *   Map ID:
 *   - The map the target map. Use 0 for current map.
 *   - You may use JavaScript code.
 *
 *   Event ID:
 *   - The ID of the target event.
 *   - Use 0 for current event.
 *   - You may use JavaScript code.
 *
 *   Variable ID:
 *   - The ID of the target variable.
 *
 *   Value:
 *   - What value do you want to set the Self Switch to?
 *
 * ---
 * 
 * === Shadow Visibility Plugin Commands ===
 * 
 * ---
 * 
 * Shadow Hide: Player
 * - Hides the visibility of the player sprite shadow.
 * 
 * ---
 * 
 * Shadow Hide: Followers
 * - Hides the visibility of follower sprite shadows.
 * 
 * ---
 * 
 * Shadow Hide: All Events
 * - Hides the visibility of all event sprite shadows.
 * 
 * ---
 * 
 * Shadow Show: Player
 * - Returns the visibility of the player sprite shadow.
 * - Does NOT override Plugin Parameter "Shadows > Show" if off.
 * 
 * ---
 * 
 * Shadow Show: Followers
 * - Returns the visibility of follower sprite shadows.
 * - Does NOT override Plugin Parameter "Shadows > Show" if off.
 * 
 * ---
 * 
 * Shadow Show: All Events
 * - Returns the visibility of all event sprite shadows.
 * - Does NOT override Plugin Parameter or <Hide Shadow> notetag.
 * 
 * ---
 * 
 * === Spawn Event Plugin Commands ===
 * 
 * ---
 *
 * Spawn Event: Spawn At X, Y
 * - Spawns desired event at X, Y location on the current map.
 *
 *   Step 1:
 *
 *     Template Name:
 *     - Name of the target event template to spawn as.
 *     - Ignored if this is called "Untitled".
 *
 *     Map ID:
 *     - Target event's map to be used as reference.
 *     - You may use JavaScript code.
 *
 *     Event ID:
 *     - The ID of the target event to be used as reference.
 *     - You may use JavaScript code.
 *
 *   Step 2:
 *
 *     X Coordinate:
 *     - Target Location to spawn at.
 *     - You may use JavaScript code.
 *
 *     Y Coordinate:
 *     - Target Location to spawn at.
 *     - You may use JavaScript code.
 *
 *     Check Event Collision:
 *     - Check collision with any other events and player?
 *
 *     Check Passability:
 *     - Check passability of the target location.
 *
 *     Preserve Spawn:
 *     - Is the spawned event preserved?
 *     - Or does it expire upon leaving the map?
 *
 *   Step 3:
 *
 *     Success Switch ID:
 *     - Target switch ID to record spawning success.
 *     - Ignore if ID is 0. OFF means failed. ON means success.
 *
 * ---
 *
 * Spawn Event: Spawn At Region
 * - Spawns desired event at a random region-marked location on the
 *   current map.
 *
 *   Step 1:
 *
 *     Template Name:
 *     - Name of the target event template to spawn as.
 *     - Ignored if this is called "Untitled".
 *
 *     Map ID:
 *     - Target event's map to be used as reference.
 *     - You may use JavaScript code.
 *
 *     Event ID:
 *     - The ID of the target event to be used as reference.
 *     - You may use JavaScript code.
 *
 *   Step 2:
 *
 *     Region ID(s):
 *     - Pick region(s) to spawn this event at.
 *
 *     Check Event Collision:
 *     - Check collision with any other events and player?
 *
 *     Check Passability:
 *     - Check passability of the target location.
 *
 *     Preserve Spawn:
 *     - Is the spawned event preserved?
 *     - Or does it expire upon leaving the map?
 *
 *   Step 3:
 *
 *     Success Switch ID:
 *     - Target switch ID to record spawning success.
 *     - Ignore if ID is 0. OFF means failed. ON means success.
 *
 * ---
 *
 * Spawn Event: Spawn At Terrain Tag
 * - Spawns desired event at a random terrain tag-marked location on the
 *   current map.
 *
 *   Step 1:
 *
 *     Template Name:
 *     - Name of the target event template to spawn as.
 *     - Ignored if this is called "Untitled".
 *
 *     Map ID:
 *     - Target event's map to be used as reference.
 *     - You may use JavaScript code.
 *
 *     Event ID:
 *     - The ID of the target event to be used as reference.
 *     - You may use JavaScript code.
 *
 *   Step 2:
 *
 *     Terrain Tag(s):
 *     - Pick terrain tag(s) to spawn this event at.
 *     - Insert numbers between 0 and 7.
 *
 *     Check Event Collision:
 *     - Check collision with any other events and player?
 *
 *     Check Passability:
 *     - Check passability of the target location.
 *
 *     Preserve Spawn:
 *     - Is the spawned event preserved?
 *     - Or does it expire upon leaving the map?
 *
 *   Step 3:
 *
 *     Success Switch ID:
 *     - Target switch ID to record spawning success.
 *     - Ignore if ID is 0. OFF means failed. ON means success.
 *
 * ---
 *
 * Spawn Event: Despawn Event ID
 * - Despawns the selected Event ID on the current map.
 *
 *   Event ID
 *   - The ID of the target event.
 *   - You may use JavaScript code.
 *
 * ---
 *
 * Spawn Event: Despawn At X, Y
 * - Despawns any spawned event(s) at X, Y location on the current map.
 *
 *   X Coordinate:
 *   - Target Location to despawn at.
 *   - You may use JavaScript code.
 *
 *   Y Coordinate:
 *   - Target Location to despawn at.
 *   - You may use JavaScript code.
 *
 * ---
 *
 * Spawn Event: Despawn Region(s)
 * - Despawns the selected Region(s) on the current map.
 *
 *   Region ID(s):
 *   - Pick region(s) and despawn everything inside it.
 *
 * ---
 *
 * Spawn Event: Despawn Terrain Tag(s)
 * - Despawns the selected Terrain Tags(s) on the current map.
 *
 *   Terrain Tag(s):
 *   - Pick terrain tag(s) and despawn everything inside it.
 *   - Insert numbers between 0 and 7.
 *
 * ---
 *
 * Spawn Event: Despawn Everything
 * - Despawns all spawned events on the current map.
 *
 * ---
 *
 * ============================================================================
 * Move Route Custom Commands
 * ============================================================================
 *
 * Some custom commands have been added to the "Set Movement Route" event
 * command. These can be accessed by pressing the "Script..." command and
 * typing in the following, which don't need to be in code form.
 *
 * Keep in mind that since these are custom additions and RPG Maker MZ does not
 * allow plugins to modify the editor, the "Preview" button will not factor in
 * the effects of these commands.
 * 
 * If you wish to use a value from a variable, insert $gameVariables.value(x)
 * or \V[x] in place of the x in any of the below.
 * 
 * If you wish to use a value from a self variable, insert \SelfVar[x] in place
 * of the x in any of the below. This will only draw from the current event. If
 * you wish to draw data from outside event self variables, we recommend you
 * use the \V[x] variant after using the Plugin Commands to draw data from them
 * for the best accuracy.
 *
 * ---
 * 
 * Animation: x
 * - Replace 'x' with the ID of the animation to play on moving unit.
 *
 * ---
 * 
 * Balloon: name
 * - Replace 'name' with any of the following to play a balloon on that the
 *   target moving unit.
 * - '!', '?', 'Music Note', 'Heart', 'Anger', 'Sweat', 'Cobweb', 'Silence',
 *   'Light Bulb', 'Sleep', 'User-Defined 1', 'User-Defined 2',
 *   'User-Defined 3', 'User-Defined 4', 'User-Defined 5'
 *    - Do NOT insert quotes.
 * - Examples:
 *   - Balloon: !
 *   - Balloon: Sleep
 *   - Balloon: Heart
 *
 * ---
 * 
 * Fade In: x
 * Fade Out: x
 * - Fades in/out the sprite's opacity.
 * - Fade In will continuously raise the opacity level until it reaches 255.
 * - Fade Out will continuously lower the opacity level until it reaches 0.
 * - Replace 'x' with the speed to fade in/out the sprite.
 * 
 * ---
 * 
 * Force Carry: On
 * Force Carry: Off
 * - For usage with the VS8 sprite sheet.
 * - Use ON to turn force carrying on.
 * - Use OFF to turn force carrying off.
 * - Sprites using the VS8 sprite sheet will also show the VS8 Carry frames.
 * 
 * ---
 * 
 * Force Dash: On
 * Force Dash: Off
 * - Use ON to turn force dashing on.
 * - Use OFF to turn force dashing off.
 * - Forces dashing will prompt the player or event to be in the dashing state.
 * - Sprites using the VS8 sprite sheet will also show the VS8 Dashing frames.
 * 
 * ---
 * 
 * Hug: Left
 * Hug: Right
 * - Causes the moving unit to hug the left/right side of the wall.
 *
 * ---
 * 
 * Index: x
 * - Replace 'x' with a number depicting the character index to change the
 *   moving unit's sprite to.
 *
 * ---
 * 
 * Index: +x
 * Index: -x
 * - Replace 'x' with the value to change the character index of the moving
 *   unit's sprite by.
 *
 * ---
 * 
 * Jump Forward: x
 * - Replace 'x' with the number of tiles for the unit to jump forward by.
 *
 * ---
 * 
 * Jump To: x, y
 * - Replace 'x' and 'y' with the coordinates for the unit to jump to.
 *
 * ---
 * 
 * Jump to Event: x
 * - Replace 'x' with the ID of the event for the unit to jump to.
 *
 * ---
 * 
 * Jump to Player
 * - Causes the moving unit to jump to the player.
 *
 * ---
 * 
 * Jump To Home
 * - Causes the event to jump to its home position.
 * - This only works on events, not player characters or followers.
 * 
 * ---
 * 
 * Move Lower Left Until Stop
 * Move Down Until Stop
 * Move Lower Right Until Stop
 * Move Left Until Stop
 * Move Right Until Stop
 * Move Upper Left Until Stop
 * Move Up Until Stop
 * Move Upper Right Until Stop
 * - Causes the moving unit to move that direction until it hits a stop.
 * - Events will stop moving before they make contact with the player.
 *
 * ---
 * 
 * Crash Move Lower Left Until Stop
 * Crash Move Down Until Stop
 * Crash Move Lower Right Until Stop
 * Crash Move Left Until Stop
 * Crash Move Right Until Stop
 * Crash Move Upper Left Until Stop
 * Crash Move Up Until Stop
 * Crash Move Upper Right Until Stop
 * - Causes the moving unit to move that direction until it hits a stop.
 * - Events can crash into the player and trigger an event.
 *
 * ---
 * 
 * Move To: x, y
 * - Replace 'x' and 'y' with the map coordinates to move the unit to through
 *   pathfinding.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 * - Events will go around the player.
 *
 * ---
 * 
 * Crash Move To: x, y
 * - Replace 'x' and 'y' with the map coordinates to move the unit to through
 *   pathfinding.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 * - Events can crash into the player and trigger an event.
 *
 * ---
 * 
 * Move to Event: x
 * - Replace 'x' with the ID of the event to move the unit to.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 * - Events will go around the player.
 *
 * ---
 * 
 * Crash Move to Event: x
 * - Replace 'x' with the ID of the event to move the unit to.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 * - Events can crash into the player and trigger an event.
 *
 * ---
 * 
 * Move to Player
 * - Moves the unit to the player.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 *
 * ---
 * 
 * Move to Home
 * - Moves the unit towards their home position on the map.
 * - This only works on events, not player characters or followers.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 * 
 * ---
 * 
 * Crash Move to Home
 * - Moves the unit towards their home position on the map.
 * - This only works on events, not player characters or followers.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 * - Events can crash into the player and trigger an event.
 * 
 * ---
 * 
 * Move Lower Left: x
 * Move Down: x
 * Move Lower Right: x
 * Move Left: x
 * Move Right: x
 * Move Upper Left: x
 * Move Up: x
 * Move Upper Right: x
 * - Replace 'x' with the number of times to move the unit by in the designated
 *   direction on the map.
 * - Events can crash into the player and trigger an event.
 *
 * ---
 * 
 * Opacity: x%
 * - Replace 'x' with the percentage to change the unit's sprite opacity to.
 *
 * ---
 * 
 * Opacity: +x
 * Opacity: -x
 * - Replace 'x' with the increment to change the unit's sprite opacity by.
 *
 * ---
 *
 * Pattern Lock: x
 * - Replace 'x' with the step pattern to lock the unit's sprite to.
 *
 * ---
 *
 * Pattern Unlock
 * - Removes pattern lock effect.
 *
 * ---
 * 
 * Pose: name
 * - If using a VS8 sprite, this will cause the unit to strike a pose.
 * - Replace 'name' with any the following:
 * - 'Item', 'Hmph', 'Victory', 'Hurt', 'Kneel', 'Collapse',
 *   '!', '?', 'Music Note', 'Heart', 'Anger', 'Sweat', 'Cobweb', 'Silence',
 *   'Light Bulb', 'Sleep'
 *    - Do NOT insert quotes.
 * - Examples:
 *   - Balloon: Item
 *   - Balloon: Victory
 *   - Balloon: ?
 *
 * ---
 * 
 * Step Toward: x, y
 * - Replace 'x' and 'y' for the desired coordinates for the unit to take one
 *   step towards.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 *
 * ---
 * 
 * Step Toward Event: x
 * - Replace 'x' with the ID of the event for the unit to take one step to.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 *
 * ---
 * 
 * Step Toward Player
 * - Causes event to take one step towards the player.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 *
 * ---
 * 
 * Step Toward Home
 * - Causes the event to take one step towards its home position.
 * - This only works on events, not player characters or followers.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 * 
 * ---
 * 
 * Step Away From: x, y
 * - Replace 'x' and 'y' for the desired coordinates for the unit to take one
 *   step away from.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 *
 * ---
 * 
 * Step Away From Event: x
 * - Replace 'x' with the ID of the event for the unit to take one step from.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 *
 * ---
 * 
 * Step Away From Player
 * - Causes event to take one step away from the player.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 *
 * ---
 * 
 * Step Away From Home
 * - Causes the event to take one step away from its home position.
 * - This only works on events, not player characters or followers.
 * - This uses RPG Maker MZ's pathfinding algorithm. It is not perfect so do
 *   not expect the most optimal results.
 * 
 * ---
 * 
 * Turn To: x, y
 * - Replace 'x' and 'y' for the coordinates to make the unit face towards.
 * - This supports 8 directional turning.
 *
 * ---
 * 
 * Turn to Event: x
 * - Replace 'x' with the ID of the event to turn the unit towards.
 * - This supports 8 directional turning.
 *
 * ---
 * 
 * Turn to Player
 * - Causes the unit to turn towards the player.
 * - This supports 8 directional turning.
 *
 * ---
 * 
 * Turn to Home
 * - Causes the event to turn towards its home position.
 * - This refers to the original position's X/Y on the map.
 * - The event will turn and face the tile that is its original X/Y location.
 * - This only works on events, not player characters or followers.
 * 
 * ---
 * 
 * Turn Away From: x, y
 * - Replace 'x' and 'y' for the coordinates to make the unit face away from.
 * - This supports 8 directional turning.
 *
 * ---
 * 
 * Turn Away From Event: x
 * - Replace 'x' with the ID of the event to turn the unit away from.
 * - This supports 8 directional turning.
 *
 * ---
 * 
 * Turn Away From Player
 * - Causes the unit to turn away from the player.
 * - This supports 8 directional turning.
 *
 * ---
 * 
 * Turn Away From Home
 * - Causes the event to turn away from its home position.
 * - This only works on events, not player characters or followers.
 * 
 * ---
 * 
 * Turn Lower Left
 * Turn Lower Right
 * Turn Upper Left
 * Turn Upper Right
 * - Causes the unit to turn to one of the diagonal directions.
 *
 * ---
 * 
 * Self Switch x: On
 * Self Switch x: Off
 * Self Switch x: Toggle
 * - Replace 'x' with 'A', 'B', 'C', 'D', or a <Self> Switch ID to adjust the
 *   unit's Self Switch.
 *
 * ---
 * 
 * Self Variable x: y
 * - Replace 'x' with a <Self> Variable ID to adjust the unit's Self Variable.
 * - Replace 'y' with a number value to set the Self Variable to.
 *
 * ---
 * 
 * Teleport To: x, y
 * - Replace 'x' and 'y' with the coordinates to instantly move the unit to.
 *
 * ---
 * 
 * Teleport to Event: x
 * - Replace 'x' with the ID of the event to instantly move the unit to.
 *
 * ---
 * 
 * Teleport to Player
 * - Instantly moves the unit to the player's location.
 *
 * ---
 * 
 * Teleport to Home
 * - Instantly teleports an event to its home position on the map.
 * - This only works on events, not player characters or followers.
 * 
 * ---
 * 
 * If none of the commands are detected above, then a script call will be ran.
 *
 * ---
 *
 * ============================================================================
 * Plugin Parameters: Event Label Settings
 * ============================================================================
 *
 * Event Labels are small windows created to display text over an event's head.
 * They're set up using the <Label> notetags and/or comment tags. Event Labels
 * are a great way to instantly relay information about the event's role to
 * the player.
 *
 * ---
 *
 * Event Labels
 * 
 *   Sprite Based?:
 *   - Use sprite-based labels instead of legacy-window version.
 *   - Legacy-window version will not be supported in future.
 *   - Sprite-based labels are more memory efficient and work better
 *     compatibility-wise.
 * 
 *   Mobile-Enabled?:
 *   - Enable event labels for mobile devices?
 * 
 *   Font Size:
 *   - The font size used for the Event Labels.
 * 
 *   Icon Size:
 *   - The size of the icons used in the Event Labels.
 * 
 *   Line Height:
 *   - The line height used for the Event Labels.
 * 
 *   Offset X:
 *   - Globally offset all labels horizontally by this amount.
 * 
 *   Offset Y:
 *   - Globally offset all labels vertically by this amount.
 * 
 *   Fade Speed:
 *   - Fade speed for labels.
 * 
 *   Visible Range:
 *   - Range the player has to be within the event to make its label visible.
 * 
 *     Range Type:
 *     - What do you want the default label visible range type?
 *       - Square
 *       - Diamond
 *       - Circle
 *
 * ---
 *
 * ============================================================================
 * Plugin Parameters: Event Icon Settings
 * ============================================================================
 *
 * Icons can be displayed over an event's head through the <Icon> notetags
 * and/or comment tags. These can be used for a variety of things such as
 * making them look like they're carrying an item or to indicate they have a
 * specific role.
 *
 * ---
 *
 * Event Icon
 * 
 *   Buffer X:
 *   - Default X position buffer for event icons.
 * 
 *   Buffer Y:
 *   - Default Y position buffer for event icons.
 * 
 *   Blend Mode:
 *   - Default blend mode for even icons.
 *     - 0 - Normal
 *     - 1 - Additive
 *     - 2 - Multiply
 *     - 3 - Screen
 *
 * ---
 *
 * ============================================================================
 * Plugin Parameters: Event Template Settings
 * ============================================================================
 *
 * Event Templates allow you to store specific maps and/or event data to bring
 * out on need while having a premade set base. They're similar to prefabs but
 * aren't things that can be altered individually as one setting for an event
 * template will serve as a blueprint for all of them that use them.
 *
 * Event Templates are used for the <Copy Event> notetags, the Morph Event and
 * Spawn Event Plugin Commands.
 *
 * ---
 *
 * Settings
 * 
 *   Preloaded Maps:
 *   - A list of all the ID's of the maps that will be preloaded to serve as
 *     template maps for this plugin.
 *
 * ---
 *
 * Templates
 * - A list of all the Event Templates used by this project. Used for notetags
 *   and Plugin Commands.
 * 
 *     Name:
 *     - Name of the template. It'll be used as anchor points for notetags and
 *       Plugin Commands.
 * 
 *     Map ID:
 *     - ID of the map the template event is stored on.
 *     - This will automatically add this ID to preloaded list.
 * 
 *     Event ID:
 *     - ID of the event the template event is based on.
 * 
 *     JavaScript:
 *       JS: Pre-Copy:
 *       JS: Post-Copy:
 *       JS: Pre-Morph:
 *       JS: Post-Morph:
 *       JS: Pre-Spawn:
 *       JS: Post-Spawn:
 *       - Code that's ran during certain circumstances.
 *       - The code will occur at the same time as the ones listed in the main
 *         Event Template Settings Plugin Parameters. However, the ones listed
 *         in these individual entries will only occur for these specific
 *         templates and only if the templates are used.
 *
 * ---
 *
 * JavaScript
 * 
 *   JS: Pre-Copy:
 *   JS: Post-Copy:
 *   JS: Pre-Morph:
 *   JS: Post-Morph:
 *   JS: Pre-Spawn:
 *   JS: Post-Spawn:
 *   - Code that's ran during certain circumstances.
 *   - These are global and are ran for all copies, morphs, and/or spawns.
 *
 * ---
 *
 * ============================================================================
 * Plugin Parameters: Movement Settings
 * ============================================================================
 *
 * These plugin parameters allow you to control how movement works in your
 * game, toggling it from 4-directional to 8-directional, setting up rules to
 * stop self-movement from events while an event or message is present, and
 * other aesthetics such as tilting the sprite while dashing, setting shadows
 * beneath the sprites, and allow for turning in place.
 * 
 * Shadows do NOT appear for sprites using a "!" as their leading filename
 * marker. These sprites are environmental and are considered "object"
 * characters by the RPG Maker MZ core scripts. They do not utilize character
 * shadows due.
 *
 * ---
 *
 * 8 Directional Movement
 * 
 *   Enable:
 *   - Allow 8-directional movement by default? Players can move diagonally.
 * 
 *   Strict Collision:
 *   - Enforce strict collission rules where the player must be able to pass
 *     both cardinal directions?
 * 
 *   Favor Horizontal:
 *   - Favor horizontal if cannot pass diagonally but can pass both
 *     horizontally and vertically?
 * 
 *   Slower Diagonals?
 *   - Enforce a slower movement speed when moving diagonally?
 * 
 *     Speed Multiplier
 *     - What's the multiplier to adjust movement speed when moving diagonally?
 *
 * ---
 *
 * Automatic Movement
 * 
 *   Stop During Events:
 *   - Stop automatic event movement while events are running.
 * 
 *   Stop During Messages:
 *   - Stop automatic event movement while a message is running.
 *
 * ---
 * 
 * Bitmap
 * 
 *   Smoothing:
 *   - Do you want to smooth or pixelate the map sprites?
 *   - Pixelating them is better for zooming and tilting.
 * 
 * ---
 *
 * Dash
 * 
 *   Dash Modifier:
 *   - Alters the dash speed modifier.
 * 
 *   Dash on Ladder?
 *   - Allow dashing while on a ladder or rope?
 * 
 *   Enable Dash Tilt?:
 *   - Tilt any sprites that are currently dashing?
 * 
 *     Tilt Left Amount:
 *     - Amount in radians when moving left (upper left, left, lower left).
 * 
 *     Tilt Right Amount:
 *     - Amount in radians when moving right (upper right, right, lower right).
 * 
 *     Tilt Vertical Amount:
 *     - Amount in radians when moving vertical (up, down).
 *
 * ---
 * 
 * Event Movement
 * 
 *   Random Move Weight:
 *   - Use numbers between 0 and 1.
 *   - Numbers closer to 1 stay closer to their home position.
 *   - 0 to disable it.
 * 
 *   Shift Y:
 *   - How many pixels should non-tile characters be shifted by?
 *   - Negative: up. Positive: down.
 * 
 * ---
 * 
 * Path Finding
 * 
 *   Mobile-Enabled?:
 *   - Enable diagonal pathfinding for mobile devices?
 * 
 * ---
 *
 * Shadows
 * 
 *   Show:
 *   - Show shadows on all events and player-related sprites.
 * 
 *   Default Filename:
 *   - Default filename used for shadows found in img/system/ folder.
 * 
 *   Shadow Z Layer:
 *   - What is the sprite Z layer used for the shadow sprites?
 *     - In-game layers are as follows:
 *     - 0 : Lower tiles
 *     - 1 : Lower characters
 *     - 3 : Normal characters
 *     - 4 : Upper tiles
 *     - 5 : Upper characters
 *     - 6 : Airship shadow
 *     - 7 : Balloon
 *     - 8 : Animation
 *     - 9 : Destination
 *
 * ---
 *
 * Turn in Place
 * 
 *   Enable:
 *   - When not dashing, player will turn in place before moving.
 *   - This only applies with keyboard inputs.
 * 
 *   Delay in Frames:
 *   - The number of frames to wait before moving.
 *
 * ---
 * 
 * Vehicle Speeds
 * 
 *   Boat Speed:
 *   - Allows you to adjust the base speed of the boat vehicle.
 * 
 *   Ship Speed:
 *   - Allows you to adjust the base speed of the ship vehicle.
 * 
 *   Airship Speed:
 *   - Allows you to adjust the base speed of the airship vehicle.
 * 
 * ---
 * 
 * Wall Bump
 * 
 *   Enable?:
 *   - Enable the sound effect to be played when bumping into a wall?
 * 
 * ---
 *
 * ============================================================================
 * Plugin Parameters: VisuStella 8-Dir Settings
 * ============================================================================
 *
 * These are settings for sprite sheets using the VS8 format.
 * For more information on the VS8 format, look in the help section above.
 *
 * ---
 *
 * Balloon Icon Settings
 * 
 *   Auto-Balloon Poses:
 *   - Automatically pose VS8 sprites when using balloon icons.
 * 
 *   Balloon Offset X:
 *   - Offset balloon icons on VS8 sprites by x pixels.
 * 
 *   Balloon Offset Y:
 *   - Offset balloon icons on VS8 sprites by y pixels.
 *
 * ---
 *
 * Icons
 * 
 *   Auto Buffer:
 *   - Automatically buffer the X and Y coordinates of VS8 sprites?
 * 
 *   Use Carry Pose:
 *   - Use the carry pose when moving with an icon overhead.
 *
 * ---
 *
 * ============================================================================
 * Plugin Parameters: Region Rulings
 * ============================================================================
 *
 * These settings allow you to decide the passability of the player, events,
 * and various vehicles through the usage of Regions.
 *
 * ---
 *
 * Allow Regions
 * 
 *   All Allow:
 *   Walk Allow:
 *   Player Allow:
 *   Event Allow:
 *   Vehicle Allow:
 *   Boat Allow:
 *   Ship Allow:
 *   Airship Allow:
 *   - Insert Region ID's where the affected unit type can enter.
 *   - Region ID's range from 0 to 255.
 *
 * ---
 *
 * Forbid Regions
 * 
 *   All Forbid:
 *   Walk Forbid:
 *   Player Forbid:
 *   Event Forbid:
 *   Vehicle Forbid:
 *   Boat Forbid:
 *   Ship Forbid:
 *   Airship Forbid:
 *   - Insert Region ID's where the affected unit type cannot enter.
 *   - Region ID's range from 0 to 255.
 *
 * ---
 *
 * Dock Regions
 * 
 *   Vehicle Dock:
 *   Boat Dock:
 *   Ship Dock:
 *   Airship Dock:
 *   - Insert Region ID's where the affected vehicle can dock
 *   - Region ID's range from 0 to 255.
 * 
 *   Only Region Dockable:
 *   - Vehicles are only able to dock at designated regions.
 *
 * ---
 *
 * ============================================================================
 * Plugin Parameters: Common Event on OK Button
 * ============================================================================
 *
 * These Plugin Parameters allow you to setup Common Events that activate using
 * Regions when pressing the OK button while standing on top of them or in
 * front of them. These let you create near universally interactable objects
 * using Regions, such as rivers to start up fishing events or locations to
 * places items on.
 *
 * ---
 *
 * Regions
 * 
 *   Regions 1 - 255:
 *   - Which Common Event does this region activate?
 *   - Use 0 to not activate any Common Events.
 *
 * ---
 *
 * Target Tile
 * 
 *   Target Tile:
 *   - Which tile should be checked for Common Event on OK Button?
 *     - Tile in front of player.
 *     - Tile player is standing on top of.
 *
 * ---
 *
 * ============================================================================
 * Plugin Parameters: Common Event on Touch
 * ============================================================================
 *
 * These Plugin Parameters allow you to setup Common Events that trigger when
 * stepping onto Region-marked tiles. These let you create custom effects that
 * will occur such as customized damage floors, traps, and/or events.
 * 
 * Areas marked with these regions will not allow random encounters to occur.
 * This is how RPG Maker works. Assuming you are not using plugins at all, by
 * putting on touch events all over the map, tiles with those on touch events
 * will not let random encounters trigger.
 *
 * ---
 *
 * Regions
 * 
 *   Regions 1 - 255:
 *   - Which Common Event does this region activate?
 *   - Use 0 to not activate any Common Events.
 *
 * ---
 *
 * ============================================================================
 * Plugin Parameters: Terrain Tag Settings
 * ============================================================================
 *
 * Terrain Tags are used in Database => Tilesets to mark certain tiles and
 * give them unique properties through terrain tags.
 *
 * ---
 *
 * Terrain Tag ID's
 * 
 *   Rope:
 *   - Which terrain tag number to use for ropes?
 *
 * ---
 *
 * ============================================================================
 * Terms of Use
 * ============================================================================
 *
 * 1. These plugins may be used in free or commercial games provided that they
 * have been acquired through legitimate means at VisuStella.com and/or any
 * other official approved VisuStella sources. Exceptions and special
 * circumstances that may prohibit usage will be listed on VisuStella.com.
 * 
 * 2. All of the listed coders found in the Credits section of this plugin must
 * be given credit in your games or credited as a collective under the name:
 * "VisuStella".
 * 
 * 3. You may edit the source code to suit your needs, so long as you do not
 * claim the source code belongs to you. VisuStella also does not take
 * responsibility for the plugin if any changes have been made to the plugin's
 * code, nor does VisuStella take responsibility for user-provided custom code
 * used for custom control effects including advanced JavaScript notetags
 * and/or plugin parameters that allow custom JavaScript code.
 * 
 * 4. You may NOT redistribute these plugins nor take code from this plugin to
 * use as your own. These plugins and their code are only to be downloaded from
 * VisuStella.com and other official/approved VisuStella sources. A list of
 * official/approved sources can also be found on VisuStella.com.
 *
 * 5. VisuStella is not responsible for problems found in your game due to
 * unintended usage, incompatibility problems with plugins outside of the
 * VisuStella MZ library, plugin versions that aren't up to date, nor
 * responsible for the proper working of compatibility patches made by any
 * third parties. VisuStella is not responsible for errors caused by any
 * user-provided custom code used for custom control effects including advanced
 * JavaScript notetags and/or plugin parameters that allow JavaScript code.
 *
 * 6. If a compatibility patch needs to be made through a third party that is
 * unaffiliated with VisuStella that involves using code from the VisuStella MZ
 * library, contact must be made with a member from VisuStella and have it
 * approved. The patch would be placed on VisuStella.com as a free download
 * to the public. Such patches cannot be sold for monetary gain, including
 * commissions, crowdfunding, and/or donations.
 *
 * ============================================================================
 * Credits
 * ============================================================================
 * 
 * If you are using this plugin, credit the following people in your game:
 * 
 * Team VisuStella
 * * Yanfly
 * * Arisu
 * * Olivia
 * * Irina
 *
 * ============================================================================
 * Changelog
 * ============================================================================
 * 
 * Version 1.66: August 17, 2026
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** New Plugin Commands added by Arisu:
 * *** Call Event: Same Event (Page #)
 * **** Calls a different page of the same event.
 * **** References the page number.
 * *** Call Event: Same Event (Page Name)
 * **** Calls a different page of the same event.
 * **** Looks for <Page Name: string> comment tag.
 * 
 * Version 1.65: May 18, 2026
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** New JavaScript notetags added by Arisu:
 * *** <JS On Map Load>
 * **** Replace 'code' with JavaScript code to run the moment the map finishes
 *      loading and before fading in.
 * *** <JS On Map Exit>
 * **** Replace 'code' with JavaScript code to run the moment the player
 *      transfers to a different map and the screen completely fades out.
 * 
 * Version 1.64: March 16, 2026
 * * Bug Fixes!
 * ** Click + hold movement no longer crashes when moving over events without
 *    any active pages. Fix made by Arisu.
 * 
 * Version 1.63: February 16, 2026
 * * Feature Update!
 * ** When moving by clicking and holding down the mouse button, the touch
 *    input will no longer lock onto any events with empty event lists or
 *    populated by just comments. Update made by Arisu.
 * 
 * Version 1.62: January 19, 2026
 * * Documentation Update!
 * ** Help file updated for new features.
 * ** New section added: Reference Switches and Reference Variables
 * *** Reference Switches and Reference Variables are added in version 1.62 of
 *     this plugin. These switches and variables allow you to reference them
 *     through strings when using script calls.
 * *** By simply naming your switch or variable ((Reference Name)), you can use
 *     that 'reference name' in a string to call them for script calls.
 * *** When referencing the strings in the script calls, case does not matter,
 *     which means you can use all capitals or all lower case and they'll still
 *     reference the same switch or variable.
 * **** Example: Switch 10 Name: ((Priscilla Joined))
 * ***** Script Call: $gameSwitches.value('Priscilla Joined')
 * ***** $gameSwitches.setValue('Priscilla Joined', true)
 * **** Variable 20 Name: Total ((Goblins Slain))
 * ***** $gameVariables.value('Goblins Slain')
 * ***** $gameVariables.setValue('Goblins Slain', 50)
 * *** Remember to put quotes around the name for the script call!
 * *** This only applies for the $gameSwitches and $gameVariables functions of
 *     value(id) and setValue(id, value). They do not apply to the other
 *     $gameSwitches and $gameVariables functions.
 * * New Features!
 * ** Added Reference Switches and Reference Variables
 * *** See Help section for more info about Reference Switches and Variables
 * ** New Plugin Commands added:
 * *** Shadow Hide: Player
 * *** Shadow Hide: Followers
 * *** Shadow Hide: All Events
 * **** Hides the visibility of the target sprite shadow.
 * *** Shadow Show: Player
 * *** Shadow Show: Followers
 * *** Shadow Show: All Events
 * **** Returns the visibility of target sprite shadow.
 * **** Does NOT override Plugin Parameter "Shadows > Show" if off.
 * **** Does NOT override <Hide Shadow> notetag.
 * 
 * Version 1.61: December 15, 2025
 * * Bug Fixes!
 * ** Fixed a bug where shadows would appear under lower-priority event sprites
 *    making usage of certain tiles awkward looking. This is corrected by the
 *    new Plugin Parameter. Fix made by Arisu.
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Feature!
 * ** New Plugin Parameter added by Arisu:
 * *** Parameters > Movement Settings > Shadows > Shadow Z Layer
 * **** What is the sprite Z layer used for the shadow sprites?
 * **** By default, this layer will now be 0.5 instead of 0.
 * * Feature Update!
 * ** If a event is made whose priority is "Below characters" and is a tile
 *    object (ie taking a sprite from the map tileset or a character sprite
 *    with "!" in front of the name), it will be automatically regulated to
 *    a custom Z layer of 0.
 * 
 * Version 1.60: August 29, 2024
 * * Bug Fixes!
 * ** Fixed a bug where events with large hitboxes do not work with crash move.
 *    Fix made by Arisu.
 * ** Fixed a bug where single-mode save games by Save Core would freeze after
 *    executed event movements. Fix made by Arisu.
 * * Documentation Update!
 * ** Help file updated for new features.
 * * Feature Update!
 * ** Event Labels will adjust their vertical position to the picture of any
 *    attached event picture if one is present. Update by Arisu.
 * * New Features!
 * ** New Notetags added by Arisu:
 * *** <Picture Type: Enemy>
 * *** <Picture Type: SV Enemy>
 * **** Will use /img/enemies/ or /img/sv_enemies/ instead of /img/pictures/ to
 *      grab a picture graphic from.
 * **** Other picture graphic sprite related notetags will apply as normal.
 * *** <Label Range Type: Square>
 * *** <Label Range Type: Circle>
 * *** <Label Range Type: Diamond>
 * **** Sets a range type for the label to appear visible for.
 * ** New Plugin Parameters added by Arisu:
 * *** Parameters > Event Label Settings > Visible Range > Range Type:
 * **** What do you want the default label visible range type?
 * 
 * Version 1.59: June 13, 2024
 * * Bug Fixes!
 * ** Added a cache check for character sprite tag names to reduce frame drops.
 *    Fix made by Arisu.
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** New notetags added by Arisu:
 * *** <Location X: +x>, <Location X: -x>
 * *** <Location Y: +y>, <Location Y: -y>
 * *** <Location: +x, +y>, <Location: +x, -y>
 * *** <Location: -x, +y>, <Location: -x, -y>
 * **** Adjusts the initial location of this event by +x and +y (or -x and -y).
 * **** This allows you to stack events on top of each other or even move them
 *      to various places of the map.
 * *** <Tile Expand Up: x>
 * *** <Tile Expand Down: x>
 * *** <Tile Expand Left: x>
 * *** <Tile Expand Right: x>
 * **** Used for events with tile graphics. Expands the graphic up, down, left,
 *      or right from the spritesheet.
 * **** This does NOT expand the hitbox.
 * **** The graphic will be anchored to the tile it's expanded from. This means
 *      even if you expanded downward, the actual event's position will still
 *      be the current event's X/Y coordinates. It's just grown more vertically
 *      and is still centered horizontally.
 * **** This is primarily used to save on having to use too many events for
 *      tiles that expanded past 1x1 tile sizes.
 * 
 * Version 1.58: May 16, 2024
 * * Documentation Update!
 * ** Added "Features: Character Sprite Filename Tags" section.
 * * New Features!
 * ** [Invisible] tag added to character sprite filenames.
 * *** If a character sprite's filename has [invisible] in it, it will become
 *     invisible on the map screen in-game while almost everything else about
 *     it is visible. This is used for those who wish to use sprite labels for
 *     things such as autorun and parallel events.
 * 
 * Version 1.57: March 14, 2024
 * * Documentation Update!
 * ** Help file updated for new features.
 * * Feature Update!
 * ** Plugin Command: "Event Icon: Delete" will now keep an event icon cleared
 *    until the newly added Plugin Command: "Event Icon: Restore" is used.
 *    Update made by Arisu.
 * ** Plugin Command: "Event Icon: Change" is now renamed to have "(Temporary)"
 *    after its name in order to clarify the temporary changes made to it.
 * * New Features!
 * ** New Plugin Command added by Arisu:
 * *** Event Icon: Event Icon: Change (Forced)
 * **** Change the icon that appears on an event.
 * **** This change is forced and needs to be restored.
 * *** Event Icon: Restore
 * **** Restores a deleted or forced icon that appears on an event.
 * 
 * Version 1.56: February 15, 2024
 * * Documentation Update!
 * ** Help file updated for new features.
 * * Feature Update!
 * ** Added fail safes for activation proximity notetags when loaded from past
 *    save files without Events and Movement Core installed. Added by Arisu.
 * * New Features!
 * ** New notetags added by Arisu:
 * *** <Encounter Half Square: x>
 * *** <Encounter Half Circle: x>
 * *** <Encounter Half Delta: x>
 * *** <Encounter Half Row: x>
 * *** <Encounter Half Column: x>
 * *** <Encounter None Square: x>
 * *** <Encounter None Circle: x>
 * *** <Encounter None Delta: x>
 * *** <Encounter None Row: x>
 * *** <Encounter None Column: x>
 * **** If the player is within the 'x' area effect of this event, the random
 *      encounter rate will be halved or suppressed completely depending on the
 *      notetag used.
 * **** These include script call checks.
 * *** <Erase if Encounter Half>
 * *** <Erase if Encounter None>
 * **** Automatically erase this event if the player's party has an encounter
 *      half or encounter none effect, or if the event has spawned in an
 *      encounter half or encounter none area.
 * **** This check only occurs in two situations: when the map is first loaded
 *      after being teleported into or when the player leaves a menu and
 *      returns back to the map.
 * **** Events that have been erased due to this effect will NOT return even if
 *      the encounter half/none effect is removed while the player is still on
 *      the map. The event will return if the player exits the map and comes
 *      back.
 * 
 * Version 1.55: December 14, 2023
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** New Plugin Commands added by Arisu:
 * *** Event Popup: Player
 * *** Event Popup: Follower
 * *** Event Popup: Event
 * *** Event Popup: Target Tile
 * **** Makes a centered event popup on the player sprite, target follower
 *      sprite, target event sprite, or target tile.
 * **** All of these new Plugin Commands require VisuMZ_1_MessageCore and
 *      cannot be used in battle.
 * 
 * Version 1.54: October 12, 2023
 * * Documentation Update!
 * ** Help file updated for new features.
 * ** Help file updated to reduce confusion:
 * *** Call Event: Remote Read
 * **** This will run the page of the target event on the current event.
 * **** This means that any "This Event" commands will be applied to the event
 *      using this Plugin Command and NOT the target event that page data is
 *      being retrieved from.
 * **** Think of it as the current event using the target called event as a
 *      Common Event ala how RPG Maker 2003 works (for those familiar with it).
 * * Feature Update!
 * ** Renamed "Call Event: Remote Activation" to "Call Event: Remote Read" to
 *    reduce confusion.
 * * Feature Update!
 * ** <Activation Radius: x> notetag is now defined as <Activation Delta: x>
 * *** 'Radius' variant will still work and function as 'Delta' but will no
 *     longer be listed in the help file as 'Radius'
 * *** This is changed to avoid confusion with the new notetag.
 * * New Features!
 * ** New notetag added by Arisu and sponsored by AndyL:
 * *** <Activation Circle: x>
 * **** A circle-shaped range with the event at the center.
 * **** 'x' represents the distance from the center.
 * 
 * Version 1.53: August 17, 2023
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** <Map Load Common Event: x>
 * ** <Map Load Common Events: x, x, x>
 * *** When this map is loaded, run the specified Common Events once available.
 * **** Does NOT trigger if you transfer to a different part of the same map.
 * 
 * Version 1.52: July 13, 2023
 * * Documentation Update!
 * ** Help file updated for new features.
 * ** Updated help file for <Label: text> notetags:
 * *** If text codes are used, avoid text codes that use < and > wrappers.
 * ** Updated help file for <Label> sandwich notetags:
 * *** You can use text codes with < and > wrappers.
 * * Feature Update!
 * ** Event labels now work properly with scaling sprites.
 * * New Features!
 * ** New notetag added by Arisu and sponsored by Anon:
 * *** <Label Hue Shift: +x>
 * *** <Label Hue Shift: -x>
 * **** Changes the hue of the event label by +x or -x every frame.
 * **** Keep in mind that since this is changing hue, this will appear to have
 *      no effect if you are using black and white labels.
 * **** Use labels with text codes that add color to them like '\C[4]text'
 * **** This only works with the sprite version of event labels and does not
 *      work with the legacy version.
 * 
 * Version 1.51: June 15, 2023
 * * Bug Fixes!
 * ** Provided a fail safe for plugins using the scaling options from this
 *    plugin but do not have scaling parameters identified. The scaling ratio
 *    should now default to 1.0. Fix made by Olivia.
 * * Feature Update!
 * ** Diagonal pathfinding is now improved as to not get stuck on tight corners
 *    on the map. Feature update made by Arisu.
 * 
 * Version 1.50: April 13, 2023
 * * Bug Fixes!
 * ** <Icon: x> should now update correctly when changing pages through self
 *    switches or other event conditions. Fix made by Arisu.
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** New Plugin Parameters added by Arisu:
 * *** Plugin Parameters > Event Labels > Mobile-Enabled?
 * *** Plugin Parameters > Movement > Pathfinding > Mobile-Enabled?
 * **** These settings allow you to enable or disable certain features when
 *      played on mobile devices for better performance.
 * 
 * Version 1.49: March 16, 2023
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** New Event Notetag and Comment Tags added by Arisu:
 * *** <Scale: x%>
 * *** <Scale X: x%>
 * *** <Scale Y: y%>
 * **** Changes the scale of the sprite to the designated size.
 * 
 * Version 1.48: January 20, 2023
 * * Feature Update!
 * ** <Move Synch> for certain types will also copy facing directions even if
 *    there are no tile movements (ie changing directions when pressed up
 *    against and obstacle). Update made by Arisu.
 * 
 * Version 1.47: November 10, 2022
 * * Feature Update!
 * ** If "Follower: Set Global Chase" is set to false, followers will no longer
 *    jump towards the player location when the player jumps. This does NOT
 *    apply to gather or location changing players. Followers will still have
 *    to synchronize their positions there regardless in order to maintain
 *    consistency. Update made by Olivia.
 * 
 * Version 1.46: September 29, 2022
 * * Bug Fixes!
 * ** Altered the self switch auto-reset timing to reduce errors. Fix by Arisu.
 * * Feature Update!
 * ** Added self-movement prevention whenever scenes are deactivated. Update
 *    made by Arisu.
 * 
 * Version 1.45: August 18, 2022
 * * Bug Fixes!
 * ** Fixed a bug that caused event labels with variables from refreshing
 *    properly. Fix made by Arisu.
 * 
 * Version 1.44: July 21, 2022
 * * Bug Fixes!
 * ** Fixed a problem that caused <Exit Reset Self Data> notetag to not work.
 *    Fix made by Arisu.
 * * Feature Update!
 * ** Diagonal pathfinding is now disabled when there are too many events on a
 *    map, causing extra collission checks. This value is set to 100 for the
 *    time being until we can figure out a better way to calculate diagonal
 *    pathfinding. Update made by Irina.
 * 
 * Version 1.43: July 14, 2022
 * * Bug Fixes!
 * ** Move to Player for events should no longer cause hang ups. Fix by Olivia.
 * * Documentation Update!
 * ** Help file updated for new features.
 * * Feature Update!
 * ** Added caching function for pathfinding when using touch movement for a
 *    smoother experience. When touch movement is held down, pathfinding will
 *    utilize the non-diagonal function for less resource consumption to
 *    prevent FPS frame drops. Update made by Arisu.
 * * New Features!
 * ** New notetag added by Arisu:
 * *** <Playtest>
 * **** If this notetag is found in the event's notebox (NOT comments), then
 *      the event will only appear during a playtest session. It will not
 *      appear in a deployed game where the playtest flag is not on.
 * 
 * Version 1.42: June 23, 2022
 * * Documentation Update!
 * ** Help file updated for new features.
 * ** Added to <Copy Event: x, y> notetag help:
 * *** - If '0' is used for the Map ID, reference the current map.
 * * Feature Update!
 * ** Default MZ behavior would have "below characters" trigger events with
 *    only comments lock out facing "same as characters" trigger events. This
 *    is now bypassed. Update made by Arisu.
 * ** The <Copy Event: mapID, eventID> notetags now allow usage of '0' for the
 *    mapID to reference the current map. Update made by Arisu.
 * ** <Save Event Location> should now work more efficiently. Update by Arisu.
 * ** Dashing animations for followers will no longer look weird after having
 *    gathered up and then proceeding to dash. Update made by Irina.
 * * New Features!
 * ** New event notetag added by Arisu:
 * *** <Exit Reset Self Data>
 * **** When the player leaves the current map, all Self Switches and Self
 *      Variables related to this event will be reset.
 * ** New Plugin Command added by Arisu and sponsored by Anon:
 * *** Self Data: Reset All
 * **** Reset the Self Switch and Self Variable data of all events within the
 *      specified map.
 * ** New Plugin Parameter added by Arisu and sponsored by Anon:
 * *** Plugin Params > Movement Settings > Dash > Dash on Ladder?
 * **** Allow dashing while on a ladder or rope?
 * 
 * Version 1.41: June 1, 2022
 * * Bug Fixes!
 * ** Parallel Process Common Events above 1000 should no longer crash the
 *    game. Bug fixed by Irina.
 * 
 * Version 1.40: May 19, 2022
 * * Bug Fixes!
 * ** Sprite Event Labels with distance properties will now work properly
 *    when changing from a non-met page condition to a met page condition.
 *    Fix made by Arisu.
 * 
 * Version 1.39: May 5, 2022
 * * Bug Fixes!
 * ** Save event location should now work properly with Set Event Location
 *    command. Fix made by Arisu.
 * ** Sprite Event Labels with distance properties will no longer be visible
 *    when constantly entering/exiting the Main Menu. Fix made by Arisu.
 * 
 * Version 1.38: April 28, 2022
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** New Plugin Parameter added by Arisu and sponsored by Archeia:
 * *** Plugin Parameters > Movement Settings > Event Movement > Shift Y
 * **** How many pixels should non-tile characters be shifted by?
 * ** New Notetags added by Arisu and sponsored by Archeia:
 * *** <Picture Filename: filename>
 * **** applies a picture graphic from the /img/pictures/ folder of your
 *      game project.
 * **** This graphic will be on top of the character sprite but below the event
 *      icon sprite.
 * **** The picture priority will be the same as the event's priority. If it is
 *      "below characters", the player can walk on top of it. If it is "above
 *      characters", the player will behind it. If it is "same as characters",
 *      the priority will be based on the current relative Y position.
 * *** <Picture Max Size: x>
 * *** <Picture Scale: y%>
 * **** If the "Max Size" or "Scale" supplementary notetags are used, the
 *      picture graphic will be scaled proportionally to fit either the exact
 *      pixel size for "Max Size" or the "Scale" ratio.
 * *** <Picture Offset: +x, +y>
 * *** <Picture Offset: -x, -y>
 * **** Offsets the X and Y position of the event picture relative to the event
 *      sprite's own position.
 * *** <Picture Wait Frames: x>
 * **** Requires VisuMZ_4_AnimatedPictures! "Wait Frames" is used with VisuMZ's
 *      Animated Pictures plugin. This determines the delay inbetween
 *      frame changes.
 * 
 * Version 1.37: March 24, 2022
 * * Documentation Update!
 * ** Added extra clarity to "Turn to Home" Movement Command.
 * *** This refers to the original position's X/Y on the map.
 * *** The event will turn and face the tile that is its original X/Y location.
 * 
 * Version 1.36: March 17, 2022
 * * Bug Fixes!
 * ** "Turn To Home" movement command now properly faces the home position.
 *    Fix made by Irina.
 * * Feature Update!
 * ** Plugin Commands now have separators for easier selection.
 * 
 * Version 1.35: March 3, 2022
 * * IMPORTANT! Compatibility Update!
 * ** Compatibility Update with RPG Maker MZ 1.4.4.
 * *** For some reason this update broke any saves made before 1.4.4 was
 *     updated and they cannot be loaded. The only way saves would load is if
 *     you made a safe after 1.4.4 was done. This should be fixed and saves
 *     made with 1.4.3 and before should now be working. Update made by Irina.
 * 
 * Version 1.34: February 17, 2022
 * * Documentation Update!
 * ** Help file updated for new features.
 * * Optimization Update!
 * ** Plugin should run more optimized.
 * * New Features!
 * ** Arisu has created new event notetag/comment tags:
 * *** <Custom Z: x>
 * **** Replace 'x' with a number value to determine the event sprite's Z value
 *      relative to the tilemap.
 * **** View the helpfile for more information.
 * *** <Mirror Sprite>
 * **** The event sprite's visual appearance is mirrored.
 * *** <Move Synch Distance Opacity: x>
 * **** Changes the opacity of the event based on the distance between it and
 *      its move synched target. Closer means more opaque. Further away means
 *      more transparent.
 * ** Irina has created a more memory efficient version of Event Labels.
 * *** Plugin Parameters > Event Label Settings > Sprite Based?
 * **** Use sprite-based labels instead of legacy-window version.
 * **** Legacy-window version will not be supported in future.
 * 
 * Version 1.33: February 3, 2022
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** New Notetags added by Arisu!
 * *** <Hide Player>
 * *** <Show Player>
 * **** Map Notetag. Forcefully hides or shows the player sprite. This is so
 *      you don't need to manually turn the setting on/off each time you enter
 *      a specific map.
 * *** <Hide Followers>
 * *** <Show Followers>
 * **** Map Notetag. Forcefully hides or shows the player's followers. This is
 *      so you don't need to manually turn them on/off each time you enter a
 *      specific map.
 * 
 * Version 1.32: January 20, 2022
 * * Bug Fixes!
 * ** Self Variable changes from custom move routes should no longer cause
 *    crashes. Fix made by Arisu.
 * ** Self Switch custom move route toggles should now work properly. Fix made
 *    by Arisu.
 * * Feature Update!
 * ** Better shadow tracking algorithm to remove any shadow twitching.
 *    Update made by Yanfly.
 * 
 * Version 1.31: January 6, 2022
 * * Optimization Update!
 * ** Plugin should run more optimized.
 * 
 * Version 1.30: November 25, 2021
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** Map Switches and Map Variables added by Arisu:
 * *** Map Switches are self-switches for maps. Instead of using <Self>, use
 *     <Map> in the Switch name to designate it as a Map Switch. The ON/OFF
 *     data for that Switch will vary depending on the map the player is
 *     currently on.
 * *** Map Variables are self-variables for maps. Instead of using <Self>, use
 *     <Map> in the Variable name to designate it as a Map Switch. The number
 *     data for that Variable will vary depending on the map the player is
 *     currently on.
 * *** Script Calls have been added for these features as well.
 * **** See help file for them.
 * 
 * Version 1.29: October 7, 2021
 * * Bug Fixes!
 * ** Same map event spawning should now work properly without the need to add
 *    the current map ID to the preloaded map array. Update made by Arisu.
 * 
 * Version 1.28: September 30, 2021
 * * Documentation Update!
 * ** Help file updated for new features.
 * * New Features!
 * ** New move route commands added by Arisu:
 * *** Jump to Home
 * *** Move to Home
 * *** Crash Move to Home
 * *** Step Toward Home
 * *** Step Away From Home
 * *** Turn to Home
 * *** Turn Away From Home
 * *** Teleport to Home
 * **** These only work on events. Their actions should be reflective of what
 *      their command names suggest.
 * 
 * Version 1.27: September 17, 2021
 * * Bug Fixes!
 * ** Fixed event spawn templates so that they can work properly with Common
 *    Events. Fix made by Arisu.
 * 
 * Version 1.26: September 3, 2021
 * * Bug Fixes!
 * ** "Step Towards Player" custom command should now work properly. Fix made
 *    by Arisu.
 * ** Having multiple region restriction notetags for a map will no longer
 *    cause others to lock out. Fix made by Arisu.
 * 
 * Version 1.25: July 30, 2021
 * * Bug Fixes!
 * ** Fixed a problem that caused the 'setSelfSwitchValue' and
 *    'setSelfVariableValue' functions to not work properly. Fix made by Irina.
 * 
 * Version 1.24: June 4, 2021
 * * Documentation Update!
 * ** Help file updated for new features.
 * ** Added extra clarification on which commands will go around the player
 *    character and which ones won't.
 * * New Move Route Custom Commands added by Arisu:
 * ** Crash Move (direction) Until Stop
 * ** Crash Move To: x, y
 * ** Crash Move To Event: x
 * *** These allow events to collide with the player character and trigger
 *     Event Touch events.
 * 
 * Version 1.23: May 21, 2021
 * * Bug Fixes!
 * ** Morphing by templates should no longer cause a crash. Fix made by Arisu.
 * 
 * Version 1.22: May 7, 2021
 * * Bug Fixes!
 * ** Plugin Commands for Event Label Visibility should now update without
 *    needing to take steps as per distance detection. Fix made by Arisu.
 * * Documentation Update!
 * ** Added clarity to "Common Event on Touch" Plugin Parameters.
 * *** Areas marked with these regions will not allow random encounters to
 *     occur. This is how RPG Maker works. Assuming you are not using plugins
 *     at all, by putting on touch events all over the map, tiles with those on
 *     touch events will not let random encounters trigger.
 * 
 * Version 1.21: March 12, 2021
 * * Bug Fixes!
 * ** Move until stop custom move routes should no longer cause crashes.
 *    Fix made by Arisu.
 * 
 * Version 1.20: February 26, 2021
 * * Bug Fixes!
 * ** Region Restrictions regarding Player Allow will no longer affect vehicle
 *    passability. Update made by Arisu.
 * 
 * Version 1.19: February 12, 2021
 * * Bug Fixes!
 * ** "Self Variable: Variable ID" plugin command's Map ID should now be able
 *    to use "0" to self reference the current map. Fix made by Olivia.
 * 
 * Version 1.18: February 5, 2021
 * * Bug Fixes!
 * ** Event icon plugin commands should now work properly. Fix made by Arisu.
 * * Documentation Update!
 * ** Added new "Features: Weighted Random Movement" section.
 * ** Help file updated for new features.
 * * New Features!
 * ** New Notetags added by Arisu:
 * *** <Random Move Weight: x>
 * **** If this tag is used on an event with random-type autonomous movement,
 *      then the event will stick closer to their home location (where they are
 *      located upon spawning on the map). How close they stick to their home
 *      location will depend on the weighted 'x' value.
 * *** <True Random Move>
 * **** If this tag is used on an event with random-type autonomous movement,
 *      then that event will ignore the effects of weighted randomized
 *      movement.
 * ** New Plugin Commands added by Arisu and sponsored by AndyL:
 * *** Event Timer: Change Speed
 * *** Event Timer: Expire Event Assign
 * *** Event Timer: Expire Event Clear
 * *** Event Timer: Frames Gain
 * *** Event Timer: Frames Set
 * *** Event Timer: Pause
 * *** Event Timer: Resume
 * **** The above Plugin Commands allow you to control the game timer better.
 * ** New Plugin Parameters added by Arisu:
 * *** Plugin Parameters > Movement > Event Movement > Random Move Weight
 * **** Use numbers between 0 and 1. Numbers closer to 1 stay closer to their
 *      home position.
 * 
 * Version 1.17: January 29, 2021
 * * Documentation Update!
 * ** Added "Do NOT insert quotes" to "Balloon: name" and "Pose: name".
 * ** Added Examples for extra clarification.
 * * Optimization Update!
 * ** When touch clicking an event on a map with multiple events, pathfinding
 *    will utilize the non-diagonal function for less resource consumption to
 *    prevent FPS frame drops. Fix made by Arisu.
 * 
 * Version 1.16: January 22, 2021
 * * Optimization Update!
 * ** When touch clicking multiple times on an impassable tile, pathfinding
 *    will utilize the non-diagonal function for less resource consumption to
 *    prevent FPS frame drops. Fix made by Arisu.
 * 
 * Version 1.15: January 1, 2021
 * * Bug Fixes!
 * ** Spawned events should now resume their automated self movement after
 *    being interacted with. Fix made by Yanfly.
 * * Documentation Update!
 * ** Help file updated for new features.
 * ** Help file updated for updated features.
 * * Feature Updates!
 * ** Collission checks for the Spawn Event Plugin Commands now account for
 *    the spawning event's Hitbox, too. Update made by Yanfly.
 * ** Spawn Event Plugin Commands adds a new parameter "Success Switch ID" to
 *    check if the spawning has been successful or not.
 * * New Features!
 * ** New Plugin Commands added by Yanfly!
 * *** Spawn Event: Spawn At Terrain Tag
 * *** Spawn Event: Despawn Terrain Tag(s)
 * **** These function similar to their region counterparts except they target
 *      terrain tags instead.
 * 
 * Version 1.14: December 18, 2020
 * * Bug Fixes!
 * ** Caching for event label positions now account for page index.
 *    Fix made by Yanfly.
 * * Documentation Update!
 * ** Added documentation for the new features!
 * * New Features!
 * ** New Plugin Commands added by Irina.
 * *** Follower: Set Global Chase
 * *** Follower: Set Target Chase
 * *** Follower: Set Control
 * *** Follower: Reset
 * **** These plugin commands allow you to change whether or not the followers
 *      will chase their intended targets and/or shift control over their
 *      movement route from the "Player" to the target follower.
 * 
 * Version 1.13: December 4, 2020
 * * Bug Fixes!
 * ** Caching for event label positions now account for one-screen maps.
 *    Fix made by Arisu.
 * 
 * Version 1.12: November 29, 2020
 * * Bug Fixes!
 * ** Click Triggers no longer work on erased events. Fix made by Arisu.
 * ** Erased events no longer have icons appear above their heads.
 *    Fix made by Arisu.
 * * Feature Update!
 * ** Initialization of the plugin's effects no only occur if the event's
 *    current page settings have been altered. Change made by Arisu.
 * * Optimization Update!
 * ** Plugin should run more optimized.
 * 
 * Version 1.11: November 15, 2020
 * * Bug Fixes!
 * ** Morph plugin command should no longer cause crashes. Fix made by Yanfly.
 * * Documentation Update!
 * ** Added documentation for the updated features!
 * * Feature Updates!
 * ** Updates to these Plugin Commands made by Yanfly:
 * *** Call Event: Remote Activation
 * *** Event Icon: Change
 * *** Event Icon: Delete
 * *** Event Location: Create
 * *** Event Location: Delete
 * *** Global Switch: Get Self Switch A B C D
 * *** Global Switch: Get Self Switch ID
 * *** Global Variable: Get Self Variable ID
 * *** Morph Event: Change
 * *** Morph Event: Remove
 * *** Self Switch: A B C D
 * *** Self Switch: Switch ID
 * *** Self Variable: Variable ID
 * **** All of the above Plugin Commands can now use 0 for their Event ID's in
 *      order to refer to the running event's ID value.
 * 
 * Version 1.10: November 1, 2020
 * * Bug Fixes!
 * ** Spawned Event preserve function now works properly. Fix made by Arisu.
 * 
 * Version 1.09: October 25, 2020
 * * Documentation Update
 * ** Added clarity on the notetags and comment tags on when their effects
 *    are present.
 * * Feature Update!
 * ** Event icons now have an unsmoothing property to them to make them
 *    look better. Update made by Irina.
 * 
 * Version 1.08: October 11, 2020
 * * Compatibility Update
 * ** Added failsafes for better compatibility.
 * 
 * Version 1.07: October 4, 2020
 * * Documentation Update!
 * ** Updated for the new features!
 * * Feature Update!
 * ** Data from deleted events will now be cleared and removed from maps if the
 *    events do not exist to prevent conflict with plugins from the VisuStella
 *    MZ library and other plugins. Feature added by Irina.
 * ** Move Route Custom Commands now support self variable values! If you wish
 *    to use a value from a self variable, insert \SelfVar[x] in place of the x
 *    in any of the below. This will only draw from the current event. If you 
 *    wish to draw data from outside event self variables, we recommend you
 *    use the \V[x] variant after using the Plugin Commands to draw data from
 *    them for the best accuracy.
 * * New Features!
 * ** New Plugin Parameter added by Yanfly!
 * *** Movement > Bitmap > Smoothing
 * **** Do you want to smooth or pixelate the map sprites? Pixelating them is
 *      better for zooming and tilting.
 * 
 * Version 1.06: September 27, 2020
 * * Bug Fixes!
 * ** Events & Movement Core no longer disables the Core Engine's Smart Event
 *    Collision plugin parameter. Fix made by Yanfly.
 * * Documentation Update!
 * ** Move Route Custom Commands updated with the new feature for inserting
 *    variable values.
 * * Feature Update!
 * ** Move Route Custom Commands now support $gameVariable.value(x) values.
 *    You can also just use \V[x] for variable values, too. Added by Irina.
 * 
 * Version 1.05: September 20, 2020
 * * Bug Fixes!
 * ** If player movement is disabled, mouse movement is disabled, too.
 *    Fix made by Arisu.
 * ** The region restriction notetags should be fixed and work again.
 *    Fix made by Arisu.
 * 
 * Version 1.04: September 13, 2020
 * * Feature Update!
 * * Some Move Route Custom Commands are updated to ignore spaces:
 * ** Jump To: x, y
 * ** Move To: x, y
 * ** Step Toward: x, y
 * ** Step Away From: x, y
 * ** Turn To: x, y
 * ** Turn Away From: x, y
 * ** Teleport To: x, y
 * *** These can now be written as x,y. There still needs to be a space between
 *     the : and x for parsing clarity, however.
 * *** Feature updated by Arisu with help from BlueMoon and Zeriab.
 * * New Features!
 * ** New 'Move Route Custom Commands' added by Arisu.
 * *** Fade In: x
 * *** Fade Out: x
 * *** Force Carry: On
 * *** Force Carry: Off
 * *** Force Dash: On
 * *** Force Dash: Off
 * ** New Plugin Commands added by Arisu.
 * *** Player Movement: Control
 * **** Enable or disable player control over the player character's movement.
 * *** Player Movement: Diagonal
 * **** Override settings to for player diagonal movement.
 * 
 * Version 1.03: September 6, 2020
 * * Bug Fixes!
 * ** Sleeping pose is now fixed and working! Fix made by Yanfly.
 * * Documentation Update!
 * ** Extended "Features: Self Switches and Variables" to explain how to use
 *    script calls to grab self switch information.
 * * New Features!
 * ** New Plugin Commands added by Yanfly:
 * *** Global Switch: Get Self Switch A B C D
 * *** Global Switch: Get Self Switch ID
 * *** Global Variable: Get Self Variable ID
 * **** These plugin commands allow you to transfer data stored in a self
 *      switch or Self Variable into a global switch or global variable.
 * 
 * Version 1.02: August 30, 2020
 * * Bug Fixes!
 * ** <Diagonal Movement: Off> notetag now works properly. Fix made by Yanfly.
 * ** Plugin Command "Event Label: Visible" now works properly. Fix made by
 *    Shaz.
 * ** Custom Move Route commands should now be working properly. Fix made by
 *    Shaz.
 * 
 * Version 1.01: August 23, 2020
 * * Bug Fixes!
 * ** Event Cache issues fixed upon loading a saved game. Fix made by Yanfly.
 *
 * Version 1.00: August 20, 2020
 * * Finished Plugin!
 *
 * ============================================================================
 * End of Helpfile
 * ============================================================================
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_AutoMove
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command AutoMoveEvents
 * @text Auto Movement: Events
 * @desc Allow/stop events from auto movement.
 *
 * @arg Value:str
 * @text Value
 * @type select
 * @option Allow
 * @value Allow
 * @option Stop
 * @value Stop
 * @option Toggle
 * @value Toggle
 * @desc Allow events to move automatically?
 * @default Allow
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_CallEvent
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command CallEvent
 * @text Call Event: Remote Read
 * @desc Runs the page of a different event remotely. This will run
 * the page of the target event on the CURRENT event.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc Target event's map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the event to remotely run. Use 0 for current event. You may use JavaScript code.
 * @default 0
 *
 * @arg PageId:eval
 * @text Page ID
 * @desc The page of the remote event to run.
 * You may use JavaScript code.
 * @default 1
 *
 * @ --------------------------------------------------------------------------
 *
 * @command CallEventSamePageNumber
 * @text Call Event: Same Event (Page #)
 * @desc Calls a different page of the same event.
 * References the page number.
 *
 * @arg PageId:eval
 * @text Page ID
 * @desc The page of the same event to run.
 * You may use JavaScript code.
 * @default 1
 *
 * @ --------------------------------------------------------------------------
 *
 * @command CallEventSamePageName
 * @text Call Event: Same Event (Page Name)
 * @desc Calls a different page of the same event.
 * Looks for <Page Name: string> comment tag.
 *
 * @arg PageName:str
 * @text Page Name
 * @desc Searches the pages of the same event for
 * comment tag: <Page Name: string>
 * @default string
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_DashEnable
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command DashEnableToggle
 * @text Dash Enable: Toggle
 * @desc Enable/Disable Dashing on maps.
 *
 * @arg Value:str
 * @text Value
 * @type select
 * @option Enable
 * @value Enable
 * @option Disable
 * @value Disable
 * @option Toggle
 * @value Toggle
 * @desc What do you wish to change dashing to?
 * @default Enable
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_EventIcon
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventIconChange
 * @text Event Icon: Change (Temporary)
 * @desc Change the icon that appears on an event.
 * This change is temporary and resets upon new events.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @parent MapId:eval
 * @desc The ID of the target event.  Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg IconIndex:eval
 * @text Icon Index
 * @desc Icon index used for the icon.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg IconBufferX:eval
 * @text Buffer X
 * @parent IconIndex:eval
 * @desc How much to shift the X position by?
 * You may use JavaScript code.
 * @default 0
 *
 * @arg IconBufferY:eval
 * @text Buffer Y
 * @parent IconIndex:eval
 * @desc How much to shift the Y position by?
 * You may use JavaScript code.
 * @default 12
 *
 * @arg IconBlendMode:num
 * @text Blend Mode
 * @parent IconIndex:eval
 * @type select
 * @option 0 - Normal
 * @value 0
 * @option 1 - Additive
 * @value 1
 * @option 2 - Multiply
 * @value 2
 * @option 3 - Screen
 * @value 3
 * @desc What kind of blend mode do you wish to apply to the icon sprite?
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventIconChangeForced
 * @text Event Icon: Change (Forced)
 * @desc Change the icon that appears on an event.
 * This change is forced and needs to be restored.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @parent MapId:eval
 * @desc The ID of the target event.  Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg IconIndex:eval
 * @text Icon Index
 * @desc Icon index used for the icon.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg IconBufferX:eval
 * @text Buffer X
 * @parent IconIndex:eval
 * @desc How much to shift the X position by?
 * You may use JavaScript code.
 * @default 0
 *
 * @arg IconBufferY:eval
 * @text Buffer Y
 * @parent IconIndex:eval
 * @desc How much to shift the Y position by?
 * You may use JavaScript code.
 * @default 12
 *
 * @arg IconBlendMode:num
 * @text Blend Mode
 * @parent IconIndex:eval
 * @type select
 * @option 0 - Normal
 * @value 0
 * @option 1 - Additive
 * @value 1
 * @option 2 - Multiply
 * @value 2
 * @option 3 - Screen
 * @value 3
 * @desc What kind of blend mode do you wish to apply to the icon sprite?
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventIconDelete
 * @text Event Icon: Delete
 * @desc Delete the icon that appears on an event.
 * This will remain deleted and invisible for events.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @parent MapId:eval
 * @desc The ID of the target event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventIconRestore
 * @text Event Icon: Restore
 * @desc Restores a deleted or forced icon that appears on an event.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @parent MapId:eval
 * @desc The ID of the target event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_EventLabel
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventLabelRefresh
 * @text Event Label: Refresh
 * @desc Refresh all Event Labels on screen.
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventLabelVisible
 * @text Event Label: Visible
 * @desc Change the visibility of Event Labels.
 *
 * @arg Visibility:str
 * @text Visibility
 * @type select
 * @option Visible
 * @value Visible
 * @option Hidden
 * @value Hidden
 * @option Toggle
 * @value Toggle
 * @desc What do you wish to change visibility to?
 * @default Visible
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_EventLocation
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventLocationSave
 * @text Event Location: Save
 * @desc Memorize an event's map location so it reappears there
 * the next time the map is loaded.
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the target event.
 * You may use JavaScript code.
 * @default 1
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventLocationCreate
 * @text Event Location: Create
 * @desc Creates a custom spawn location for a specific map's event
 * so it appears there the next time the map is loaded.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @parent MapId:eval
 * @desc The ID of the target event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg PosX:eval
 * @text X Coordinate
 * @parent MapId:eval
 * @desc The X coordinate of the event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg PosY:eval
 * @text Y Coordinate
 * @parent MapId:eval
 * @desc The Y coordinate of the event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg Direction:num
 * @text Direction
 * @parent MapId:eval
 * @type select
 * @option 1 - Lower Left
 * @value 1
 * @option 2 - Down
 * @value 2
 * @option 3 - Lower Right
 * @value 3
 * @option 4 - Left
 * @value 4
 * @option 6 - Right
 * @value 6
 * @option 7 - Upper Left
 * @value 7
 * @option 8 - Up
 * @value 8
 * @option 9 - Upper Right
 * @value 9
 * @desc The direction the event will be facing.
 * @default 2
 *
 * @arg Optional
 *
 * @arg PageId:eval
 * @text Page ID
 * @parent Optional
 * @desc The page of the event to set the move route to.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg MoveRouteIndex:eval
 * @text Move Route Index
 * @parent Optional
 * @desc The point in the move route for this event to be at
 * if the page ID matches the rest of the page conditions.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventLocationDelete
 * @text Event Location: Delete
 * @desc Deletes an event's saved map location.
 * The event will reappear at its default location.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the target event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_EventPopup
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command MsgPopupPlayer
 * @text Event Popup: Player
 * @desc Makes a centered event popup on the player sprite.
 * Requires VisuMZ_1_MessageCore! Cannot be used in battle!
 *
 * @arg MessageText:json
 * @text Message Text
 * @type note
 * @desc Insert the text to be displayed.
 * Text codes can be used.
 * @default "+\\LastGainObjQuantity\\LastGainObj"
 * 
 * @arg MsgDuration:eval
 * @text Message Duration
 * @parent MessageText:json
 * @desc What is the frame duration of the event popup?
 * 60 frames = 1 second. You may use code.
 * @default 60
 *
 * @arg PopupExtra:struct
 * @text Popup Settings
 * @type struct<PopupExtra>
 * @desc These settings let you adjust how the popup animates.
 * @default {"Fade":"","fadeInDuration:eval":"8","fadeOutDuration:eval":"8","Offset":"","startOffsetX:eval":"+0","startOffsetY:eval":"-48","endOffsetX:eval":"+0","endOffsetY:eval":"-96","Scale":"","startScaleX:eval":"0.8","startScaleY:eval":"0.8","endScaleX:eval":"0.8","endScaleY:eval":"0.8","Angle":"","startAngle:eval":"+0","endAngle:eval":"+0","Misc":"","Arc:eval":"+0"}
 *
 * @ --------------------------------------------------------------------------
 *
 * @command MsgPopupFollower
 * @text Event Popup: Follower
 * @desc Makes a centered event popup on target follower sprite.
 * Requires VisuMZ_1_MessageCore! Cannot be used in battle!
 *
 * @arg FollowerIndex:eval
 * @text Follower Index
 * @desc Which follower index to play popup?
 * Index starts at 0. You may use JavaScript code.
 * @default 0
 *
 * @arg MessageText:json
 * @text Message Text
 * @type note
 * @desc Insert the text to be displayed.
 * Text codes can be used.
 * @default "\\I[23]"
 * 
 * @arg MsgDuration:eval
 * @text Message Duration
 * @parent MessageText:json
 * @desc What is the frame duration of the event popup?
 * 60 frames = 1 second. You may use code.
 * @default 60
 *
 * @arg PopupExtra:struct
 * @text Popup Settings
 * @type struct<PopupExtra>
 * @desc These settings let you adjust how the popup animates.
 * @default {"Fade":"","fadeInDuration:eval":"8","fadeOutDuration:eval":"8","Offset":"","startOffsetX:eval":"+0","startOffsetY:eval":"-48","endOffsetX:eval":"+0","endOffsetY:eval":"-96","Scale":"","startScaleX:eval":"0.8","startScaleY:eval":"0.8","endScaleX:eval":"0.8","endScaleY:eval":"0.8","Angle":"","startAngle:eval":"+0","endAngle:eval":"+0","Misc":"","Arc:eval":"+0"}
 *
 * @ --------------------------------------------------------------------------
 *
 * @command MsgPopupEvent
 * @text Event Popup: Event
 * @desc Makes a centered event popup on target event sprite.
 * Requires VisuMZ_1_MessageCore! Cannot be used in battle!
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the event to play popup on.
 * Use 0 for current event. You may use JavaScript code.
 * @default 0
 *
 * @arg MessageText:json
 * @text Message Text
 * @type note
 * @desc Insert the text to be displayed.
 * Text codes can be used.
 * @default "Line1\nLine2"
 * 
 * @arg MsgDuration:eval
 * @text Message Duration
 * @parent MessageText:json
 * @desc What is the frame duration of the event popup?
 * 60 frames = 1 second. You may use code.
 * @default 60
 *
 * @arg PopupExtra:struct
 * @text Popup Settings
 * @type struct<PopupExtra>
 * @desc These settings let you adjust how the popup animates.
 * @default {"Fade":"","fadeInDuration:eval":"8","fadeOutDuration:eval":"8","Offset":"","startOffsetX:eval":"+0","startOffsetY:eval":"-48","endOffsetX:eval":"+0","endOffsetY:eval":"-96","Scale":"","startScaleX:eval":"0.8","startScaleY:eval":"0.8","endScaleX:eval":"0.8","endScaleY:eval":"0.8","Angle":"","startAngle:eval":"+0","endAngle:eval":"+0","Misc":"","Arc:eval":"+0"}
 *
 * @ --------------------------------------------------------------------------
 *
 * @command MsgPopupTargetTile
 * @text Event Popup: Target Tile
 * @desc Makes a centered event popup on target tile.
 * Requires VisuMZ_1_MessageCore! Cannot be used in battle!
 *
 * @arg TileX:eval
 * @text Map Tile X
 * @desc The x coordinate of the map tile.
 * You may use JavaScript code.
 * @default $gameMap.width() / 2
 *
 * @arg TileY:eval
 * @text Map Tile Y
 * @desc The y coordinate of the map tile.
 * You may use JavaScript code.
 * @default $gameMap.height() / 2
 *
 * @arg MessageText:json
 * @text Message Text
 * @type note
 * @desc Insert the text to be displayed.
 * Text codes can be used.
 * @default "\\I[87]"
 * 
 * @arg MsgDuration:eval
 * @text Message Duration
 * @parent MessageText:json
 * @desc What is the frame duration of the event popup?
 * 60 frames = 1 second. You may use code.
 * @default 60
 *
 * @arg PopupExtra:struct
 * @text Popup Settings
 * @type struct<PopupExtra>
 * @desc These settings let you adjust how the popup animates.
 * @default {"Fade":"","fadeInDuration:eval":"8","fadeOutDuration:eval":"8","Offset":"","startOffsetX:eval":"+0","startOffsetY:eval":"-24","endOffsetX:eval":"+0","endOffsetY:eval":"-24","Scale":"","startScaleX:eval":"0.8","startScaleY:eval":"0.8","endScaleX:eval":"0.8","endScaleY:eval":"0.8","Angle":"","startAngle:eval":"+0","endAngle:eval":"+0","Misc":"","Arc:eval":"+0"}
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_EventTimer
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventTimerExpireEvent
 * @text Event Timer: Expire Event Assign
 * @desc Sets a Common Event to run upon expiration.
 * Bypasses the default code if one is set.
 *
 * @arg CommonEventID:num
 * @text Common Event ID
 * @type common_event
 * @desc Select the Common Event to run upon the timer's expiration.
 * @default 1
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventTimerSpeed
 * @text Event Timer: Change Speed
 * @desc Changes the timer frame decrease (or increase) speed.
 *
 * @arg Speed:eval
 * @text Speed
 * @desc How many 1/60ths of a second does each frame increase or
 * decrease by? Negative decreases. Positive increases.
 * @default -1
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventTimerExpireClear
 * @text Event Timer: Expire Event Clear
 * @desc Clears any set to expire Common Event and instead,
 * run the default Game_Timer expiration code.
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventTimerFramesGain
 * @text Event Timer: Frames Gain
 * @desc Chooses how many frames, seconds, minutes, or hours
 * are gained or lost for the event timer.
 *
 * @arg Frames:eval
 * @text Frames
 * @desc How many 1/60ths of a second are gained/lost?
 * Positive for gain. Negative for lost. JavaScript allowed.
 * @default +0
 *
 * @arg Seconds:eval
 * @text Seconds
 * @desc How many seconds are gained/lost?
 * Positive for gain. Negative for lost. JavaScript allowed.
 * @default +0
 *
 * @arg Minutes:eval
 * @text Minutes
 * @desc How many minutes are gained/lost?
 * Positive for gain. Negative for lost. JavaScript allowed.
 * @default +0
 *
 * @arg Hours:eval
 * @text Hours
 * @desc How many hours are gained/lost?
 * Positive for gain. Negative for lost. JavaScript allowed.
 * @default +0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventTimerFramesSet
 * @text Event Timer: Frames Set
 * @desc Chooses how many frames, seconds, minutes, or hours
 * are set for the event timer.
 *
 * @arg Frames:eval
 * @text Frames
 * @desc Set frame count to this value.
 * Each frame is 1/60th of a second. JavaScript allowed.
 * @default 0
 *
 * @arg Seconds:eval
 * @text Seconds
 * @desc Set seconds to this value.
 * JavaScript allowed.
 * @default 0
 *
 * @arg Minutes:eval
 * @text Minutes
 * @desc Set minutes to this value.
 * Each minute is 60 seconds. JavaScript allowed.
 * @default 0
 *
 * @arg Hours:eval
 * @text Hours
 * @desc Set hours to this value.
 * Each hour is 60 minutes. JavaScript allowed.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventTimerPause
 * @text Event Timer: Pause
 * @desc Pauses the current event timer, but does not stop it.
 *
 * @ --------------------------------------------------------------------------
 *
 * @command EventTimerResume
 * @text Event Timer: Resume
 * @desc Resumes the current event timer from the paused state.
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_Follower
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command FollowerSetGlobalChase
 * @text Follower: Set Global Chase
 * @desc Disables all followers from chasing the player
 * or reenables it.
 *
 * @arg Chase:eval
 * @text Chase
 * @type boolean
 * @on Chase
 * @off Don't Chase
 * @desc Sets all followers to chase the player or not.
 * @default false
 *
 * @ --------------------------------------------------------------------------
 *
 * @command FollowerSetTargetChase
 * @text Follower: Set Target Chase
 * @desc Disables target follower from chasing the player
 * or reenables it.
 *
 * @arg FollowerID:eval
 * @text Follower ID
 * @desc Select which follower ID to disable/reenable chasing for.
 * @default 1
 *
 * @arg Chase:eval
 * @text Chase
 * @type boolean
 * @on Chase
 * @off Don't Chase
 * @desc Sets target follower to chase its target or not.
 * @default false
 *
 * @ --------------------------------------------------------------------------
 *
 * @command FollowerSetControl
 * @text Follower: Set Control
 * @desc Sets the event commands to target a follower when "Player"
 * is selected as the target.
 *
 * @arg FollowerID:eval
 * @text Follower ID
 * @desc Select which follower ID to control.
 * 0 is the player.
 * @default 1
 *
 * @ --------------------------------------------------------------------------
 *
 * @command FollowerReset
 * @text Follower: Reset
 * @desc Resets all follower controls. Event Commands that target
 * the "Player" return to normal and followers chase again.
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_GlobalSwitch
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SwitchGetSelfSwitchABCD
 * @text Global Switch: Get Self Switch A B C D
 * @desc Gets the current ON/OFF value from a Self Switch and
 * stores it onto a Global Switch.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the source map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the source event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg Letter:str
 * @text Letter
 * @type select
 * @option A
 * @value A
 * @option B
 * @value B
 * @option C
 * @value C
 * @option D
 * @value D
 * @desc Letter of the target event's Self Switch to obtain data from.
 * @default A
 *
 * @arg Break
 * @text -
 *
 * @arg TargetSwitchId:num
 * @text Target Switch ID
 * @type switch
 * @desc The ID of the target switch.
 * @default 1
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SwitchGetSelfSwitchID
 * @text Global Switch: Get Self Switch ID
 * @desc Gets the current ON/OFF value from a Self Switch and
 * stores it onto a Global Switch.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the source map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the source event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg SwitchId:num
 * @text Switch ID
 * @type switch
 * @desc The ID of the source switch.
 * @default 1
 *
 * @arg Break
 * @text -
 *
 * @arg TargetSwitchId:num
 * @text Target Switch ID
 * @type switch
 * @desc The ID of the target switch.
 * @default 1
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_GlobalVar
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command VariableGetSelfVariableID
 * @text Global Variable: Get Self Variable ID
 * @desc Gets the current stored value from a Self Variable and
 * stores it onto a Global Variable.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the source map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the source event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg VariableId:num
 * @text Variable ID
 * @type variable
 * @desc The ID of the source variable.
 * @default 1
 *
 * @arg Break
 * @text -
 *
 * @arg TargetVariableId:num
 * @text Target Variable ID
 * @type variable
 * @desc The ID of the target variable.
 * @default 1
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_MorphEvent
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command MorphEventTo
 * @text Morph Event: Change
 * @desc Runs the page of a different event remotely.
 *
 * @arg Step1
 * @text Step 1: To Be Changed
 *
 * @arg Step1MapId:eval
 * @text Map ID
 * @parent Step1
 * @desc Target event's map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg Step1EventId:eval
 * @text Event ID
 * @parent Step1
 * @desc The ID of the target event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg Step2
 * @text Step 2: Change Into
 *
 * @arg TemplateName:str
 * @text Template Name
 * @parent Step2
 * @desc Name of the target event template to morph into.
 * Ignored if this is called "Untitled".
 * @default Untitled
 *
 * @arg Step2MapId:eval
 * @text Map ID
 * @parent Step2
 * @desc Target event's map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg Step2EventId:eval
 * @text Event ID
 * @parent Step2
 * @desc The ID of the target event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg Step2Preserve:eval
 * @text Preserve Morph
 * @parent Step2
 * @type boolean
 * @on Preserve
 * @off Expires
 * @desc Is the morph effect preserved?
 * Or does it expire upon leaving the map?
 * @default true
 *
 * @ --------------------------------------------------------------------------
 *
 * @command MorphEventRemove
 * @text Morph Event: Remove
 * @desc Remove the morph status of an event.
 *
 * @arg MapId:eval
 * @text Map ID
 * @parent Step1
 * @desc Target event's map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @parent Step1
 * @desc The ID of the event to remove morph from. Use 0 for current event. You may use JavaScript code.
 * @default 0
 *
 * @arg RemovePreserve:eval
 * @text Remove Preservation
 * @parent Step2
 * @type boolean
 * @on Remove
 * @off Contain
 * @desc Also remove the preservation effect?
 * @default true
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_PlayerIcon
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command PlayerIconChange
 * @text Player Icon: Change
 * @desc Change the icon that appears on on the player.
 *
 * @arg IconIndex:eval
 * @text Icon Index
 * @desc Icon index used for the icon.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg IconBufferX:eval
 * @text Buffer X
 * @parent IconIndex:eval
 * @desc How much to shift the X position by?
 * You may use JavaScript code.
 * @default 0
 *
 * @arg IconBufferY:eval
 * @text Buffer Y
 * @parent IconIndex:eval
 * @desc How much to shift the Y position by?
 * You may use JavaScript code.
 * @default 12
 *
 * @arg IconBlendMode:num
 * @text Blend Mode
 * @parent IconIndex:eval
 * @type select
 * @option 0 - Normal
 * @value 0
 * @option 1 - Additive
 * @value 1
 * @option 2 - Multiply
 * @value 2
 * @option 3 - Screen
 * @value 3
 * @desc What kind of blend mode do you wish to apply to the icon sprite?
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command PlayerIconDelete
 * @text Player Icon: Delete
 * @desc Delete the icon that appears on the player.
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_PlayerMovement
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command PlayerMovementChange
 * @text Player Movement: Control
 * @desc Enable or disable player control over the player character's movement.
 *
 * @arg Enable:eval
 * @text Enable?
 * @type boolean
 * @on Enable
 * @off Disable
 * @desc Let the player control where the player character moves?
 * @default true
 *
 * @ --------------------------------------------------------------------------
 *
 * @command PlayerMovementDiagonal
 * @text Player Movement: Diagonal
 * @desc Override settings to for player diagonal movement.
 *
 * @arg Setting:str
 * @text Setting
 * @type select
 * @option Default: Whatever the Map Uses
 * @value default
 * @option Forcefully Disable Diagonal Movement
 * @value disable
 * @option Forcefully Enable Diagonal Movement
 * @value enable
 * @desc How do you want to change diagonal movement?
 * @default default
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_SelfData
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SelfDataResetAll
 * @text Self Data: Reset All
 * @desc Reset the Self Switch and Self Variable data of all events
 * within the specified map.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_SelfSwitch
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SelfSwitchABCD
 * @text Self Switch: A B C D
 * @desc Change the Self Switch of a different event.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the target event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg Letter:str
 * @text Letter
 * @type select
 * @option A
 * @value A
 * @option B
 * @value B
 * @option C
 * @value C
 * @option D
 * @value D
 * @desc Letter of the target event's Self Switch to change.
 * @default A
 *
 * @arg Break
 * @text -
 *
 * @arg Value:str
 * @text Value
 * @type select
 * @option ON
 * @value ON
 * @option OFF
 * @value OFF
 * @option Toggle
 * @value Toggle
 * @desc What value do you want to set the Self Switch to?
 * @default ON
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SelfSwitchID
 * @text Self Switch: Switch ID
 * @desc Change the Self Switch of a different event.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the target event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg SwitchId:num
 * @text Switch ID
 * @type switch
 * @desc The ID of the target switch.
 * @default 1
 *
 * @arg Break
 * @text -
 *
 * @arg Value:str
 * @text Value
 * @type select
 * @option ON
 * @value ON
 * @option OFF
 * @value OFF
 * @option Toggle
 * @value Toggle
 * @desc What value do you want to set the Self Switch to?
 * @default ON
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_SelfVar
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SelfVariableID
 * @text Self Variable: Variable ID
 * @desc Change the Self Variable of a different event.
 *
 * @arg MapId:eval
 * @text Map ID
 * @desc The map the target map. Use 0 for current map.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg EventId:eval
 * @text Event ID
 * @desc The ID of the target event. Use 0 for current event.
 * You may use JavaScript code.
 * @default 0
 *
 * @arg VariableId:num
 * @text Variable ID
 * @type variable
 * @desc The ID of the target variable.
 * @default 1
 *
 * @arg Break
 * @text -
 *
 * @arg Operation:str
 * @text Operation
 * @type select
 * @option = Set
 * @value =
 * @option + Add
 * @value +
 * @option - Subtract
 * @value -
 * @option * Multiply
 * @value *
 * @option / Divide
 * @value /
 * @option % Modulus
 * @value %
 * @desc Set the operation used.
 * @default =
 *
 * @arg Break2
 * @text -
 *
 * @arg Value:eval
 * @text Value
 * @desc Insert the value to modify the Self Variable by.
 * You may use JavaScript code.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_Shadow
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command ShadowHidePlayer
 * @text Shadow Hide: Player
 * @desc Hides the visibility of the player sprite shadow.
 * 
 * @ --------------------------------------------------------------------------
 *
 * @command ShadowHideFollowers
 * @text Shadow Hide: Followers
 * @desc Hides the visibility of follower sprite shadows.
 * 
 * @ --------------------------------------------------------------------------
 *
 * @command ShadowHideAllEvents
 * @text Shadow Hide: All Events
 * @desc Hides the visibility of all event sprite shadows.
 * 
 * @ --------------------------------------------------------------------------
 *
 * @command ShadowShowPlayer
 * @text Shadow Show: Player
 * @desc Returns the visibility of the player sprite shadow.
 * Does NOT override Plugin Parameter "Shadows > Show" if off.
 * 
 * @ --------------------------------------------------------------------------
 *
 * @command ShadowShowFollowers
 * @text Shadow Show: Followers
 * @desc Returns the visibility of follower sprite shadows.
 * Does NOT override Plugin Parameter "Shadows > Show" if off.
 * 
 * @ --------------------------------------------------------------------------
 *
 * @command ShadowShowAllEvents
 * @text Shadow Show: All Events
 * @desc Returns the visibility of all event sprite shadows.
 * Does NOT override Plugin Parameter or <Hide Shadow> notetag.
 * 
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_SpawnEvent
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SpawnEventAtXY
 * @text Spawn Event: Spawn At X, Y
 * @desc Spawns desired event at X, Y location on the current map.
 *
 * @arg Step1
 * @text Step 1: Spawned Event
 *
 * @arg TemplateName:str
 * @text Template Name
 * @parent Step1
 * @desc Name of the target event template to spawn as.
 * Ignored if this is called "Untitled".
 * @default Untitled
 *
 * @arg MapId:eval
 * @text Map ID
 * @parent Step1
 * @desc Target event's map to be used as reference.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg EventId:eval
 * @text Event ID
 * @parent Step1
 * @desc The ID of the target event to be used as reference.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg Step2
 * @text Step 2: Location
 *
 * @arg PosX:eval
 * @text X Coordinate
 * @parent Step2
 * @type combo
 * @option $gamePlayer.frontX()
 * @option $gamePlayer.backX()
 * @option Math.randomInt($gameMap.width())
 * @option 0
 * @desc Target Location to spawn at.
 * You may use JavaScript code.
 * @default $gamePlayer.frontX()
 *
 * @arg PosY:eval
 * @text Y Coordinate
 * @parent Step2
 * @type combo
 * @option $gamePlayer.frontY()
 * @option $gamePlayer.backY()
 * @option Math.randomInt($gameMap.height())
 * @option 0
 * @desc Target Location to spawn at.
 * You may use JavaScript code.
 * @default $gamePlayer.frontY()
 *
 * @arg Collision:eval
 * @text Check Event Collision
 * @parent Step2
 * @type boolean
 * @on Check
 * @off Ignore
 * @desc Check collision with any other events and player?
 * @default true
 *
 * @arg Passability:eval
 * @text Check Passability
 * @parent Step2
 * @type boolean
 * @on Check
 * @off Ignore
 * @desc Check passability of the target location.
 * @default true
 *
 * @arg Preserve:eval
 * @text Preserve Spawn
 * @parent Step2
 * @type boolean
 * @on Preserve
 * @off Expires
 * @desc Is the spawned event preserved?
 * Or does it expire upon leaving the map?
 * @default true
 *
 * @arg Step3
 * @text Step 3: Success Check
 *
 * @arg SuccessSwitchId:num
 * @text Success Switch ID
 * @parent Step3
 * @type switch
 * @desc Target switch ID to record spawning success.
 * Ignore if ID is 0. OFF means failed. ON means success.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SpawnEventAtRegion
 * @text Spawn Event: Spawn At Region
 * @desc Spawns desired event at a random region-marked location on the current map.
 *
 * @arg Step1
 * @text Step 1: Spawned Event
 *
 * @arg TemplateName:str
 * @text Template Name
 * @parent Step1
 * @desc Name of the target event template to spawn as.
 * Ignored if this is called "Untitled".
 * @default Untitled
 *
 * @arg MapId:eval
 * @text Map ID
 * @parent Step1
 * @desc Target event's map.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg EventId:eval
 * @text Event ID
 * @parent Step1
 * @desc The ID of the target event.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg Step2
 * @text Step 2: Location
 *
 * @arg Region:arraynum
 * @text Region ID(s)
 * @parent Step2
 * @type number[]
 * @min 0
 * @max 255
 * @desc Pick region(s) to spawn this event at.
 * @default ["1"]
 *
 * @arg Collision:eval
 * @text Check Event Collision
 * @parent Step2
 * @type boolean
 * @on Check
 * @off Ignore
 * @desc Check collision with any other events and player?
 * @default true
 *
 * @arg Passability:eval
 * @text Check Passability
 * @parent Step2
 * @type boolean
 * @on Check
 * @off Ignore
 * @desc Check passability of the target location.
 * @default true
 *
 * @arg Preserve:eval
 * @text Preserve Spawn
 * @parent Step2
 * @type boolean
 * @on Preserve
 * @off Expires
 * @desc Is the spawned event preserved?
 * Or does it expire upon leaving the map?
 * @default true
 *
 * @arg Step3
 * @text Step 3: Success Check
 *
 * @arg SuccessSwitchId:num
 * @text Success Switch ID
 * @parent Step3
 * @type switch
 * @desc Target switch ID to record spawning success.
 * Ignore if ID is 0. OFF means failed. ON means success.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SpawnEventAtTerrainTag
 * @text Spawn Event: Spawn At Terrain Tag
 * @desc Spawns desired event at a random terrain tag-marked location on the current map.
 *
 * @arg Step1
 * @text Step 1: Spawned Event
 *
 * @arg TemplateName:str
 * @text Template Name
 * @parent Step1
 * @desc Name of the target event template to spawn as.
 * Ignored if this is called "Untitled".
 * @default Untitled
 *
 * @arg MapId:eval
 * @text Map ID
 * @parent Step1
 * @desc Target event's map.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg EventId:eval
 * @text Event ID
 * @parent Step1
 * @desc The ID of the target event.
 * You may use JavaScript code.
 * @default 1
 *
 * @arg Step2
 * @text Step 2: Location
 *
 * @arg TerrainTags:arraynum
 * @text Terrain Tag(s)
 * @parent Step2
 * @type number[]
 * @min 0
 * @max 7
 * @desc Pick terrain tag(s) to spawn this event at.
 * Insert numbers between 0 and 7.
 * @default ["1"]
 *
 * @arg Collision:eval
 * @text Check Event Collision
 * @parent Step2
 * @type boolean
 * @on Check
 * @off Ignore
 * @desc Check collision with any other events and player?
 * @default true
 *
 * @arg Passability:eval
 * @text Check Passability
 * @parent Step2
 * @type boolean
 * @on Check
 * @off Ignore
 * @desc Check passability of the target location.
 * @default true
 *
 * @arg Preserve:eval
 * @text Preserve Spawn
 * @parent Step2
 * @type boolean
 * @on Preserve
 * @off Expires
 * @desc Is the spawned event preserved?
 * Or does it expire upon leaving the map?
 * @default true
 *
 * @arg Step3
 * @text Step 3: Success Check
 *
 * @arg SuccessSwitchId:num
 * @text Success Switch ID
 * @parent Step3
 * @type switch
 * @desc Target switch ID to record spawning success.
 * Ignore if ID is 0. OFF means failed. ON means success.
 * @default 0
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SpawnEventDespawnEventID
 * @text Spawn Event: Despawn Event ID
 * @desc Despawns the selected Event ID on the current map.
 *
 * @arg EventID:eval
 * @text Event ID
 * @type combo
 * @option $gameMap.firstSpawnedEventID()
 * @option $gameMap.lastSpawnedEventID()
 * @option 1001
 * @desc The ID of the target event.
 * You may use JavaScript code.
 * @default $gameMap.lastSpawnedEventID()
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SpawnEventDespawnAtXY
 * @text Spawn Event: Despawn At X, Y
 * @desc Despawns any spawned event(s) at X, Y location on the current map.
 *
 * @arg PosX:eval
 * @text X Coordinate
 * @parent Step2
 * @type combo
 * @option $gamePlayer.frontX()
 * @option $gamePlayer.backX()
 * @option Math.randomInt($gameMap.width())
 * @option 0
 * @desc Target Location to despawn at.
 * You may use JavaScript code.
 * @default $gamePlayer.frontX()
 *
 * @arg PosY:eval
 * @text Y Coordinate
 * @parent Step2
 * @type combo
 * @option $gamePlayer.frontY()
 * @option $gamePlayer.backY()
 * @option Math.randomInt($gameMap.height())
 * @option 0
 * @desc Target Location to despawn at.
 * You may use JavaScript code.
 * @default $gamePlayer.frontY()
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SpawnEventDespawnRegions
 * @text Spawn Event: Despawn Region(s)
 * @desc Despawns the selected Region(s) on the current map.
 *
 * @arg Region:arraynum
 * @text Region ID(s)
 * @parent Step2
 * @type number[]
 * @min 0
 * @max 255
 * @desc Pick region(s) and despawn everything inside it.
 * @default ["1"]
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SpawnEventDespawnTerrainTags
 * @text Spawn Event: Despawn Terrain Tag(s)
 * @desc Despawns the selected Terrain Tags(s) on the current map.
 *
 * @arg TerrainTags:arraynum
 * @text Terrain Tag(s)
 * @parent Step2
 * @type number[]
 * @min 0
 * @max 7
 * @desc Pick terrain tag(s) and despawn everything inside it.
 * Insert numbers between 0 and 7.
 * @default ["1"]
 *
 * @ --------------------------------------------------------------------------
 *
 * @command SpawnEventDespawnEverything
 * @text Spawn Event: Despawn Everything
 * @desc Despawns all spawned events on the current map.
 *
 * @ --------------------------------------------------------------------------
 *
 * @command Separator_End
 * @text -
 * @desc -
 *
 * @ --------------------------------------------------------------------------
 *
 * @ ==========================================================================
 * @ Plugin Parameters
 * @ ==========================================================================
 *
 * @param BreakHead
 * @text --------------------------
 * @default ----------------------------------
 *
 * @param EventsMoveCore
 * @default Plugin Parameters
 *
 * @param ATTENTION
 * @default READ THE HELP FILE
 *
 * @param BreakSettings
 * @text --------------------------
 * @default ----------------------------------
 *
 * @param Label:struct
 * @text Event Label Settings
 * @type struct<Label>
 * @desc Choose settings regarding the Event Labels.
 * @default {"FontSize:num":"22","IconSize:num":"26","LineHeight:num":"30","OffsetX:num":"0","OffsetY:num":"12","OpacitySpeed:num":"16","VisibleRange:num":"30"}
 *
 * @param Icon:struct
 * @text Event Icon Settings
 * @type struct<Icon>
 * @desc Choose settings regarding the Event Icons.
 * @default {"BufferX:num":"0","BufferY:num":"12","BlendMode:num":"0"}
 *
 * @param Template:struct
 * @text Event Template Settings
 * @type struct<Template>
 * @desc Choose settings regarding Event Templates.
 * @default {"Settings":"","PreloadMaps:arraynum":"[\"1\"]","Prefabs":"","List:arraystruct":"[]","JavaScript":"","PreCopyJS:func":"\"// Declare Constants\\nconst mapId = arguments[1];\\nconst eventId = arguments[2];\\nconst target = arguments[3];\\nconst player = $gamePlayer;\\n\\n// Perform Actions\\n\"","PostCopyJS:func":"\"// Declare Constants\\nconst mapId = arguments[1];\\nconst eventId = arguments[2];\\nconst target = arguments[3];\\nconst player = $gamePlayer;\\n\\n// Perform Actions\\n\"","PreMorphJS:func":"\"// Declare Constants\\nconst mapId = arguments[1];\\nconst eventId = arguments[2];\\nconst target = arguments[3];\\nconst player = $gamePlayer;\\n\\n// Perform Actions\\n\"","PostMorphJS:func":"\"// Declare Constants\\nconst mapId = arguments[1];\\nconst eventId = arguments[2];\\nconst target = arguments[3];\\nconst player = $gamePlayer;\\n\\n// Perform Actions\\n\"","PreSpawnJS:func":"\"// Declare Constants\\nconst mapId = arguments[1];\\nconst eventId = arguments[2];\\nconst target = arguments[3];\\nconst player = $gamePlayer;\\n\\n// Perform Actions\\n\"","PostSpawnJS:func":"\"// Declare Constants\\nconst mapId = arguments[1];\\nconst eventId = arguments[2];\\nconst target = arguments[3];\\nconst player = $gamePlayer;\\n\\n// Perform Actions\\n\""}
 *
 * @param EventBreak
 * @text --------------------------
 * @default ----------------------------------
 *
 * @param Movement:struct
 * @text Movement Settings
 * @type struct<Movement>
 * @desc Change the rules regarding movement in the game.
 * @default {"Dir8":"","EnableDir8:eval":"true","StrictCollision:eval":"true","FavorHorz:eval":"true","SlowerSpeed:eval":"false","DiagonalSpeedMultiplier:num":"0.85","AutoMove":"","StopAutoMoveEvents:eval":"true","StopAutoMoveMessages:eval":"true","Bitmap":"","BitmapSmoothing:eval":"false","Dash":"","DashModifier:num":"+1.0","EnableDashTilt:eval":"true","TiltLeft:num":"-0.15","TiltRight:num":"0.15","TiltVert:num":"0.05","EventMove":"","RandomMoveWeight:num":"0.10","Shadows":"","ShowShadows:eval":"true","DefaultShadow:str":"Shadow1","TurnInPlace":"","EnableTurnInPlace:eval":"false","TurnInPlaceDelay:num":"10","Vehicle":"","BoatSpeed:num":"4.0","ShipSpeed:num":"5.0","AirshipSpeed:num":"6.0"}
 *
 * @param VS8:struct
 * @text VisuStella 8-Dir Settings
 * @type struct<VS8>
 * @desc Choose settings regarding VisuStella 8-Directional Sprites.
 * @default {"Balloons":"","AutoBalloon:eval":"true","BalloonOffsetX:num":"0","BalloonOffsetY:num":"12","Icons":"","AutoBuffer:eval":"true","CarryPose:eval":"true"}
 *
 * @param MovementBreak
 * @text --------------------------
 * @default ----------------------------------
 *
 * @param Region:struct
 * @text Region Rulings
 * @type struct<Region>
 * @desc Choose settings regarding regions.
 * @default {"Allow":"","AllAllow:arraynum":"[]","WalkAllow:arraynum":"[]","PlayerAllow:arraynum":"[]","EventAllow:arraynum":"[]","VehicleAllow:arraynum":"[]","BoatAllow:arraynum":"[]","ShipAllow:arraynum":"[]","AirshipAllow:arraynum":"[]","Forbid":"","AllForbid:arraynum":"[]","WalkForbid:arraynum":"[]","PlayerForbid:arraynum":"[]","EventForbid:arraynum":"[]","VehicleForbid:arraynum":"[]","BoatForbid:arraynum":"[]","ShipForbid:arraynum":"[]","AirshipForbid:arraynum":"[]","Dock":"","VehicleDock:arraynum":"[]","BoatDock:arraynum":"[]","BoatDockRegionOnly:eval":"false","ShipDock:arraynum":"[]","ShipDockRegionOnly:eval":"false","AirshipDock:arraynum":"[]","AirshipDockRegionOnly:eval":"false"}
 *
 * @param RegionOk:struct
 * @text Common Event on OK Button
 * @parent Region:struct
 * @type struct<RegionCommonEvent>
 * @desc Set Common Events that activate upon pressing the
 * OK button while standing on top of designated regions.
 * @default {"Region1:num":"0","Region2:num":"0","Region3:num":"0","Region4:num":"0","Region5:num":"0","Region6:num":"0","Region7:num":"0","Region8:num":"0","Region9:num":"0","Region10:num":"0","Region11:num":"0","Region12:num":"0","Region13:num":"0","Region14:num":"0","Region15:num":"0","Region16:num":"0","Region17:num":"0","Region18:num":"0","Region19:num":"0","Region20:num":"0","Region21:num":"0","Region22:num":"0","Region23:num":"0","Region24:num":"0","Region25:num":"0","Region26:num":"0","Region27:num":"0","Region28:num":"0","Region29:num":"0","Region30:num":"0","Region31:num":"0","Region32:num":"0","Region33:num":"0","Region34:num":"0","Region35:num":"0","Region36:num":"0","Region37:num":"0","Region38:num":"0","Region39:num":"0","Region40:num":"0","Region41:num":"0","Region42:num":"0","Region43:num":"0","Region44:num":"0","Region45:num":"0","Region46:num":"0","Region47:num":"0","Region48:num":"0","Region49:num":"0","Region50:num":"0","Region51:num":"0","Region52:num":"0","Region53:num":"0","Region54:num":"0","Region55:num":"0","Region56:num":"0","Region57:num":"0","Region58:num":"0","Region59:num":"0","Region60:num":"0","Region61:num":"0","Region62:num":"0","Region63:num":"0","Region64:num":"0","Region65:num":"0","Region66:num":"0","Region67:num":"0","Region68:num":"0","Region69:num":"0","Region70:num":"0","Region71:num":"0","Region72:num":"0","Region73:num":"0","Region74:num":"0","Region75:num":"0","Region76:num":"0","Region77:num":"0","Region78:num":"0","Region79:num":"0","Region80:num":"0","Region81:num":"0","Region82:num":"0","Region83:num":"0","Region84:num":"0","Region85:num":"0","Region86:num":"0","Region87:num":"0","Region88:num":"0","Region89:num":"0","Region90:num":"0","Region91:num":"0","Region92:num":"0","Region93:num":"0","Region94:num":"0","Region95:num":"0","Region96:num":"0","Region97:num":"0","Region98:num":"0","Region99:num":"0","Region100:num":"0","Region101:num":"0","Region102:num":"0","Region103:num":"0","Region104:num":"0","Region105:num":"0","Region106:num":"0","Region107:num":"0","Region108:num":"0","Region109:num":"0","Region110:num":"0","Region111:num":"0","Region112:num":"0","Region113:num":"0","Region114:num":"0","Region115:num":"0","Region116:num":"0","Region117:num":"0","Region118:num":"0","Region119:num":"0","Region120:num":"0","Region121:num":"0","Region122:num":"0","Region123:num":"0","Region124:num":"0","Region125:num":"0","Region126:num":"0","Region127:num":"0","Region128:num":"0","Region129:num":"0","Region130:num":"0","Region131:num":"0","Region132:num":"0","Region133:num":"0","Region134:num":"0","Region135:num":"0","Region136:num":"0","Region137:num":"0","Region138:num":"0","Region139:num":"0","Region140:num":"0","Region141:num":"0","Region142:num":"0","Region143:num":"0","Region144:num":"0","Region145:num":"0","Region146:num":"0","Region147:num":"0","Region148:num":"0","Region149:num":"0","Region150:num":"0","Region151:num":"0","Region152:num":"0","Region153:num":"0","Region154:num":"0","Region155:num":"0","Region156:num":"0","Region157:num":"0","Region158:num":"0","Region159:num":"0","Region160:num":"0","Region161:num":"0","Region162:num":"0","Region163:num":"0","Region164:num":"0","Region165:num":"0","Region166:num":"0","Region167:num":"0","Region168:num":"0","Region169:num":"0","Region170:num":"0","Region171:num":"0","Region172:num":"0","Region173:num":"0","Region174:num":"0","Region175:num":"0","Region176:num":"0","Region177:num":"0","Region178:num":"0","Region179:num":"0","Region180:num":"0","Region181:num":"0","Region182:num":"0","Region183:num":"0","Region184:num":"0","Region185:num":"0","Region186:num":"0","Region187:num":"0","Region188:num":"0","Region189:num":"0","Region190:num":"0","Region191:num":"0","Region192:num":"0","Region193:num":"0","Region194:num":"0","Region195:num":"0","Region196:num":"0","Region197:num":"0","Region198:num":"0","Region199:num":"0","Region200:num":"0","Region201:num":"0","Region202:num":"0","Region203:num":"0","Region204:num":"0","Region205:num":"0","Region206:num":"0","Region207:num":"0","Region208:num":"0","Region209:num":"0","Region210:num":"0","Region211:num":"0","Region212:num":"0","Region213:num":"0","Region214:num":"0","Region215:num":"0","Region216:num":"0","Region217:num":"0","Region218:num":"0","Region219:num":"0","Region220:num":"0","Region221:num":"0","Region222:num":"0","Region223:num":"0","Region224:num":"0","Region225:num":"0","Region226:num":"0","Region227:num":"0","Region228:num":"0","Region229:num":"0","Region230:num":"0","Region231:num":"0","Region232:num":"0","Region233:num":"0","Region234:num":"0","Region235:num":"0","Region236:num":"0","Region237:num":"0","Region238:num":"0","Region239:num":"0","Region240:num":"0","Region241:num":"0","Region242:num":"0","Region243:num":"0","Region244:num":"0","Region245:num":"0","Region246:num":"0","Region247:num":"0","Region248:num":"0","Region249:num":"0","Region250:num":"0","Region251:num":"0","Region252:num":"0","Region253:num":"0","Region254:num":"0","Region255:num":"0"}
 *
 * @param RegionOkTarget:str
 * @text Target Tile
 * @parent RegionOk:struct
 * @type select
 * @option Tile in front of player.
 * @value front
 * @option Tile player is standing on top of.
 * @value standing
 * @desc Which tile should be checked for
 * Common Event on OK Button?
 * @default front
 *
 * @param RegionTouch:struct
 * @text Common Event on Touch
 * @parent Region:struct
 * @type struct<RegionCommonEvent>
 * @desc Set Common Events that activate upon stepping the tiles
 * marked by the designated regions.
 * @default {"Region1:num":"0","Region2:num":"0","Region3:num":"0","Region4:num":"0","Region5:num":"0","Region6:num":"0","Region7:num":"0","Region8:num":"0","Region9:num":"0","Region10:num":"0","Region11:num":"0","Region12:num":"0","Region13:num":"0","Region14:num":"0","Region15:num":"0","Region16:num":"0","Region17:num":"0","Region18:num":"0","Region19:num":"0","Region20:num":"0","Region21:num":"0","Region22:num":"0","Region23:num":"0","Region24:num":"0","Region25:num":"0","Region26:num":"0","Region27:num":"0","Region28:num":"0","Region29:num":"0","Region30:num":"0","Region31:num":"0","Region32:num":"0","Region33:num":"0","Region34:num":"0","Region35:num":"0","Region36:num":"0","Region37:num":"0","Region38:num":"0","Region39:num":"0","Region40:num":"0","Region41:num":"0","Region42:num":"0","Region43:num":"0","Region44:num":"0","Region45:num":"0","Region46:num":"0","Region47:num":"0","Region48:num":"0","Region49:num":"0","Region50:num":"0","Region51:num":"0","Region52:num":"0","Region53:num":"0","Region54:num":"0","Region55:num":"0","Region56:num":"0","Region57:num":"0","Region58:num":"0","Region59:num":"0","Region60:num":"0","Region61:num":"0","Region62:num":"0","Region63:num":"0","Region64:num":"0","Region65:num":"0","Region66:num":"0","Region67:num":"0","Region68:num":"0","Region69:num":"0","Region70:num":"0","Region71:num":"0","Region72:num":"0","Region73:num":"0","Region74:num":"0","Region75:num":"0","Region76:num":"0","Region77:num":"0","Region78:num":"0","Region79:num":"0","Region80:num":"0","Region81:num":"0","Region82:num":"0","Region83:num":"0","Region84:num":"0","Region85:num":"0","Region86:num":"0","Region87:num":"0","Region88:num":"0","Region89:num":"0","Region90:num":"0","Region91:num":"0","Region92:num":"0","Region93:num":"0","Region94:num":"0","Region95:num":"0","Region96:num":"0","Region97:num":"0","Region98:num":"0","Region99:num":"0","Region100:num":"0","Region101:num":"0","Region102:num":"0","Region103:num":"0","Region104:num":"0","Region105:num":"0","Region106:num":"0","Region107:num":"0","Region108:num":"0","Region109:num":"0","Region110:num":"0","Region111:num":"0","Region112:num":"0","Region113:num":"0","Region114:num":"0","Region115:num":"0","Region116:num":"0","Region117:num":"0","Region118:num":"0","Region119:num":"0","Region120:num":"0","Region121:num":"0","Region122:num":"0","Region123:num":"0","Region124:num":"0","Region125:num":"0","Region126:num":"0","Region127:num":"0","Region128:num":"0","Region129:num":"0","Region130:num":"0","Region131:num":"0","Region132:num":"0","Region133:num":"0","Region134:num":"0","Region135:num":"0","Region136:num":"0","Region137:num":"0","Region138:num":"0","Region139:num":"0","Region140:num":"0","Region141:num":"0","Region142:num":"0","Region143:num":"0","Region144:num":"0","Region145:num":"0","Region146:num":"0","Region147:num":"0","Region148:num":"0","Region149:num":"0","Region150:num":"0","Region151:num":"0","Region152:num":"0","Region153:num":"0","Region154:num":"0","Region155:num":"0","Region156:num":"0","Region157:num":"0","Region158:num":"0","Region159:num":"0","Region160:num":"0","Region161:num":"0","Region162:num":"0","Region163:num":"0","Region164:num":"0","Region165:num":"0","Region166:num":"0","Region167:num":"0","Region168:num":"0","Region169:num":"0","Region170:num":"0","Region171:num":"0","Region172:num":"0","Region173:num":"0","Region174:num":"0","Region175:num":"0","Region176:num":"0","Region177:num":"0","Region178:num":"0","Region179:num":"0","Region180:num":"0","Region181:num":"0","Region182:num":"0","Region183:num":"0","Region184:num":"0","Region185:num":"0","Region186:num":"0","Region187:num":"0","Region188:num":"0","Region189:num":"0","Region190:num":"0","Region191:num":"0","Region192:num":"0","Region193:num":"0","Region194:num":"0","Region195:num":"0","Region196:num":"0","Region197:num":"0","Region198:num":"0","Region199:num":"0","Region200:num":"0","Region201:num":"0","Region202:num":"0","Region203:num":"0","Region204:num":"0","Region205:num":"0","Region206:num":"0","Region207:num":"0","Region208:num":"0","Region209:num":"0","Region210:num":"0","Region211:num":"0","Region212:num":"0","Region213:num":"0","Region214:num":"0","Region215:num":"0","Region216:num":"0","Region217:num":"0","Region218:num":"0","Region219:num":"0","Region220:num":"0","Region221:num":"0","Region222:num":"0","Region223:num":"0","Region224:num":"0","Region225:num":"0","Region226:num":"0","Region227:num":"0","Region228:num":"0","Region229:num":"0","Region230:num":"0","Region231:num":"0","Region232:num":"0","Region233:num":"0","Region234:num":"0","Region235:num":"0","Region236:num":"0","Region237:num":"0","Region238:num":"0","Region239:num":"0","Region240:num":"0","Region241:num":"0","Region242:num":"0","Region243:num":"0","Region244:num":"0","Region245:num":"0","Region246:num":"0","Region247:num":"0","Region248:num":"0","Region249:num":"0","Region250:num":"0","Region251:num":"0","Region252:num":"0","Region253:num":"0","Region254:num":"0","Region255:num":"0"}
 *
 * @param TerrainTag:struct
 * @text Terrain Tag Settings
 * @type struct<TerrainTag>
 * @desc Choose settings regarding terrain tags.
 * @default {"TerrainTag":"","Rope:num":"1"}
 *
 * @param BreakEnd1
 * @text --------------------------
 * @default ----------------------------------
 *
 * @param End Of
 * @default Plugin Parameters
 *
 * @param BreakEnd2
 * @text --------------------------
 * @default ----------------------------------
 *
 */
/* ----------------------------------------------------------------------------
 * Label Settings
 * ----------------------------------------------------------------------------
 */
/*~struct~Label:
 *
 * @param SpriteBased:eval
 * @text Sprite Based?
 * @type boolean
 * @on Sprite-Based
 * @off Legacy-Window
 * @desc Use sprite-based labels instead of legacy-window version.
 * Legacy-window version will not be supported in future.
 * @default true
 *
 * @param MobileEnabled:eval
 * @text Mobile-Enabled?
 * @type boolean
 * @on Enabled
 * @off Disabled
 * @desc Enable event labels for mobile devices?
 * @default true
 *
 * @param FontSize:num
 * @text Font Size
 * @type number
 * @min 1
 * @desc The font size used for the Event Labels.
 * @default 22
 *
 * @param IconSize:num
 * @text Icon Size
 * @type number
 * @min 1
 * @desc The size of the icons used in the Event Labels.
 * @default 26
 *
 * @param LineHeight:num
 * @text Line Height
 * @type number
 * @min 1
 * @desc The line height used for the Event Labels.
 * @default 26
 *
 * @param OffsetX:num
 * @text Offset X
 * @type number
 * @min 0
 * @desc Globally offset all labels horizontally by this amount.
 * @default 0
 *
 * @param OffsetY:num
 * @text Offset Y
 * @type number
 * @min 0
 * @desc Globally offset all labels vertically by this amount.
 * @default 12
 *
 * @param OpacitySpeed:num
 * @text Fade Speed
 * @type number
 * @min 1
 * @desc Fade speed for labels.
 * @default 16
 *
 * @param VisibleRange:num
 * @text Visible Range
 * @type number
 * @min 1
 * @desc Range the player has to be within the event to make its label visible.
 * @default 30
 *
 * @param RangeType:str
 * @text Range Type
 * @parent VisibleRange:num
 * @type select
 * @option square
 * @option circle
 * @option diamond
 * @desc What do you want the default label visible range type?
 * @default square
 *
 */
/* ----------------------------------------------------------------------------
 * Icon Settings
 * ----------------------------------------------------------------------------
 */
/*~struct~Icon:
 *
 * @param BufferX:num
 * @text Buffer X
 * @desc Default X position buffer for event icons.
 * @default 0
 *
 * @param BufferY:num
 * @text Buffer Y
 * @desc Default Y position buffer for event icons.
 * @default 12
 *
 * @param BlendMode:num
 * @text Blend Mode
 * @type select
 * @option 0 - Normal
 * @value 0
 * @option 1 - Additive
 * @value 1
 * @option 2 - Multiply
 * @value 2
 * @option 3 - Screen
 * @value 3
 * @desc Default blend mode for even icons.
 * @default 0
 *
 */
/* ----------------------------------------------------------------------------
 * Template Settings
 * ----------------------------------------------------------------------------
 */
/*~struct~Template:
 *
 * @param Settings
 *
 * @param PreloadMaps:arraynum
 * @text Preloaded Maps
 * @parent Settings
 * @type number[]
 * @desc A list of all the ID's of the maps that will be preloaded
 * to serve as template maps for this plugin.
 * @default ["1"]
 *
 * @param Templates
 *
 * @param List:arraystruct
 * @text Event Template List
 * @parent Templates
 * @type struct<EventTemplate>[]
 * @desc A list of all the Event Templates used by this project.
 * Used for notetags and Plugin Commands.
 * @default []
 *
 * @param JavaScript
 *
 * @param PreCopyJS:func
 * @text JS: Pre-Copy
 * @parent JavaScript
 * @type note
 * @desc Code that's ran before an event is copied.
 * This is global and is ran for all copied events.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PostCopyJS:func
 * @text JS: Post-Copy
 * @parent JavaScript
 * @type note
 * @desc Code that's ran after an event is copied.
 * This is global and is ran for all copied events.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PreMorphJS:func
 * @text JS: Pre-Morph
 * @parent JavaScript
 * @type note
 * @desc Code that's ran before an event is morphed.
 * This is global and is ran for all morphed events.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PostMorphJS:func
 * @text JS: Post-Morph
 * @parent JavaScript
 * @type note
 * @desc Code that's ran after an event is morphed.
 * This is global and is ran for all morphed events.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PreSpawnJS:func
 * @text JS: Pre-Spawn
 * @parent JavaScript
 * @type note
 * @desc Code that's ran before an event is spawned.
 * This is global and is ran for all spawned events.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PostSpawnJS:func
 * @text JS: Post-Spawn
 * @parent JavaScript
 * @type note
 * @desc Code that's ran after an event is spawned.
 * This is global and is ran for all spawned events.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 */
/* ----------------------------------------------------------------------------
 * Event Template
 * ----------------------------------------------------------------------------
 */
/*~struct~EventTemplate:
 *
 * @param Name:str
 * @text Name
 * @desc Name of the template. It'll be used as anchor points for
 * notetags and Plugin Commands.
 * @default Untitled
 *
 * @param MapID:num
 * @text Map ID
 * @parent Name:str
 * @type number
 * @min 1
 * @max 999
 * @desc ID of the map the template event is stored on.
 * This will automatically add this ID to preloaded list.
 * @default 1
 *
 * @param EventID:num
 * @text Event ID
 * @parent Name:str
 * @type number
 * @min 1
 * @max 999
 * @desc ID of the event the template event is based on.
 * @default 1
 *
 * @param JavaScript
 *
 * @param PreCopyJS:func
 * @text JS: Pre-Copy
 * @parent JavaScript
 * @type note
 * @desc Code that's ran before an event is copied.
 * This is local only for this template.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PostCopyJS:func
 * @text JS: Post-Copy
 * @parent JavaScript
 * @type note
 * @desc Code that's ran after an event is copied.
 * This is local only for this template.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PreMorphJS:func
 * @text JS: Pre-Morph
 * @parent JavaScript
 * @type note
 * @desc Code that's ran before an event is morphed.
 * This is local only for this template.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PostMorphJS:func
 * @text JS: Post-Morph
 * @parent JavaScript
 * @type note
 * @desc Code that's ran after an event is morphed.
 * This is local only for this template.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PreSpawnJS:func
 * @text JS: Pre-Spawn
 * @parent JavaScript
 * @type note
 * @desc Code that's ran before an event is spawned.
 * This is global and is ran for all spawned events.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 * @param PostSpawnJS:func
 * @text JS: Post-Spawn
 * @parent JavaScript
 * @type note
 * @desc Code that's ran after an event is spawned.
 * This is global and is ran for all spawned events.
 * @default "// Declare Constants\nconst mapId = arguments[1];\nconst eventId = arguments[2];\nconst target = arguments[3];\nconst player = $gamePlayer;\n\n// Perform Actions\n"
 *
 */
/* ----------------------------------------------------------------------------
 * Movement Settings
 * ----------------------------------------------------------------------------
 */
/*~struct~Movement:
 *
 * @param Dir8
 * @text 8 Directional Movement
 *
 * @param EnableDir8:eval
 * @text Enable
 * @parent Dir8
 * @type boolean
 * @on Enable
 * @off Disabled
 * @desc Allow 8-directional movement by default? Players can move diagonally.
 * @default true
 *
 * @param StrictCollision:eval
 * @text Strict Collision
 * @parent Dir8
 * @type boolean
 * @on Strict
 * @off Flexible
 * @desc Enforce strict collission rules where the player must be able to pass both cardinal directions?
 * @default true
 *
 * @param FavorHorz:eval
 * @text Favor Horizontal
 * @parent StrictCollision:eval
 * @type boolean
 * @on Horizontal
 * @off Vertical
 * @desc Favor horizontal if cannot pass diagonally but can pass both horizontally and vertically?
 * @default true
 *
 * @param SlowerSpeed:eval
 * @text Slower Diagonals?
 * @parent Dir8
 * @type boolean
 * @on Slower
 * @off Normal
 * @desc Enforce a slower movement speed when moving diagonally?
 * @default false
 *
 * @param DiagonalSpeedMultiplier:num
 * @text Speed Multiplier
 * @parent SlowerSpeed:eval
 * @desc What's the multiplier to adjust movement speed when moving diagonally?
 * @default 0.85
 *
 * @param AutoMove
 * @text Automatic Movement
 *
 * @param StopAutoMoveEvents:eval
 * @text Stop During Events
 * @parent AutoMove
 * @type boolean
 * @on Stop
 * @off Wander
 * @desc Stop automatic event movement while events are running.
 * @default true
 *
 * @param StopAutoMoveMessages:eval
 * @text Stop During Messages
 * @parent AutoMove
 * @type boolean
 * @on Stop
 * @off Wander
 * @desc Stop automatic event movement while a message is running.
 * @default true
 *
 * @param Bitmap
 *
 * @param BitmapSmoothing:eval
 * @text Smoothing
 * @parent Bitmap
 * @type boolean
 * @on Smooth
 * @off Pixelated
 * @desc Do you want to smooth or pixelate the map sprites?
 * Pixelating them is better for zooming and tilting.
 * @default false
 *
 * @param Dash
 * @text Dash
 *
 * @param DashModifier:num
 * @text Dash Modifier
 * @parent Dash
 * @desc Alters the dash speed modifier.
 * @default +1.0
 *
 * @param DashOnLadder:eval
 * @text Dash On Ladder?
 * @parent Dash
 * @type boolean
 * @on Allow
 * @off Disallow
 * @desc Allow dashing while on a ladder or rope?
 * @default false
 *
 * @param EnableDashTilt:eval
 * @text Enable Dash Tilt?
 * @parent Dash
 * @type boolean
 * @on Enable
 * @off Disabled
 * @desc Tilt any sprites that are currently dashing?
 * @default true
 *
 * @param TiltLeft:num
 * @text Tilt Left Amount
 * @parent EnableDashTilt:eval
 * @desc Amount in radians when moving left (upper left, left, lower left).
 * @default -0.15
 *
 * @param TiltRight:num
 * @text Tilt Right Amount
 * @parent EnableDashTilt:eval
 * @desc Amount in radians when moving right (upper right, right, lower right).
 * @default 0.15
 *
 * @param TiltVert:num
 * @text Tilt Vertical Amount
 * @parent EnableDashTilt:eval
 * @desc Amount in radians when moving vertical (up, down).
 * @default 0.05
 * 
 * @param EventMove
 * @text Event Movement
 *
 * @param RandomMoveWeight:num
 * @text Random Move Weight
 * @parent EventMove
 * @desc Use numbers between 0 and 1. Numbers closer to 1 stay
 * closer to their home position. 0 to disable it.
 * @default 0.10
 *
 * @param ShiftY:num
 * @text Shift Y
 * @parent EventMove
 * @desc How many pixels should non-tile characters be shifted by?
 * Negative: up. Positive: down.
 * @default -6
 *
 * @param PathFind
 * @text Path Finding
 *
 * @param PathfindMobileEnabled:eval
 * @text Mobile-Enabled?
 * @parent PathFind
 * @type boolean
 * @on Enabled
 * @off Disabled
 * @desc Enable diagonal pathfinding for mobile devices?
 * @default false
 *
 * @param Shadows
 *
 * @param ShowShadows:eval
 * @text Show
 * @parent Shadows
 * @type boolean
 * @on Show
 * @off Don't Show
 * @desc Show shadows on all events and player-related sprites.
 * @default true
 *
 * @param DefaultShadow:str
 * @text Default Filename
 * @parent Shadows
 * @type file
 * @dir img/system/
 * @desc Default filename used for shadows found in img/system/ folder.
 * @default Shadow1
 *
 * @param ShadowLayer:num
 * @text Shadow Z Layer
 * @parent Shadows
 * @desc What is the sprite Z layer used for the shadow sprites?
 * @default 0.5
 *
 * @param TurnInPlace
 * @text Turn in Place
 *
 * @param EnableTurnInPlace:eval
 * @text Enable
 * @parent TurnInPlace
 * @type boolean
 * @on Turn in Place
 * @off Skip
 * @desc When not dashing, player will turn in place before moving.
 * This only applies with keyboard inputs.
 * @default false
 *
 * @param TurnInPlaceDelay:num
 * @text Delay in Frames
 * @parent TurnInPlace
 * @type number
 * @min 0
 * @desc The number of frames to wait before moving.
 * @default 10
 *
 * @param Vehicle
 * @text Vehicle Speeds
 *
 * @param BoatSpeed:num
 * @text Boat Speed
 * @parent Vehicle
 * @desc Allows you to adjust the base speed of the boat vehicle.
 * @default 4.0
 *
 * @param ShipSpeed:num
 * @text Ship Speed
 * @parent Vehicle
 * @desc Allows you to adjust the base speed of the ship vehicle.
 * @default 5.0
 *
 * @param AirshipSpeed:num
 * @text Airship Speed
 * @parent Vehicle
 * @desc Allows you to adjust the base speed of the airship vehicle.
 * @default 6.0
 *
 */
/* ----------------------------------------------------------------------------
 * Region Rulings
 * ----------------------------------------------------------------------------
 */
/*~struct~Region:
 *
 * @param Allow
 * @text Allow Regions
 *
 * @param AllAllow:arraynum
 * @text All Allow
 * @parent Allow
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where the player can enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param WalkAllow:arraynum
 * @text Walk Allow
 * @parent Allow
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where walking units can enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param PlayerAllow:arraynum
 * @text Player Allow
 * @parent WalkAllow:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where the player can enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param EventAllow:arraynum
 * @text Event Allow
 * @parent WalkAllow:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where events can enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param VehicleAllow:arraynum
 * @text Vehicle Allow
 * @parent Allow
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where any vehicle can enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param BoatAllow:arraynum
 * @text Boat Allow
 * @parent VehicleAllow:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where boats can enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param ShipAllow:arraynum
 * @text Ship Allow
 * @parent VehicleAllow:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where ships can enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param AirshipAllow:arraynum
 * @text Airship Allow
 * @parent VehicleAllow:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where airships can enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param Forbid
 * @text Forbid Regions
 *
 * @param AllForbid:arraynum
 * @text All Forbid
 * @parent Forbid
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where the player cannot enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param WalkForbid:arraynum
 * @text Walk Forbid
 * @parent Forbid
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where walking units cannot enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param PlayerForbid:arraynum
 * @text Player Forbid
 * @parent WalkForbid:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where the player cannot enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param EventForbid:arraynum
 * @text Event Forbid
 * @parent WalkForbid:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where events cannot enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param VehicleForbid:arraynum
 * @text Vehicle Forbid
 * @parent Forbid
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where vehicles cannot enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param BoatForbid:arraynum
 * @text Boat Forbid
 * @parent VehicleForbid:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where ships cannot enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param ShipForbid:arraynum
 * @text Ship Forbid
 * @parent VehicleForbid:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where ships cannot enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param AirshipForbid:arraynum
 * @text Airship Forbid
 * @parent VehicleForbid:arraynum
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where airships cannot enter.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param Dock
 * @text Dock Regions
 *
 * @param VehicleDock:arraynum
 * @text Vehicle Dock
 * @parent Dock
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where any vehicle can dock.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param BoatDock:arraynum
 * @text Boat Dock
 * @parent Dock
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where boats can dock.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param BoatDockRegionOnly:eval
 * @text Only Region Dockable
 * @parent BoatDock:arraynum
 * @type boolean
 * @on At Regions Only
 * @off Default
 * @desc Boats can only dock at designated regions.
 * @default false
 *
 * @param ShipDock:arraynum
 * @text Ship Dock
 * @parent Dock
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where ships can dock.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param ShipDockRegionOnly:eval
 * @text Only Region Dockable
 * @parent ShipDock:arraynum
 * @type boolean
 * @on At Regions Only
 * @off Default
 * @desc Ships can only dock at designated regions.
 * @default false
 *
 * @param AirshipDock:arraynum
 * @text Airship Dock
 * @parent Dock
 * @type number[]
 * @min 0
 * @max 255
 * @desc Insert Region ID's where airships can dock.
 * Region ID's range from 0 to 255.
 * @default []
 *
 * @param AirshipDockRegionOnly:eval
 * @text Only Region Dockable
 * @parent AirshipDock:arraynum
 * @type boolean
 * @on At Regions Only
 * @off Default
 * @desc Airships can only dock at designated regions.
 * @default false
 *
 */
/* ----------------------------------------------------------------------------
 * Region Common Events
 * ----------------------------------------------------------------------------
 */
/*~struct~RegionCommonEvent:
 *
 * @param Region1:num
 * @text Region 1
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region2:num
 * @text Region 2
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region3:num
 * @text Region 3
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region4:num
 * @text Region 4
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region5:num
 * @text Region 5
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region6:num
 * @text Region 6
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region7:num
 * @text Region 7
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region8:num
 * @text Region 8
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region9:num
 * @text Region 9
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region10:num
 * @text Region 10
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region11:num
 * @text Region 11
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region12:num
 * @text Region 12
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region13:num
 * @text Region 13
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region14:num
 * @text Region 14
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region15:num
 * @text Region 15
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region16:num
 * @text Region 16
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region17:num
 * @text Region 17
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region18:num
 * @text Region 18
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region19:num
 * @text Region 19
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region20:num
 * @text Region 20
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region21:num
 * @text Region 21
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region22:num
 * @text Region 22
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region23:num
 * @text Region 23
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region24:num
 * @text Region 24
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region25:num
 * @text Region 25
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region26:num
 * @text Region 26
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region27:num
 * @text Region 27
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region28:num
 * @text Region 28
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region29:num
 * @text Region 29
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region30:num
 * @text Region 30
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region31:num
 * @text Region 31
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region32:num
 * @text Region 32
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region33:num
 * @text Region 33
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region34:num
 * @text Region 34
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region35:num
 * @text Region 35
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region36:num
 * @text Region 36
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region37:num
 * @text Region 37
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region38:num
 * @text Region 38
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region39:num
 * @text Region 39
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region40:num
 * @text Region 40
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region41:num
 * @text Region 41
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region42:num
 * @text Region 42
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region43:num
 * @text Region 43
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region44:num
 * @text Region 44
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region45:num
 * @text Region 45
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region46:num
 * @text Region 46
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region47:num
 * @text Region 47
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region48:num
 * @text Region 48
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region49:num
 * @text Region 49
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region50:num
 * @text Region 50
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region51:num
 * @text Region 51
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region52:num
 * @text Region 52
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region53:num
 * @text Region 53
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region54:num
 * @text Region 54
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region55:num
 * @text Region 55
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region56:num
 * @text Region 56
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region57:num
 * @text Region 57
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region58:num
 * @text Region 58
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region59:num
 * @text Region 59
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region60:num
 * @text Region 60
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region61:num
 * @text Region 61
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region62:num
 * @text Region 62
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region63:num
 * @text Region 63
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region64:num
 * @text Region 64
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region65:num
 * @text Region 65
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region66:num
 * @text Region 66
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region67:num
 * @text Region 67
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region68:num
 * @text Region 68
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region69:num
 * @text Region 69
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region70:num
 * @text Region 70
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region71:num
 * @text Region 71
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region72:num
 * @text Region 72
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region73:num
 * @text Region 73
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region74:num
 * @text Region 74
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region75:num
 * @text Region 75
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region76:num
 * @text Region 76
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region77:num
 * @text Region 77
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region78:num
 * @text Region 78
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region79:num
 * @text Region 79
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region80:num
 * @text Region 70
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region81:num
 * @text Region 71
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region82:num
 * @text Region 72
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region83:num
 * @text Region 73
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region84:num
 * @text Region 74
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region85:num
 * @text Region 75
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region86:num
 * @text Region 76
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region87:num
 * @text Region 77
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region88:num
 * @text Region 78
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region89:num
 * @text Region 79
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region80:num
 * @text Region 80
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region81:num
 * @text Region 81
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region82:num
 * @text Region 82
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region83:num
 * @text Region 83
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region84:num
 * @text Region 84
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region85:num
 * @text Region 85
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region86:num
 * @text Region 86
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region87:num
 * @text Region 87
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region88:num
 * @text Region 88
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region89:num
 * @text Region 89
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region90:num
 * @text Region 80
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region91:num
 * @text Region 81
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region92:num
 * @text Region 82
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region93:num
 * @text Region 83
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region94:num
 * @text Region 84
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region95:num
 * @text Region 85
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region96:num
 * @text Region 86
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region97:num
 * @text Region 87
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region98:num
 * @text Region 88
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region99:num
 * @text Region 89
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region90:num
 * @text Region 90
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region91:num
 * @text Region 91
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region92:num
 * @text Region 92
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region93:num
 * @text Region 93
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region94:num
 * @text Region 94
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region95:num
 * @text Region 95
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region96:num
 * @text Region 96
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region97:num
 * @text Region 97
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region98:num
 * @text Region 98
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region99:num
 * @text Region 99
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region100:num
 * @text Region 100
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region101:num
 * @text Region 101
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region102:num
 * @text Region 102
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region103:num
 * @text Region 103
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region104:num
 * @text Region 104
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region105:num
 * @text Region 105
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region106:num
 * @text Region 106
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region107:num
 * @text Region 107
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region108:num
 * @text Region 108
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region109:num
 * @text Region 109
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region110:num
 * @text Region 110
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region111:num
 * @text Region 111
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region112:num
 * @text Region 112
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region113:num
 * @text Region 113
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region114:num
 * @text Region 114
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region115:num
 * @text Region 115
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region116:num
 * @text Region 116
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region117:num
 * @text Region 117
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region118:num
 * @text Region 118
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region119:num
 * @text Region 119
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region120:num
 * @text Region 120
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region121:num
 * @text Region 121
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region122:num
 * @text Region 122
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region123:num
 * @text Region 123
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region124:num
 * @text Region 124
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region125:num
 * @text Region 125
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region126:num
 * @text Region 126
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region127:num
 * @text Region 127
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region128:num
 * @text Region 128
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region129:num
 * @text Region 129
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region130:num
 * @text Region 130
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region131:num
 * @text Region 131
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region132:num
 * @text Region 132
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region133:num
 * @text Region 133
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region134:num
 * @text Region 134
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region135:num
 * @text Region 135
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region136:num
 * @text Region 136
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region137:num
 * @text Region 137
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region138:num
 * @text Region 138
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region139:num
 * @text Region 139
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region140:num
 * @text Region 140
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region141:num
 * @text Region 141
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region142:num
 * @text Region 142
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region143:num
 * @text Region 143
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region144:num
 * @text Region 144
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region145:num
 * @text Region 145
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region146:num
 * @text Region 146
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region147:num
 * @text Region 147
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region148:num
 * @text Region 148
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region149:num
 * @text Region 149
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region150:num
 * @text Region 150
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region151:num
 * @text Region 151
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region152:num
 * @text Region 152
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region153:num
 * @text Region 153
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region154:num
 * @text Region 154
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region155:num
 * @text Region 155
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region156:num
 * @text Region 156
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region157:num
 * @text Region 157
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region158:num
 * @text Region 158
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region159:num
 * @text Region 159
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region160:num
 * @text Region 160
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region161:num
 * @text Region 161
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region162:num
 * @text Region 162
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region163:num
 * @text Region 163
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region164:num
 * @text Region 164
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region165:num
 * @text Region 165
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region166:num
 * @text Region 166
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region167:num
 * @text Region 167
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region168:num
 * @text Region 168
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region169:num
 * @text Region 169
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region170:num
 * @text Region 170
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region171:num
 * @text Region 171
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region172:num
 * @text Region 172
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region173:num
 * @text Region 173
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region174:num
 * @text Region 174
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region175:num
 * @text Region 175
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region176:num
 * @text Region 176
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region177:num
 * @text Region 177
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region178:num
 * @text Region 178
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region179:num
 * @text Region 179
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region180:num
 * @text Region 170
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region181:num
 * @text Region 171
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region182:num
 * @text Region 172
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region183:num
 * @text Region 173
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region184:num
 * @text Region 174
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region185:num
 * @text Region 175
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region186:num
 * @text Region 176
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region187:num
 * @text Region 177
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region188:num
 * @text Region 178
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region189:num
 * @text Region 179
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region180:num
 * @text Region 180
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region181:num
 * @text Region 181
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region182:num
 * @text Region 182
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region183:num
 * @text Region 183
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region184:num
 * @text Region 184
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region185:num
 * @text Region 185
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region186:num
 * @text Region 186
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region187:num
 * @text Region 187
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region188:num
 * @text Region 188
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region189:num
 * @text Region 189
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region190:num
 * @text Region 180
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region191:num
 * @text Region 181
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region192:num
 * @text Region 182
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region193:num
 * @text Region 183
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region194:num
 * @text Region 184
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region195:num
 * @text Region 185
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region196:num
 * @text Region 186
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region197:num
 * @text Region 187
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region198:num
 * @text Region 188
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region199:num
 * @text Region 189
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region190:num
 * @text Region 190
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region191:num
 * @text Region 191
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region192:num
 * @text Region 192
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region193:num
 * @text Region 193
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region194:num
 * @text Region 194
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region195:num
 * @text Region 195
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region196:num
 * @text Region 196
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region197:num
 * @text Region 197
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region198:num
 * @text Region 198
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region199:num
 * @text Region 199
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region200:num
 * @text Region 200
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region201:num
 * @text Region 201
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region202:num
 * @text Region 202
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region203:num
 * @text Region 203
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region204:num
 * @text Region 204
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region205:num
 * @text Region 205
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region206:num
 * @text Region 206
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region207:num
 * @text Region 207
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region208:num
 * @text Region 208
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region209:num
 * @text Region 209
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region210:num
 * @text Region 210
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region211:num
 * @text Region 211
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region212:num
 * @text Region 212
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region213:num
 * @text Region 213
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region214:num
 * @text Region 214
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region215:num
 * @text Region 215
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region216:num
 * @text Region 216
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region217:num
 * @text Region 217
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region218:num
 * @text Region 218
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region219:num
 * @text Region 219
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region220:num
 * @text Region 220
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region221:num
 * @text Region 221
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region222:num
 * @text Region 222
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region223:num
 * @text Region 223
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region224:num
 * @text Region 224
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region225:num
 * @text Region 225
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region226:num
 * @text Region 226
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region227:num
 * @text Region 227
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region228:num
 * @text Region 228
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region229:num
 * @text Region 229
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region230:num
 * @text Region 230
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region231:num
 * @text Region 231
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region232:num
 * @text Region 232
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region233:num
 * @text Region 233
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region234:num
 * @text Region 234
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region235:num
 * @text Region 235
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region236:num
 * @text Region 236
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region237:num
 * @text Region 237
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region238:num
 * @text Region 238
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region239:num
 * @text Region 239
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region240:num
 * @text Region 240
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region241:num
 * @text Region 241
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region242:num
 * @text Region 242
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region243:num
 * @text Region 243
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region244:num
 * @text Region 244
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region245:num
 * @text Region 245
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region246:num
 * @text Region 246
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region247:num
 * @text Region 247
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region248:num
 * @text Region 248
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region249:num
 * @text Region 249
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region250:num
 * @text Region 250
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region251:num
 * @text Region 251
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region252:num
 * @text Region 252
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region253:num
 * @text Region 253
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region254:num
 * @text Region 254
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 * @param Region255:num
 * @text Region 255
 * @type common_event
 * @desc Which Common Event does this region activate?
 * Use 0 to not activate any Common Events.
 * @default 0
 *
 */
/* ----------------------------------------------------------------------------
 * Terrain Tag Settings
 * ----------------------------------------------------------------------------
 */
/*~struct~TerrainTag:
 *
 * @param TerrainTag
 * @text Terrain Tag ID's
 *
 * @param Rope:num
 * @text Rope
 * @parent TerrainTag
 * @type number
 * @min 0
 * @max 7
 * @desc Which terrain tag number to use for ropes?
 * @default 1
 *
 */
/* ----------------------------------------------------------------------------
 * VisuStella 8-Dir Settings
 * ----------------------------------------------------------------------------
 */
/*~struct~VS8:
 *
 * @param Balloons
 * @text Balloon Icon Settings
 *
 * @param AutoBalloon:eval
 * @text Auto-Balloon Poses
 * @parent Balloons
 * @type boolean
 * @on Auto
 * @off Manual
 * @desc Automatically pose VS8 sprites when using balloon icons.
 * @default true
 *
 * @param BalloonOffsetX:num
 * @text Balloon Offset X
 * @parent Balloons
 * @desc Offset balloon icons on VS8 sprites by x pixels.
 * @default 0
 *
 * @param BalloonOffsetY:num
 * @text Balloon Offset Y
 * @parent Balloons
 * @desc Offset balloon icons on VS8 sprites by y pixels.
 * @default 10
 *
 * @param Icons
 * 
 * @param AutoBuffer:eval
 * @text Auto Buffer
 * @parent Icons
 * @type boolean
 * @on Auto
 * @off Manual
 * @desc Automatically buffer the X and Y coordinates of
 * VS8 sprites?
 * @default true
 * 
 * @param CarryPose:eval
 * @text Use Carry Pose
 * @parent Icons
 * @type boolean
 * @on Carry Pose
 * @off Normal
 * @desc Use the carry pose when moving with an icon overhead.
 * @default true
 *
 */
/* ----------------------------------------------------------------------------
 * Popup Extra Settings
 * ----------------------------------------------------------------------------
 */
/*~struct~PopupExtra:
 *
 * @param Fade
 * @text Fade Settings
 *
 * @param fadeInDuration:eval
 * @text Fade In Duration
 * @parent Fade
 * @desc How many frames does it take to fade in?
 * 60 frames = 1 second.
 * @default 8
 *
 * @param fadeOutDuration:eval
 * @text Fade Out Duration
 * @parent Fade
 * @desc How many frames does it take to fade out?
 * 60 frames = 1 second.
 * @default 8
 *
 * @param Offset
 * @text Offset Settings
 *
 * @param startOffsetX:eval
 * @text Starting Offset X
 * @parent Offset
 * @desc Offsets the starting x position. You may use code.
 * Negative: left. Positive: right.
 * @default +0
 *
 * @param startOffsetY:eval
 * @text Starting Offset Y
 * @parent Offset
 * @desc Offsets the starting y position. You may use code.
 * Negative: up. Positive: down.
 * @default -48
 *
 * @param endOffsetX:eval
 * @text Ending Offset X
 * @parent Offset
 * @desc Offsets the ending x position. You may use code.
 * Negative: left. Positive: right.
 * @default +0
 *
 * @param endOffsetY:eval
 * @text Ending Offset Y
 * @parent Offset
 * @desc Offsets the ending y position. You may use code.
 * Negative: up. Positive: down.
 * @default -96
 *
 * @param Scale
 * @text Scaling Settings
 *
 * @param startScaleX:eval
 * @text Starting Scale X
 * @parent Scale
 * @desc What is the starting scale x? You may use code.
 * 0.0 = 0%, 0.5 = 50%, 1.0 = 100%
 * @default 0.8
 *
 * @param startScaleY:eval
 * @text Starting Scale Y
 * @parent Scale
 * @desc What is the starting scale y? You may use code.
 * 0.0 = 0%, 0.5 = 50%, 1.0 = 100%
 * @default 0.8
 *
 * @param endScaleX:eval
 * @text Ending Scale X
 * @parent Scale
 * @desc What is the ending scale x? You may use code.
 * 0.0 = 0%, 0.5 = 50%, 1.0 = 100%
 * @default 0.8
 *
 * @param endScaleY:eval
 * @text Ending Scale Y
 * @parent Scale
 * @desc What is the ending scale y? You may use code.
 * 0.0 = 0%, 0.5 = 50%, 1.0 = 100%
 * @default 0.8
 *
 * @param Angle
 * @text Angle Settings
 *
 * @param startAngle:eval
 * @text Starting Offset Angle
 * @parent Angle
 * @desc What is the starting angle offset?
 * Use numbers between 0 and 360. You may use code.
 * @default +0
 *
 * @param endAngle:eval
 * @text Ending Offset Angle
 * @parent Angle
 * @desc What is the ending angle offset?
 * Use numbers between 0 and 360. You may use code.
 * @default +0
 * 
 * @param Misc
 * @text Misc Settings
 * 
 * @param Arc:eval
 * @text Arc Peak
 * @parent Misc
 * @desc This is the height of the popup's trajectory arc
 * in pixels. Positive: up. Negative: down. Code allowed.
 * @default +0
 *
 */
//=============================================================================

const _0x494efb=_0x14e5;(function(_0x2d41c0,_0x59c1ae){const _0xeb2000=_0x14e5,_0x1f38cc=_0x2d41c0();while(!![]){try{const _0x4e962c=parseInt(_0xeb2000(0x3b3))/0x1+parseInt(_0xeb2000(0x2c6))/0x2*(parseInt(_0xeb2000(0x469))/0x3)+-parseInt(_0xeb2000(0x45f))/0x4*(-parseInt(_0xeb2000(0x2ed))/0x5)+-parseInt(_0xeb2000(0x3aa))/0x6+-parseInt(_0xeb2000(0x37d))/0x7*(parseInt(_0xeb2000(0x527))/0x8)+-parseInt(_0xeb2000(0x4d4))/0x9+parseInt(_0xeb2000(0x512))/0xa;if(_0x4e962c===_0x59c1ae)break;else _0x1f38cc['push'](_0x1f38cc['shift']());}catch(_0xb18ad1){_0x1f38cc['push'](_0x1f38cc['shift']());}}}(_0x2834,0x6cab0));var label=_0x494efb(0x5f3),tier=tier||0x0,dependencies=[],pluginData=$plugins[_0x494efb(0x415)](function(_0x1d3d1a){const _0x43a650=_0x494efb;return _0x1d3d1a['status']&&_0x1d3d1a[_0x43a650(0x2d1)][_0x43a650(0x568)]('['+label+']');})[0x0];VisuMZ[label][_0x494efb(0x18c)]=VisuMZ[label]['Settings']||{},VisuMZ[_0x494efb(0x266)]=function(_0x3bc3a4,_0x463ae6){const _0x3b4914=_0x494efb;for(const _0x596cd1 in _0x463ae6){if(_0x596cd1['match'](/(.*):(.*)/i)){const _0x5d7032=String(RegExp['$1']),_0x5b9b31=String(RegExp['$2'])[_0x3b4914(0x30c)]()['trim']();let _0x1e05b8,_0x4a222b,_0x2ce89e;switch(_0x5b9b31){case _0x3b4914(0x4e7):_0x1e05b8=_0x463ae6[_0x596cd1]!==''?Number(_0x463ae6[_0x596cd1]):0x0;break;case'ARRAYNUM':_0x4a222b=_0x463ae6[_0x596cd1]!==''?JSON[_0x3b4914(0x249)](_0x463ae6[_0x596cd1]):[],_0x1e05b8=_0x4a222b[_0x3b4914(0x4f7)](_0x4166c4=>Number(_0x4166c4));break;case _0x3b4914(0x191):_0x1e05b8=_0x463ae6[_0x596cd1]!==''?eval(_0x463ae6[_0x596cd1]):null;break;case _0x3b4914(0x4a6):_0x4a222b=_0x463ae6[_0x596cd1]!==''?JSON['parse'](_0x463ae6[_0x596cd1]):[],_0x1e05b8=_0x4a222b[_0x3b4914(0x4f7)](_0x4382cd=>eval(_0x4382cd));break;case _0x3b4914(0x2bc):_0x1e05b8=_0x463ae6[_0x596cd1]!==''?JSON['parse'](_0x463ae6[_0x596cd1]):'';break;case _0x3b4914(0x4fa):_0x4a222b=_0x463ae6[_0x596cd1]!==''?JSON[_0x3b4914(0x249)](_0x463ae6[_0x596cd1]):[],_0x1e05b8=_0x4a222b['map'](_0x3cb3b4=>JSON['parse'](_0x3cb3b4));break;case _0x3b4914(0x4c9):_0x1e05b8=_0x463ae6[_0x596cd1]!==''?new Function(JSON['parse'](_0x463ae6[_0x596cd1])):new Function('return\x200');break;case _0x3b4914(0x44e):_0x4a222b=_0x463ae6[_0x596cd1]!==''?JSON[_0x3b4914(0x249)](_0x463ae6[_0x596cd1]):[],_0x1e05b8=_0x4a222b[_0x3b4914(0x4f7)](_0x4a5e70=>new Function(JSON[_0x3b4914(0x249)](_0x4a5e70)));break;case _0x3b4914(0x2fd):_0x1e05b8=_0x463ae6[_0x596cd1]!==''?String(_0x463ae6[_0x596cd1]):'';break;case _0x3b4914(0x507):_0x4a222b=_0x463ae6[_0x596cd1]!==''?JSON[_0x3b4914(0x249)](_0x463ae6[_0x596cd1]):[],_0x1e05b8=_0x4a222b[_0x3b4914(0x4f7)](_0x3a37f0=>String(_0x3a37f0));break;case _0x3b4914(0x213):_0x2ce89e=_0x463ae6[_0x596cd1]!==''?JSON['parse'](_0x463ae6[_0x596cd1]):{},_0x3bc3a4[_0x5d7032]={},VisuMZ[_0x3b4914(0x266)](_0x3bc3a4[_0x5d7032],_0x2ce89e);continue;case _0x3b4914(0x5e6):_0x4a222b=_0x463ae6[_0x596cd1]!==''?JSON[_0x3b4914(0x249)](_0x463ae6[_0x596cd1]):[],_0x1e05b8=_0x4a222b[_0x3b4914(0x4f7)](_0x455ec3=>VisuMZ[_0x3b4914(0x266)]({},JSON[_0x3b4914(0x249)](_0x455ec3)));break;default:continue;}_0x3bc3a4[_0x5d7032]=_0x1e05b8;}}return _0x3bc3a4;},(_0x1ece77=>{const _0x19024d=_0x494efb,_0x17b6dc=_0x1ece77[_0x19024d(0x3b9)];for(const _0x197b58 of dependencies){if(!Imported[_0x197b58]){alert(_0x19024d(0x593)[_0x19024d(0x4d8)](_0x17b6dc,_0x197b58)),SceneManager[_0x19024d(0x1f3)]();break;}}const _0x395e6c=_0x1ece77[_0x19024d(0x2d1)];if(_0x395e6c[_0x19024d(0x4f2)](/\[Version[ ](.*?)\]/i)){const _0x1d179d=Number(RegExp['$1']);_0x1d179d!==VisuMZ[label][_0x19024d(0x3ab)]&&(alert('%1\x27s\x20version\x20does\x20not\x20match\x20plugin\x27s.\x20Please\x20update\x20it\x20in\x20the\x20Plugin\x20Manager.'['format'](_0x17b6dc,_0x1d179d)),SceneManager['exit']());}if(_0x395e6c[_0x19024d(0x4f2)](/\[Tier[ ](\d+)\]/i)){const _0x4ba53f=Number(RegExp['$1']);_0x4ba53f<tier?(alert(_0x19024d(0x3f2)[_0x19024d(0x4d8)](_0x17b6dc,_0x4ba53f,tier)),SceneManager['exit']()):tier=Math[_0x19024d(0x214)](_0x4ba53f,tier);}VisuMZ[_0x19024d(0x266)](VisuMZ[label][_0x19024d(0x18c)],_0x1ece77[_0x19024d(0x3d3)]);})(pluginData),VisuMZ['OperateValues']=function(_0x4df246,_0x81fde1,_0x45696e){switch(_0x45696e){case'=':return _0x81fde1;break;case'+':return _0x4df246+_0x81fde1;break;case'-':return _0x4df246-_0x81fde1;break;case'*':return _0x4df246*_0x81fde1;break;case'/':return _0x4df246/_0x81fde1;break;case'%':return _0x4df246%_0x81fde1;break;}return _0x4df246;},PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],'AutoMoveEvents',_0x3a1020=>{const _0x52b4b7=_0x494efb;VisuMZ['ConvertParams'](_0x3a1020,_0x3a1020);switch(_0x3a1020['Value']){case _0x52b4b7(0x3fc):$gameSystem[_0x52b4b7(0x239)](!![]);break;case _0x52b4b7(0x4f0):$gameSystem[_0x52b4b7(0x239)](![]);break;case _0x52b4b7(0x3bb):$gameSystem[_0x52b4b7(0x239)](!$gameSystem[_0x52b4b7(0x51d)]());break;}}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x2e7),_0x347eda=>{const _0x58fe98=_0x494efb;VisuMZ[_0x58fe98(0x266)](_0x347eda,_0x347eda);const _0xa51894=$gameTemp[_0x58fe98(0x276)](),_0x426fd8={'mapId':_0x347eda[_0x58fe98(0x35d)],'eventId':_0x347eda[_0x58fe98(0x2a9)]||_0xa51894[_0x58fe98(0x1f9)](),'pageId':_0x347eda[_0x58fe98(0x122)]};if(_0x426fd8[_0x58fe98(0x480)]<=0x0)_0x426fd8['mapId']=$gameMap?$gameMap[_0x58fe98(0x480)]():0x1;$gameTemp[_0x58fe98(0x276)]()[_0x58fe98(0x2f9)](_0x426fd8);}),PluginManager['registerCommand'](pluginData['name'],_0x494efb(0x396),_0xd6d0f1=>{const _0x5c001c=_0x494efb;VisuMZ['ConvertParams'](_0xd6d0f1,_0xd6d0f1);const _0x5d9c13=$gameTemp['getLastPluginCommandInterpreter'](),_0x13f8c7={'mapId':$gameMap?$gameMap[_0x5c001c(0x480)]():0x1,'eventId':_0x5d9c13[_0x5c001c(0x1f9)](),'pageId':_0xd6d0f1[_0x5c001c(0x122)]};$gameTemp[_0x5c001c(0x276)]()[_0x5c001c(0x2f9)](_0x13f8c7);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x45e),_0x46b080=>{const _0x5e5d22=_0x494efb;VisuMZ[_0x5e5d22(0x266)](_0x46b080,_0x46b080);const _0x4424e9=$gameTemp[_0x5e5d22(0x276)](),_0x4df640={'mapId':$gameMap?$gameMap['mapId']():0x1,'eventId':_0x4424e9[_0x5e5d22(0x1f9)]()},_0x4ba781=$gameMap[_0x5e5d22(0x115)](_0x4424e9[_0x5e5d22(0x1f9)]());if(!_0x4ba781)return;_0x4df640[_0x5e5d22(0x3ec)]=_0x4ba781[_0x5e5d22(0x5db)](_0x46b080[_0x5e5d22(0x3b7)]);if(!_0x4df640[_0x5e5d22(0x3ec)])return;$gameTemp['getLastPluginCommandInterpreter']()['pluginCommandCallEvent'](_0x4df640);}),Game_Event[_0x494efb(0x319)][_0x494efb(0x5db)]=function(_0x318083){const _0x2b4958=_0x494efb,_0x5c01ff=/<PAGE NAME:[ ](.*)>/i,_0x316d08=this['event']()[_0x2b4958(0x4bc)];_0x318083=(_0x318083||'')['toUpperCase']()[_0x2b4958(0x3c4)]();for(const _0x24f742 of _0x316d08){const _0x19d589=_0x24f742[_0x2b4958(0x3a8)][_0x2b4958(0x415)](_0x15a870=>[0x6c,0x198][_0x2b4958(0x568)](_0x15a870[_0x2b4958(0x4e0)]));for(const _0xe6d6cd of _0x19d589){const _0x3fe4e6=_0xe6d6cd['parameters'][0x0];if(_0x3fe4e6[_0x2b4958(0x4f2)](_0x5c01ff)){const _0x5481c3=String(RegExp['$1'])['toUpperCase']()[_0x2b4958(0x3c4)]();if(_0x5481c3===_0x318083){const _0x4db197=_0x316d08[_0x2b4958(0x430)](_0x24f742);return(_0x4db197+0x1)[_0x2b4958(0x437)](0x1,0x14);}}}}return 0x0;},PluginManager['registerCommand'](pluginData['name'],_0x494efb(0x1cf),_0x1b9d6b=>{const _0x58a628=_0x494efb;VisuMZ[_0x58a628(0x266)](_0x1b9d6b,_0x1b9d6b);switch(_0x1b9d6b[_0x58a628(0x375)]){case _0x58a628(0x4b3):$gameSystem[_0x58a628(0x41e)](!![]);break;case _0x58a628(0x19c):$gameSystem[_0x58a628(0x41e)](![]);break;case _0x58a628(0x3bb):$gameSystem[_0x58a628(0x41e)](!$gameSystem[_0x58a628(0x5a7)]());break;}}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x14b),_0x51eff3=>{const _0x41a11a=_0x494efb;VisuMZ['ConvertParams'](_0x51eff3,_0x51eff3);const _0x32a84a=$gameTemp[_0x41a11a(0x276)]();_0x51eff3[_0x41a11a(0x35d)]=_0x51eff3[_0x41a11a(0x35d)]||$gameMap[_0x41a11a(0x480)](),$gameSystem[_0x41a11a(0x43f)](_0x51eff3[_0x41a11a(0x35d)],_0x51eff3[_0x41a11a(0x2a9)]||_0x32a84a['eventId'](),_0x51eff3[_0x41a11a(0x440)],_0x51eff3[_0x41a11a(0x142)],_0x51eff3[_0x41a11a(0x178)],_0x51eff3[_0x41a11a(0x4d9)],![]);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x1eb),_0x3fead6=>{const _0x29422d=_0x494efb;VisuMZ[_0x29422d(0x266)](_0x3fead6,_0x3fead6);const _0x15c49c=$gameTemp[_0x29422d(0x276)]();_0x3fead6[_0x29422d(0x35d)]=_0x3fead6[_0x29422d(0x35d)]||$gameMap['mapId'](),$gameSystem[_0x29422d(0x43f)](_0x3fead6['MapId'],_0x3fead6['EventId']||_0x15c49c[_0x29422d(0x1f9)](),_0x3fead6[_0x29422d(0x440)],_0x3fead6['IconBufferX'],_0x3fead6[_0x29422d(0x178)],_0x3fead6[_0x29422d(0x4d9)],!![]);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x541),_0x3515ee=>{const _0x2b4ec3=_0x494efb;VisuMZ[_0x2b4ec3(0x266)](_0x3515ee,_0x3515ee);const _0x31fd6e=$gameTemp[_0x2b4ec3(0x276)]();_0x3515ee[_0x2b4ec3(0x35d)]=_0x3515ee[_0x2b4ec3(0x35d)]||$gameMap[_0x2b4ec3(0x480)](),$gameSystem[_0x2b4ec3(0x5f5)](_0x3515ee[_0x2b4ec3(0x35d)],_0x3515ee['EventId']||_0x31fd6e[_0x2b4ec3(0x1f9)]());}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],_0x494efb(0x1c7),_0x16a320=>{const _0x22ae36=_0x494efb;VisuMZ[_0x22ae36(0x266)](_0x16a320,_0x16a320);const _0x2dfc8c=$gameTemp[_0x22ae36(0x276)]();_0x16a320['MapId']=_0x16a320['MapId']||$gameMap[_0x22ae36(0x480)](),$gameSystem[_0x22ae36(0x1a3)](_0x16a320[_0x22ae36(0x35d)],_0x16a320[_0x22ae36(0x2a9)]||_0x2dfc8c['eventId']());}),PluginManager[_0x494efb(0x12b)](pluginData['name'],_0x494efb(0x55e),_0x37d932=>{const _0x2d2dda=_0x494efb;if($gameMap)for(const _0x4dd798 of $gameMap[_0x2d2dda(0x598)]()){_0x4dd798[_0x2d2dda(0x116)](),_0x4dd798['updateEventLabelText']();}if(SceneManager['isSceneMap']()){const _0x49333d=SceneManager['_scene'][_0x2d2dda(0x38e)];if(_0x49333d)_0x49333d['refreshEventLabels']();}}),PluginManager['registerCommand'](pluginData['name'],'EventLabelVisible',_0x3d6e2e=>{const _0x2545cb=_0x494efb;VisuMZ[_0x2545cb(0x266)](_0x3d6e2e,_0x3d6e2e);switch(_0x3d6e2e[_0x2545cb(0x2f3)]){case _0x2545cb(0x241):$gameSystem[_0x2545cb(0x1e2)](!![]);break;case'Hidden':$gameSystem['setEventLabelsVisible'](![]);break;case _0x2545cb(0x3bb):$gameSystem[_0x2545cb(0x1e2)](!$gameSystem[_0x2545cb(0x325)]());break;}}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x171),_0x1b4a8d=>{const _0x5d4b76=_0x494efb;VisuMZ['ConvertParams'](_0x1b4a8d,_0x1b4a8d);const _0x5b266d=$gameTemp[_0x5d4b76(0x276)]();if(!$gameMap)return;const _0x16427b=$gameMap[_0x5d4b76(0x115)](_0x1b4a8d[_0x5d4b76(0x2a9)]||_0x5b266d[_0x5d4b76(0x1f9)]());if(_0x16427b)_0x16427b[_0x5d4b76(0x26e)]();}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x3a1),_0x1d7cb4=>{const _0x471715=_0x494efb;VisuMZ[_0x471715(0x266)](_0x1d7cb4,_0x1d7cb4);const _0x505250=$gameTemp[_0x471715(0x276)](),_0x266f8a=_0x1d7cb4[_0x471715(0x35d)]||$gameMap[_0x471715(0x480)](),_0x3d4987=_0x1d7cb4[_0x471715(0x2a9)]||_0x505250[_0x471715(0x1f9)](),_0x3dc7b9=_0x1d7cb4[_0x471715(0x40a)]||0x0,_0x181891=_0x1d7cb4[_0x471715(0x4d0)]||0x0,_0x43841b=_0x1d7cb4['Direction']||0x2,_0x43cbaa=((_0x1d7cb4['PageId']||0x1)-0x1)[_0x471715(0x437)](0x0,0x13),_0xa819a1=_0x1d7cb4[_0x471715(0x478)]||0x0;$gameSystem['createSaveEventLocationData'](_0x266f8a,_0x3d4987,_0x3dc7b9,_0x181891,_0x43841b,_0x43cbaa,_0xa819a1);}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],_0x494efb(0x4a5),_0x373107=>{const _0x30f836=_0x494efb;VisuMZ['ConvertParams'](_0x373107,_0x373107);const _0x5a7780=$gameTemp[_0x30f836(0x276)](),_0x1d6567=_0x373107[_0x30f836(0x35d)]||$gameMap[_0x30f836(0x480)](),_0x39b907=_0x373107[_0x30f836(0x2a9)]||_0x5a7780[_0x30f836(0x1f9)]();$gameSystem['deleteSavedEventLocationKey'](_0x1d6567,_0x39b907);}),VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x51c)]=function(_0x5ecc55,_0x15e6d7){const _0x358dc1=_0x494efb;_0x15e6d7=_0x15e6d7||{},_0x5ecc55[_0x358dc1(0x326)]={'fadeIn':_0x15e6d7[_0x358dc1(0x351)]||0x0,'fadeOut':_0x15e6d7[_0x358dc1(0x29d)]||0x0},_0x5ecc55[_0x358dc1(0x465)]={'x':_0x15e6d7[_0x358dc1(0x4de)]||0x0,'y':_0x15e6d7[_0x358dc1(0x306)]||0x0},_0x5ecc55[_0x358dc1(0x287)]={'x':_0x15e6d7['endOffsetX']||0x0,'y':_0x15e6d7[_0x358dc1(0x48c)]||0x0},_0x5ecc55[_0x358dc1(0x414)]={'x':_0x15e6d7[_0x358dc1(0x234)]||0x0,'y':_0x15e6d7[_0x358dc1(0x463)]||0x0},_0x5ecc55[_0x358dc1(0x57b)]={'x':_0x15e6d7[_0x358dc1(0x47b)]||0x0,'y':_0x15e6d7[_0x358dc1(0x17d)]||0x0},_0x5ecc55['angle']={'start':_0x15e6d7[_0x358dc1(0x378)]||0x0,'end':_0x15e6d7[_0x358dc1(0x2b4)]||0x0},_0x5ecc55[_0x358dc1(0x455)]={'arc':_0x15e6d7[_0x358dc1(0x56b)]||0x0};},PluginManager[_0x494efb(0x12b)](pluginData['name'],'MsgPopupPlayer',_0x36176a=>{const _0x45c40d=_0x494efb;if(!SceneManager[_0x45c40d(0x609)]())return;if(!Imported[_0x45c40d(0x5e5)]){$gameTemp[_0x45c40d(0x1e5)]()&&alert('VisuMZ_1_MessageCore\x20is\x20required\x20to\x20run\x20'+_0x45c40d(0x3e3));return;}VisuMZ[_0x45c40d(0x266)](_0x36176a,_0x36176a);const _0x3c9a9c={'text':_0x36176a['MessageText']||'','duration':Math[_0x45c40d(0x214)](_0x36176a[_0x45c40d(0x135)]||0x3c,0xc)},_0xb5c45c=_0x36176a[_0x45c40d(0x32b)]||{};VisuMZ['EventsMoveCore'][_0x45c40d(0x51c)](_0x3c9a9c,_0xb5c45c);const _0x197165=SceneManager[_0x45c40d(0x163)]['_spriteset'];if(_0x197165){const _0x495ce0=$gamePlayer;_0x197165[_0x45c40d(0x1e7)](_0x495ce0,_0x3c9a9c);}}),PluginManager[_0x494efb(0x12b)](pluginData['name'],_0x494efb(0x58d),_0x517993=>{const _0x479388=_0x494efb;if(!SceneManager[_0x479388(0x609)]())return;if(!Imported['VisuMZ_1_MessageCore']){$gameTemp['isPlaytest']()&&alert(_0x479388(0x531)+_0x479388(0x3e3));return;}VisuMZ[_0x479388(0x266)](_0x517993,_0x517993);const _0x5184b9=_0x517993[_0x479388(0x247)]||0x0,_0x4e171c={'text':_0x517993['MessageText']||'','duration':Math[_0x479388(0x214)](_0x517993[_0x479388(0x135)]||0x3c,0xc)},_0x192c62=_0x517993[_0x479388(0x32b)]||{};VisuMZ[_0x479388(0x5f3)][_0x479388(0x51c)](_0x4e171c,_0x192c62);const _0x578565=SceneManager[_0x479388(0x163)][_0x479388(0x38e)];if(_0x578565){const _0x295110=$gamePlayer[_0x479388(0x184)]()[_0x479388(0x57d)](_0x5184b9);_0x578565[_0x479388(0x1e7)](_0x295110,_0x4e171c);}}),PluginManager[_0x494efb(0x12b)](pluginData['name'],_0x494efb(0x3fe),_0x3cf1e9=>{const _0x34cd6d=_0x494efb;if(!SceneManager[_0x34cd6d(0x609)]())return;if(!Imported['VisuMZ_1_MessageCore']){$gameTemp[_0x34cd6d(0x1e5)]()&&alert('VisuMZ_1_MessageCore\x20is\x20required\x20to\x20run\x20'+_0x34cd6d(0x3e3));return;}VisuMZ['ConvertParams'](_0x3cf1e9,_0x3cf1e9);const _0x3676de=$gameTemp[_0x34cd6d(0x276)](),_0x46e260=_0x3cf1e9[_0x34cd6d(0x2a9)]||(_0x3676de?_0x3676de['eventId']():0x1),_0x5d0ac3={'text':_0x3cf1e9[_0x34cd6d(0x5a6)]||'','duration':Math[_0x34cd6d(0x214)](_0x3cf1e9[_0x34cd6d(0x135)]||0x3c,0xc)},_0x3c3964=_0x3cf1e9['PopupExtra']||{};VisuMZ[_0x34cd6d(0x5f3)]['ApplyPopupExtraSettings'](_0x5d0ac3,_0x3c3964);const _0x254792=SceneManager[_0x34cd6d(0x163)][_0x34cd6d(0x38e)];if(_0x254792){const _0x447006=$gameMap[_0x34cd6d(0x115)](_0x46e260);_0x254792[_0x34cd6d(0x1e7)](_0x447006,_0x5d0ac3);}}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],_0x494efb(0x4d2),_0x3953f9=>{const _0x5aff48=_0x494efb;if(!SceneManager[_0x5aff48(0x609)]())return;if(!Imported[_0x5aff48(0x5e5)]){$gameTemp[_0x5aff48(0x1e5)]()&&alert(_0x5aff48(0x531)+_0x5aff48(0x3e3));return;}VisuMZ[_0x5aff48(0x266)](_0x3953f9,_0x3953f9);const _0x197fcb={'text':_0x3953f9[_0x5aff48(0x5a6)]||'','duration':Math[_0x5aff48(0x214)](_0x3953f9[_0x5aff48(0x135)]||0x3c,0xc),'tileCoordinates':{'x':Math[_0x5aff48(0x433)](_0x3953f9[_0x5aff48(0x349)]||0x0),'y':Math['round'](_0x3953f9['TileY']||0x0)}},_0xf69214=_0x3953f9[_0x5aff48(0x32b)]||{};VisuMZ['EventsMoveCore']['ApplyPopupExtraSettings'](_0x197fcb,_0xf69214);const _0x3ce135=SceneManager[_0x5aff48(0x163)]['_spriteset'];_0x3ce135&&_0x3ce135[_0x5aff48(0x4a8)](_0x197fcb);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x160),_0x3dc95f=>{const _0xe42397=_0x494efb;VisuMZ['ConvertParams'](_0x3dc95f,_0x3dc95f);const _0x583278=_0x3dc95f['CommonEventID'];$gameTimer[_0xe42397(0x4f8)](_0x583278);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x162),_0x556dd6=>{const _0x43b20c=_0x494efb;$gameTimer[_0x43b20c(0x4f8)](0x0);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],'EventTimerFramesGain',_0x1b1abd=>{const _0x1af4ac=_0x494efb;if(!$gameTimer['isWorking']())return;VisuMZ[_0x1af4ac(0x266)](_0x1b1abd,_0x1b1abd);let _0x1b83bf=0x0;_0x1b83bf+=_0x1b1abd[_0x1af4ac(0x342)],_0x1b83bf+=_0x1b1abd[_0x1af4ac(0x588)]*0x3c,_0x1b83bf+=_0x1b1abd[_0x1af4ac(0x41c)]*0x3c*0x3c,_0x1b83bf+=_0x1b1abd[_0x1af4ac(0x56a)]*0x3c*0x3c*0x3c,$gameTimer[_0x1af4ac(0x2c2)](_0x1b83bf);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x124),_0x2d4655=>{const _0x290fe6=_0x494efb;if(!$gameTimer[_0x290fe6(0x1bf)]())return;VisuMZ[_0x290fe6(0x266)](_0x2d4655,_0x2d4655);let _0x30612c=0x0;_0x30612c+=_0x2d4655[_0x290fe6(0x342)],_0x30612c+=_0x2d4655[_0x290fe6(0x588)]*0x3c,_0x30612c+=_0x2d4655['Minutes']*0x3c*0x3c,_0x30612c+=_0x2d4655['Hours']*0x3c*0x3c*0x3c,$gameTimer[_0x290fe6(0x208)](_0x30612c);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],'EventTimerPause',_0x5241f0=>{const _0x5003e2=_0x494efb;if(!$gameTimer[_0x5003e2(0x1bf)]())return;$gameTimer[_0x5003e2(0x590)]();}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x4f6),_0x281a90=>{const _0x52da73=_0x494efb;if(!$gameTimer[_0x52da73(0x1bf)]())return;$gameTimer[_0x52da73(0x52d)]();}),PluginManager[_0x494efb(0x12b)](pluginData['name'],_0x494efb(0x500),_0x388a5b=>{const _0x4a6c42=_0x494efb;VisuMZ[_0x4a6c42(0x266)](_0x388a5b,_0x388a5b);const _0x262be7=_0x388a5b['Speed']||0x0;$gameTimer[_0x4a6c42(0x5fd)](_0x262be7);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x3c6),_0x57ae4e=>{const _0x50e5ec=_0x494efb;VisuMZ[_0x50e5ec(0x266)](_0x57ae4e,_0x57ae4e);const _0x3f8809=!_0x57ae4e['Chase'];$gameSystem[_0x50e5ec(0x2cd)](_0x3f8809);}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],_0x494efb(0x335),_0x13e552=>{const _0x33e30f=_0x494efb;VisuMZ[_0x33e30f(0x266)](_0x13e552,_0x13e552);const _0x714d16=(_0x13e552['FollowerID']||0x0)-0x1,_0x5e408d=!_0x13e552[_0x33e30f(0x43b)],_0x3f6157=$gamePlayer[_0x33e30f(0x184)]()[_0x33e30f(0x57d)](_0x714d16);if(_0x3f6157)_0x3f6157['setChaseOff'](_0x5e408d);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x585),_0x2aaf1a=>{const _0x42ada3=_0x494efb;VisuMZ[_0x42ada3(0x266)](_0x2aaf1a,_0x2aaf1a);const _0x4da6a5=_0x2aaf1a[_0x42ada3(0x242)];$gameSystem[_0x42ada3(0x2da)](_0x4da6a5);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x4fc),_0x28e28e=>{const _0x5c0d74=_0x494efb;VisuMZ[_0x5c0d74(0x266)](_0x28e28e,_0x28e28e),$gameSystem[_0x5c0d74(0x2da)](0x0),$gameSystem[_0x5c0d74(0x2cd)](![]);for(const _0x1b0f9e of $gamePlayer['followers']()['_data']){if(_0x1b0f9e)_0x1b0f9e[_0x5c0d74(0x3cd)](![]);}}),PluginManager['registerCommand'](pluginData['name'],'SwitchGetSelfSwitchABCD',_0x5ce2ce=>{const _0xf8795f=_0x494efb;VisuMZ['ConvertParams'](_0x5ce2ce,_0x5ce2ce);const _0x4f50d2=$gameTemp[_0xf8795f(0x276)]();_0x5ce2ce['MapId']=_0x5ce2ce[_0xf8795f(0x35d)]||$gameMap[_0xf8795f(0x480)]();const _0x6387de=[_0x5ce2ce[_0xf8795f(0x35d)],_0x5ce2ce['EventId']||_0x4f50d2['eventId'](),_0x5ce2ce[_0xf8795f(0x4dd)]],_0x381555=_0x5ce2ce['TargetSwitchId'],_0x5ccdf9=$gameSelfSwitches[_0xf8795f(0x374)](_0x6387de)||![];$gameSwitches['setValue'](_0x381555,_0x5ccdf9);}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],_0x494efb(0x201),_0x39455a=>{const _0x58776e=_0x494efb;VisuMZ[_0x58776e(0x266)](_0x39455a,_0x39455a);const _0x5a1a0c=$gameTemp[_0x58776e(0x276)]();_0x39455a[_0x58776e(0x35d)]=_0x39455a[_0x58776e(0x35d)]||$gameMap[_0x58776e(0x480)]();const _0x5049d1=[_0x39455a['MapId'],_0x39455a[_0x58776e(0x2a9)]||_0x5a1a0c['eventId'](),_0x58776e(0x33e)[_0x58776e(0x4d8)](_0x39455a['SwitchId'])],_0x551914=_0x39455a[_0x58776e(0x3e2)],_0x5b5cf3=$gameSelfSwitches[_0x58776e(0x374)](_0x5049d1)||![];$gameSwitches[_0x58776e(0x1be)](_0x551914,_0x5b5cf3);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x477),_0x411154=>{const _0x39a5e3=_0x494efb;VisuMZ[_0x39a5e3(0x266)](_0x411154,_0x411154);const _0x443f38=$gameTemp[_0x39a5e3(0x276)]();_0x411154[_0x39a5e3(0x35d)]=_0x411154[_0x39a5e3(0x35d)]||$gameMap[_0x39a5e3(0x480)]();const _0x2a8ec5=[_0x411154[_0x39a5e3(0x35d)],_0x411154[_0x39a5e3(0x2a9)]||_0x443f38['eventId'](),_0x39a5e3(0x146)[_0x39a5e3(0x4d8)](_0x411154['VariableId'])],_0xcd5663=_0x411154[_0x39a5e3(0x31d)],_0x3a066c=$gameSelfSwitches[_0x39a5e3(0x374)](_0x2a8ec5)||![];$gameVariables[_0x39a5e3(0x1be)](_0xcd5663,_0x3a066c);}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],'MorphEventTo',_0x4ed1e9=>{const _0x42916f=_0x494efb;VisuMZ['ConvertParams'](_0x4ed1e9,_0x4ed1e9);if(!$gameMap)return;const _0x1f415a=$gameTemp[_0x42916f(0x276)](),_0x3f7cb4=_0x4ed1e9[_0x42916f(0x5c4)];_0x4ed1e9[_0x42916f(0x158)]=_0x4ed1e9['Step1MapId']||$gameMap[_0x42916f(0x480)](),_0x4ed1e9[_0x42916f(0x206)]=_0x4ed1e9[_0x42916f(0x206)]||$gameMap[_0x42916f(0x480)](),_0x4ed1e9[_0x42916f(0x29b)]=_0x4ed1e9['TemplateName'][_0x42916f(0x30c)]()[_0x42916f(0x3c4)]();if(!_0x3f7cb4&&_0x4ed1e9['Step1MapId']!==$gameMap[_0x42916f(0x480)]())return;if($gameMap[_0x42916f(0x480)]()===_0x4ed1e9[_0x42916f(0x158)]){const _0x48a5aa=$gameMap[_0x42916f(0x115)](_0x4ed1e9[_0x42916f(0x450)]||_0x1f415a[_0x42916f(0x1f9)]());if(!_0x48a5aa)return;_0x4ed1e9[_0x42916f(0x29b)]!==_0x42916f(0x281)?_0x48a5aa['morphIntoTemplate'](_0x4ed1e9[_0x42916f(0x29b)]):_0x48a5aa['morphInto'](_0x4ed1e9[_0x42916f(0x206)],_0x4ed1e9[_0x42916f(0x3e8)]||_0x1f415a[_0x42916f(0x1f9)]());}_0x3f7cb4&&$gameSystem[_0x42916f(0x29a)](_0x4ed1e9[_0x42916f(0x158)],_0x4ed1e9[_0x42916f(0x450)],_0x4ed1e9[_0x42916f(0x29b)],_0x4ed1e9[_0x42916f(0x206)],_0x4ed1e9[_0x42916f(0x3e8)]);}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],'MorphEventRemove',_0x314590=>{const _0x54061b=_0x494efb;VisuMZ[_0x54061b(0x266)](_0x314590,_0x314590);if(!$gameMap)return;const _0x139946=$gameTemp['getLastPluginCommandInterpreter']();_0x314590[_0x54061b(0x35d)]=_0x314590[_0x54061b(0x35d)]||$gameMap['mapId']();if($gameMap[_0x54061b(0x480)]()===_0x314590['MapId']){const _0x1eae28=$gameMap[_0x54061b(0x115)](_0x314590[_0x54061b(0x2a9)]||_0x139946[_0x54061b(0x1f9)]());_0x1eae28[_0x54061b(0x141)]();}_0x314590[_0x54061b(0x25c)]&&$gameSystem[_0x54061b(0x21a)](_0x314590[_0x54061b(0x35d)],_0x314590[_0x54061b(0x2a9)]||_0x139946[_0x54061b(0x1f9)]());}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x59c),_0x452a19=>{const _0x3f3a78=_0x494efb;VisuMZ[_0x3f3a78(0x266)](_0x452a19,_0x452a19),$gameSystem[_0x3f3a78(0x2f8)]($gamePlayer,_0x452a19[_0x3f3a78(0x440)],_0x452a19[_0x3f3a78(0x142)],_0x452a19[_0x3f3a78(0x178)],_0x452a19['IconBlendMode']);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x5b0),_0x361b01=>{const _0x52115b=_0x494efb;VisuMZ[_0x52115b(0x266)](_0x361b01,_0x361b01),$gameSystem[_0x52115b(0x14f)]($gamePlayer);}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],'PlayerMovementChange',_0x56af91=>{const _0x3da889=_0x494efb;VisuMZ[_0x3da889(0x266)](_0x56af91,_0x56af91),$gameSystem[_0x3da889(0x228)](!_0x56af91[_0x3da889(0x4b3)]);}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],'PlayerMovementDiagonal',_0x118bfc=>{const _0x579b62=_0x494efb;VisuMZ[_0x579b62(0x266)](_0x118bfc,_0x118bfc),$gameSystem[_0x579b62(0x35f)](_0x118bfc[_0x579b62(0x356)]);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x2b6),_0x9dee5d=>{const _0x3e737e=_0x494efb;VisuMZ[_0x3e737e(0x266)](_0x9dee5d,_0x9dee5d);const _0x19382c=_0x9dee5d[_0x3e737e(0x35d)]||$gameMap[_0x3e737e(0x480)]();$gameSelfSwitches[_0x3e737e(0x555)](_0x19382c);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x3ac),_0x4a7b7f=>{const _0x1a012f=_0x494efb;VisuMZ[_0x1a012f(0x266)](_0x4a7b7f,_0x4a7b7f);const _0x91a619=$gameTemp[_0x1a012f(0x276)]();_0x4a7b7f[_0x1a012f(0x35d)]=_0x4a7b7f['MapId']||$gameMap[_0x1a012f(0x480)]();const _0x1e16a3=[_0x4a7b7f[_0x1a012f(0x35d)],_0x4a7b7f['EventId']||_0x91a619['eventId'](),_0x4a7b7f[_0x1a012f(0x4dd)]];switch(_0x4a7b7f['Value']){case'ON':$gameSelfSwitches[_0x1a012f(0x1be)](_0x1e16a3,!![]);break;case _0x1a012f(0x13a):$gameSelfSwitches['setValue'](_0x1e16a3,![]);break;case'Toggle':$gameSelfSwitches['setValue'](_0x1e16a3,!$gameSelfSwitches[_0x1a012f(0x374)](_0x1e16a3));break;}}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x2d5),_0x55cd83=>{const _0x51a239=_0x494efb;VisuMZ[_0x51a239(0x266)](_0x55cd83,_0x55cd83);const _0xf5b21f=$gameTemp['getLastPluginCommandInterpreter']();_0x55cd83[_0x51a239(0x35d)]=_0x55cd83[_0x51a239(0x35d)]||$gameMap[_0x51a239(0x480)]();const _0x148a0e=[_0x55cd83[_0x51a239(0x35d)],_0x55cd83[_0x51a239(0x2a9)]||_0xf5b21f[_0x51a239(0x1f9)](),_0x51a239(0x33e)[_0x51a239(0x4d8)](_0x55cd83['SwitchId'])];switch(_0x55cd83[_0x51a239(0x375)]){case'ON':$gameSelfSwitches[_0x51a239(0x1be)](_0x148a0e,!![]);break;case _0x51a239(0x13a):$gameSelfSwitches[_0x51a239(0x1be)](_0x148a0e,![]);break;case _0x51a239(0x3bb):$gameSelfSwitches[_0x51a239(0x1be)](_0x148a0e,!$gameSelfSwitches[_0x51a239(0x374)](_0x148a0e));break;}}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],_0x494efb(0x291),_0x16ffb6=>{const _0x1237ef=_0x494efb;VisuMZ['ConvertParams'](_0x16ffb6,_0x16ffb6);const _0x1b1a9e=$gameTemp[_0x1237ef(0x276)]();_0x16ffb6[_0x1237ef(0x35d)]=_0x16ffb6[_0x1237ef(0x35d)]||$gameMap[_0x1237ef(0x480)]();const _0x5d15e1=[_0x16ffb6[_0x1237ef(0x35d)],_0x16ffb6[_0x1237ef(0x2a9)]||_0x1b1a9e[_0x1237ef(0x1f9)](),_0x1237ef(0x146)[_0x1237ef(0x4d8)](_0x16ffb6['VariableId'])],_0x5eb2a4=VisuMZ[_0x1237ef(0x1b8)]($gameSelfSwitches[_0x1237ef(0x374)](_0x5d15e1),_0x16ffb6[_0x1237ef(0x375)],_0x16ffb6['Operation']);$gameSelfSwitches['setValue'](_0x5d15e1,_0x5eb2a4);}),PluginManager['registerCommand'](pluginData[_0x494efb(0x3b9)],_0x494efb(0x5b3),_0xf220a6=>{const _0xde7233=_0x494efb;$gamePlayer[_0xde7233(0x137)]=!![];}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x21e),_0x5b9e57=>{const _0x107f97=_0x494efb;$gamePlayer[_0x107f97(0x251)]=!![];}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x4a4),_0x105b15=>{$gamePlayer['_noEventMovementShadow']=!![];}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x5f2),_0x1dd9ce=>{$gamePlayer['_noMovementShadow']=![];}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x3d4),_0x154748=>{const _0x492697=_0x494efb;$gamePlayer[_0x492697(0x251)]=![];}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x219),_0x64df8b=>{$gamePlayer['_noEventMovementShadow']=!![];}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x253),_0x1f0a82=>{const _0x4060d9=_0x494efb;VisuMZ[_0x4060d9(0x266)](_0x1f0a82,_0x1f0a82);const _0x341a32=$gameTemp[_0x4060d9(0x276)](),_0x2f9cad={'template':_0x1f0a82[_0x4060d9(0x29b)],'mapId':_0x1f0a82[_0x4060d9(0x35d)]||$gameMap[_0x4060d9(0x480)](),'eventId':_0x1f0a82[_0x4060d9(0x2a9)]||_0x341a32[_0x4060d9(0x1f9)](),'x':_0x1f0a82['PosX'],'y':_0x1f0a82[_0x4060d9(0x4d0)],'spawnPreserved':_0x1f0a82[_0x4060d9(0x2a1)],'spawnEventId':$gameMap['_spawnedEvents']['length']+0x3e8},_0x1957d8=_0x1f0a82[_0x4060d9(0x454)]||0x0;if(!VisuMZ['PreloadedMaps'][_0x2f9cad[_0x4060d9(0x480)]]&&_0x2f9cad[_0x4060d9(0x480)]!==$gameMap['mapId']()){let _0x2fd3ee=_0x4060d9(0x3d0)[_0x4060d9(0x4d8)](_0x2f9cad[_0x4060d9(0x480)]);_0x2fd3ee+=_0x4060d9(0x286),_0x2fd3ee+=_0x4060d9(0x3b6),_0x2fd3ee+=_0x4060d9(0x4ec),_0x2fd3ee+=_0x4060d9(0x1a5)[_0x4060d9(0x4d8)](_0x2f9cad['mapId']),alert(_0x2fd3ee);return;}const _0x503da9=$gameMap['prepareSpawnedEventAtXY'](_0x2f9cad,_0x1f0a82['Collision'],_0x1f0a82['Passability']);_0x1957d8&&$gameSwitches[_0x4060d9(0x1be)](_0x1957d8,!!_0x503da9);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x5b1),_0x1d5317=>{const _0x37d009=_0x494efb;VisuMZ['ConvertParams'](_0x1d5317,_0x1d5317);const _0x28f242=$gameTemp[_0x37d009(0x276)](),_0x1cbd09={'template':_0x1d5317[_0x37d009(0x29b)],'mapId':_0x1d5317[_0x37d009(0x35d)]||$gameMap['mapId'](),'eventId':_0x1d5317['EventId']||_0x28f242[_0x37d009(0x1f9)](),'x':-0x1,'y':-0x1,'spawnPreserved':_0x1d5317[_0x37d009(0x2a1)],'spawnEventId':$gameMap[_0x37d009(0x2cb)][_0x37d009(0x2df)]+0x3e8},_0x57ea70=_0x1d5317[_0x37d009(0x454)]||0x0;if(!VisuMZ['PreloadedMaps'][_0x1cbd09[_0x37d009(0x480)]]&&_0x1cbd09[_0x37d009(0x480)]!==$gameMap[_0x37d009(0x480)]()){let _0x51e101='You\x20do\x20not\x20have\x20Map\x20%1\x20added\x20to\x20the\x20list\x0a'[_0x37d009(0x4d8)](_0x1cbd09[_0x37d009(0x480)]);_0x51e101+=_0x37d009(0x286),_0x51e101+=_0x37d009(0x3b6),_0x51e101+=_0x37d009(0x4ec),_0x51e101+=_0x37d009(0x1a5)[_0x37d009(0x4d8)](_0x1cbd09[_0x37d009(0x480)]),alert(_0x51e101);return;}const _0x4e89b9=$gameMap[_0x37d009(0x1a4)](_0x1cbd09,_0x1d5317[_0x37d009(0x39f)],_0x1d5317[_0x37d009(0x33d)],_0x1d5317['Passability']);_0x57ea70&&$gameSwitches[_0x37d009(0x1be)](_0x57ea70,!!_0x4e89b9);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x522),_0x5d924d=>{const _0xa8b50c=_0x494efb;VisuMZ[_0xa8b50c(0x266)](_0x5d924d,_0x5d924d);const _0x4baf19=$gameTemp[_0xa8b50c(0x276)](),_0x87b3bf={'template':_0x5d924d[_0xa8b50c(0x29b)],'mapId':_0x5d924d[_0xa8b50c(0x35d)]||$gameMap[_0xa8b50c(0x480)](),'eventId':_0x5d924d[_0xa8b50c(0x2a9)]||_0x4baf19['eventId'](),'x':-0x1,'y':-0x1,'spawnPreserved':_0x5d924d[_0xa8b50c(0x2a1)],'spawnEventId':$gameMap['_spawnedEvents'][_0xa8b50c(0x2df)]+0x3e8},_0x3bab6c=_0x5d924d[_0xa8b50c(0x454)]||0x0;if(!VisuMZ[_0xa8b50c(0x556)][_0x87b3bf[_0xa8b50c(0x480)]]&&_0x87b3bf['mapId']!==$gameMap['mapId']()){let _0x38373b=_0xa8b50c(0x3d0)[_0xa8b50c(0x4d8)](_0x87b3bf[_0xa8b50c(0x480)]);_0x38373b+=_0xa8b50c(0x286),_0x38373b+='Set\x20this\x20up\x20in\x20Events\x20&\x20Movement\x20Core\x27s\x0a',_0x38373b+=_0xa8b50c(0x4ec),_0x38373b+=_0xa8b50c(0x1a5)[_0xa8b50c(0x4d8)](_0x87b3bf[_0xa8b50c(0x480)]),alert(_0x38373b);return;}const _0x6009a7=$gameMap[_0xa8b50c(0x1d8)](_0x87b3bf,_0x5d924d['TerrainTags'],_0x5d924d[_0xa8b50c(0x33d)],_0x5d924d[_0xa8b50c(0x1b4)]);_0x3bab6c&&$gameSwitches[_0xa8b50c(0x1be)](_0x3bab6c,!!_0x6009a7);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x423),_0x400810=>{const _0xb08f16=_0x494efb;VisuMZ[_0xb08f16(0x266)](_0x400810,_0x400810);const _0x506d63=$gameTemp[_0xb08f16(0x276)]();$gameMap[_0xb08f16(0x18f)](_0x400810[_0xb08f16(0x233)]||_0x506d63[_0xb08f16(0x1f9)]());}),PluginManager['registerCommand'](pluginData['name'],_0x494efb(0x442),_0x3c4e70=>{const _0x4730c2=_0x494efb;VisuMZ[_0x4730c2(0x266)](_0x3c4e70,_0x3c4e70);const _0x36cff9=_0x3c4e70[_0x4730c2(0x40a)],_0x3371e1=_0x3c4e70[_0x4730c2(0x4d0)];$gameMap[_0x4730c2(0x5aa)](_0x36cff9,_0x3371e1);}),PluginManager[_0x494efb(0x12b)](pluginData['name'],_0x494efb(0x118),_0x22c229=>{const _0x184f89=_0x494efb;VisuMZ[_0x184f89(0x266)](_0x22c229,_0x22c229),$gameMap[_0x184f89(0x57c)](_0x22c229[_0x184f89(0x39f)]);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x15b),_0x23cc89=>{const _0x42abc4=_0x494efb;VisuMZ[_0x42abc4(0x266)](_0x23cc89,_0x23cc89),$gameMap[_0x42abc4(0x537)](_0x23cc89[_0x42abc4(0x2f5)]);}),PluginManager[_0x494efb(0x12b)](pluginData[_0x494efb(0x3b9)],_0x494efb(0x183),_0x2a1f53=>{const _0x466f3b=_0x494efb;VisuMZ[_0x466f3b(0x266)](_0x2a1f53,_0x2a1f53),$gameMap[_0x466f3b(0x4f3)]();}),VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x327)]=Scene_Boot[_0x494efb(0x319)]['onDatabaseLoaded'],Scene_Boot[_0x494efb(0x319)][_0x494efb(0x479)]=function(){const _0x5a4dc2=_0x494efb;VisuMZ[_0x5a4dc2(0x5f3)][_0x5a4dc2(0x327)]['call'](this),this['process_VisuMZ_EventsMoveCore_LoadTemplateMaps'](),this[_0x5a4dc2(0x5cf)]();if(VisuMZ[_0x5a4dc2(0x5f3)][_0x5a4dc2(0x408)])VisuMZ[_0x5a4dc2(0x5f3)][_0x5a4dc2(0x408)][_0x5a4dc2(0x4b9)]();},VisuMZ[_0x494efb(0x556)]=[],VisuMZ[_0x494efb(0x3f6)]={},Scene_Boot[_0x494efb(0x319)]['process_VisuMZ_EventsMoveCore_LoadTemplateMaps']=function(){const _0x451531=_0x494efb;if(DataManager[_0x451531(0x5dd)]()||DataManager['isEventTest']())return;const _0x152942=VisuMZ[_0x451531(0x5f3)][_0x451531(0x18c)]['Template'],_0x5299d5=_0x152942[_0x451531(0x5a5)]['slice'](0x0);for(const _0x1e9b17 of _0x152942[_0x451531(0x567)]){_0x1e9b17[_0x451531(0x2ef)]=_0x1e9b17[_0x451531(0x2ef)][_0x451531(0x30c)]()['trim'](),VisuMZ[_0x451531(0x3f6)][_0x1e9b17[_0x451531(0x2ef)]]=_0x1e9b17;if(!_0x5299d5[_0x451531(0x568)](_0x1e9b17[_0x451531(0x574)]))_0x5299d5[_0x451531(0x436)](_0x1e9b17[_0x451531(0x574)]);}for(const _0x4aafaf of _0x5299d5){if(VisuMZ['PreloadedMaps'][_0x4aafaf])continue;const _0x367168=_0x451531(0x140)[_0x451531(0x4d8)](_0x4aafaf[_0x451531(0x4a2)](0x3)),_0x2ea54f=_0x451531(0x546)[_0x451531(0x4d8)](_0x4aafaf);DataManager[_0x451531(0x506)](_0x2ea54f,_0x367168),setTimeout(this['VisuMZ_Setup_Preload_Map']['bind'](this,_0x4aafaf,_0x2ea54f),0x64);}},Scene_Boot[_0x494efb(0x319)][_0x494efb(0x405)]=function(_0x19dc9c,_0x4cd518){const _0x4b4f35=_0x494efb;window[_0x4cd518]?(VisuMZ['PreloadedMaps'][_0x19dc9c]=window[_0x4cd518],window[_0x4cd518]=undefined):setTimeout(this['VisuMZ_Setup_Preload_Map'][_0x4b4f35(0x488)](this,_0x19dc9c,_0x4cd518),0x64);},VisuMZ['AdvancedSwitches']=[],VisuMZ[_0x494efb(0x2a3)]=[],VisuMZ[_0x494efb(0x138)]=[],VisuMZ[_0x494efb(0x23c)]={},VisuMZ[_0x494efb(0x2c3)]=[],VisuMZ['SelfVariables']=[],VisuMZ['MapVariables']=[],VisuMZ['RefVariables']={},Scene_Boot[_0x494efb(0x319)][_0x494efb(0x5cf)]=function(){const _0x51bc85=_0x494efb;for(let _0x1df21e=0x1;_0x1df21e<$dataSystem['switches']['length'];_0x1df21e++){if($dataSystem['switches'][_0x1df21e][_0x51bc85(0x4f2)](/<JS>\s*([\s\S]*)\s*<\/JS>/i))VisuMZ[_0x51bc85(0x1c4)][_0x51bc85(0x436)](_0x1df21e);if($dataSystem['switches'][_0x1df21e][_0x51bc85(0x4f2)](/<SELF>/i))VisuMZ[_0x51bc85(0x2a3)][_0x51bc85(0x436)](_0x1df21e);if($dataSystem['switches'][_0x1df21e]['match'](/<MAP>/i))VisuMZ[_0x51bc85(0x138)][_0x51bc85(0x436)](_0x1df21e);if($dataSystem[_0x51bc85(0x4c4)][_0x1df21e][_0x51bc85(0x4f2)](/\(\((.*)\)\)/i)){const _0x2773ec=String(RegExp['$1'])['toUpperCase']()[_0x51bc85(0x3c4)]();VisuMZ[_0x51bc85(0x23c)][_0x2773ec]=_0x1df21e;}else{if($dataSystem[_0x51bc85(0x4c4)][_0x1df21e][_0x51bc85(0x4f2)](/\（\（(.*)\）\）/i)){const _0x46a277=String(RegExp['$1'])[_0x51bc85(0x30c)]()[_0x51bc85(0x3c4)]();VisuMZ[_0x51bc85(0x23c)][_0x46a277]=_0x1df21e;}}}for(let _0x336542=0x1;_0x336542<$dataSystem[_0x51bc85(0x26f)][_0x51bc85(0x2df)];_0x336542++){if($dataSystem[_0x51bc85(0x26f)][_0x336542][_0x51bc85(0x4f2)](/<JS>\s*([\s\S]*)\s*<\/JS>/i))VisuMZ[_0x51bc85(0x2c3)][_0x51bc85(0x436)](_0x336542);if($dataSystem[_0x51bc85(0x26f)][_0x336542][_0x51bc85(0x4f2)](/<SELF>/i))VisuMZ[_0x51bc85(0x330)][_0x51bc85(0x436)](_0x336542);if($dataSystem[_0x51bc85(0x26f)][_0x336542][_0x51bc85(0x4f2)](/<MAP>/i))VisuMZ[_0x51bc85(0x1fe)]['push'](_0x336542);if($dataSystem[_0x51bc85(0x26f)][_0x336542]['match'](/\(\((.*)\)\)/i)){const _0x3af2a9=String(RegExp['$1'])[_0x51bc85(0x30c)]()[_0x51bc85(0x3c4)]();VisuMZ[_0x51bc85(0x484)][_0x3af2a9]=_0x336542;}else{if($dataSystem[_0x51bc85(0x26f)][_0x336542][_0x51bc85(0x4f2)](/\（\（(.*)\）\）/i)){const _0x50d128=String(RegExp['$1'])[_0x51bc85(0x30c)]()['trim']();VisuMZ['RefVariables'][_0x50d128]=_0x336542;}}}},VisuMZ['EventsMoveCore'][_0x494efb(0x408)]={},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x408)][_0x494efb(0x4b9)]=function(){this['_interpreter']=new Game_CPCInterpreter(),this['determineCommonEventsWithCPC']();},VisuMZ[_0x494efb(0x5f3)]['CustomPageConditions']['determineCommonEventsWithCPC']=function(){const _0x22fe47=_0x494efb;this['_commonEvents']=[];for(const _0x525831 of $dataCommonEvents){if(!_0x525831)continue;VisuMZ[_0x22fe47(0x5f3)][_0x22fe47(0x408)][_0x22fe47(0x363)](_0x525831);if(_0x525831[_0x22fe47(0x471)][_0x22fe47(0x2df)]>0x0)this[_0x22fe47(0x381)][_0x22fe47(0x436)](_0x525831['id']);}},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x408)][_0x494efb(0x5a8)]=function(_0x381831,_0x21d2e5,_0x1d6a00){const _0x348213=_0x494efb;return this[_0x348213(0x264)][_0x348213(0x444)](_0x381831,_0x21d2e5),_0x1d6a00?this[_0x348213(0x264)][_0x348213(0x49e)](_0x1d6a00):this[_0x348213(0x264)][_0x348213(0x39c)](),this[_0x348213(0x264)]['_cpc'];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x408)][_0x494efb(0x363)]=function(_0x27e9a7){const _0x221494=_0x494efb;let _0x22b731=![];_0x27e9a7[_0x221494(0x471)]=[];for(const _0x2db3e5 of _0x27e9a7[_0x221494(0x3a8)]){if([0x6c,0x198]['includes'](_0x2db3e5[_0x221494(0x4e0)])){const _0x2199e5=_0x2db3e5[_0x221494(0x3d3)][0x0];if(_0x2199e5[_0x221494(0x4f2)](/<PAGE (?:CONDITION|CONDITIONS)>/i))_0x22b731=!![];else _0x2199e5[_0x221494(0x4f2)](/<\/PAGE (?:CONDITION|CONDITIONS)>/i)&&(_0x22b731=![]);}_0x22b731&&_0x27e9a7[_0x221494(0x471)]['push'](_0x2db3e5);}},getSelfSwitchValue=function(_0x2d8f8b,_0x1a2158,_0x5b805e){const _0x35b6d0=_0x494efb;let _0x54e4f4=[_0x2d8f8b,_0x1a2158,_0x35b6d0(0x33e)[_0x35b6d0(0x4d8)](_0x5b805e)];return typeof _0x5b805e===_0x35b6d0(0x1a8)&&(_0x54e4f4=[_0x2d8f8b,_0x1a2158,_0x5b805e['toUpperCase']()[_0x35b6d0(0x3c4)]()]),$gameSelfSwitches[_0x35b6d0(0x374)](_0x54e4f4);},getMapSwitchValue=function(_0x4dc413,_0xf2222f){const _0x5b6abf=_0x494efb;let _0x378b45=[0x0,0x0,_0x5b6abf(0x2b7)[_0x5b6abf(0x4d8)](_0x4dc413,_0xf2222f)];return $gameSelfSwitches[_0x5b6abf(0x374)](_0x378b45);},getMapVariableValue=function(_0x58c08c,_0x32ab91){const _0x1e9084=_0x494efb;let _0x394497=[0x0,0x0,_0x1e9084(0x52f)[_0x1e9084(0x4d8)](_0x58c08c,_0x32ab91)];return $gameSelfSwitches[_0x1e9084(0x374)](_0x394497);},getSelfVariableValue=function(_0x43acc6,_0x351b60,_0x56c633){const _0x57c20a=_0x494efb,_0x514134=[_0x43acc6,_0x351b60,_0x57c20a(0x146)[_0x57c20a(0x4d8)](_0x56c633)];return $gameSelfSwitches[_0x57c20a(0x374)](_0x514134);},setSelfSwitchValue=function(_0x56792f,_0x37bd64,_0x273b63,_0x4e84e7){const _0x4c56f9=_0x494efb;let _0x1c30ab=[_0x56792f,_0x37bd64,_0x4c56f9(0x33e)[_0x4c56f9(0x4d8)](_0x273b63)];typeof _0x273b63===_0x4c56f9(0x1a8)&&(_0x1c30ab=[_0x56792f,_0x37bd64,_0x273b63[_0x4c56f9(0x30c)]()[_0x4c56f9(0x3c4)]()]),$gameSelfSwitches[_0x4c56f9(0x1be)](_0x1c30ab,_0x4e84e7);},setSelfVariableValue=function(_0x4bbe22,_0x50c58b,_0x2a6683,_0x50e0fe){const _0x28f3fc=_0x494efb,_0x3ecf06=[_0x4bbe22,_0x50c58b,'Self\x20Variable\x20%1'[_0x28f3fc(0x4d8)](_0x2a6683)];$gameSelfSwitches[_0x28f3fc(0x1be)](_0x3ecf06,_0x50e0fe);},setMapSwitchValue=function(_0x231834,_0x208f01,_0x2e57ef){const _0x2974eb=_0x494efb;let _0x5d3ebc=[0x0,0x0,'Map\x20%1\x20Switch\x20%2'[_0x2974eb(0x4d8)](_0x231834,_0x208f01)];$gameSelfSwitches[_0x2974eb(0x1be)](_0x5d3ebc,_0x2e57ef);},setMapVariableValue=function(_0x14c1b5,_0x562674,_0x4b9748){const _0xdbd6d0=_0x494efb;let _0xf0c7bb=[0x0,0x0,_0xdbd6d0(0x52f)[_0xdbd6d0(0x4d8)](_0x14c1b5,_0x562674)];$gameSelfSwitches[_0xdbd6d0(0x1be)](_0xf0c7bb,_0x4b9748);},DataManager[_0x494efb(0x473)]=function(_0x37284e){const _0xbbbd0a=_0x494efb;if(SceneManager[_0xbbbd0a(0x163)]['constructor']===Scene_Debug)return![];return VisuMZ[_0xbbbd0a(0x1c4)]['includes'](_0x37284e);},DataManager['isAdvancedVariable']=function(_0xbdee54){const _0x3067bd=_0x494efb;if(SceneManager['_scene'][_0x3067bd(0x4bd)]===Scene_Debug)return![];return VisuMZ[_0x3067bd(0x2c3)][_0x3067bd(0x568)](_0xbdee54);},DataManager[_0x494efb(0x323)]=function(_0xd1f01e){const _0x3dad21=_0x494efb;if(SceneManager[_0x3dad21(0x163)][_0x3dad21(0x4bd)]===Scene_Debug)return![];return VisuMZ[_0x3dad21(0x2a3)][_0x3dad21(0x568)](_0xd1f01e);},DataManager[_0x494efb(0x533)]=function(_0xd317ef){const _0x2870a8=_0x494efb;if(SceneManager[_0x2870a8(0x163)][_0x2870a8(0x4bd)]===Scene_Debug)return![];return VisuMZ[_0x2870a8(0x330)][_0x2870a8(0x568)](_0xd317ef);},DataManager['isMapSwitch']=function(_0x56a63c){const _0x37df81=_0x494efb;if(BattleManager[_0x37df81(0x5dd)]())return![];return VisuMZ['MapSwitches'][_0x37df81(0x568)](_0x56a63c);},DataManager[_0x494efb(0x4be)]=function(_0x1469a6){const _0x5b909b=_0x494efb;if(BattleManager[_0x5b909b(0x5dd)]())return![];return VisuMZ[_0x5b909b(0x1fe)][_0x5b909b(0x568)](_0x1469a6);},ImageManager[_0x494efb(0x36d)]=function(_0x4dc791){const _0x5cffc6=_0x494efb;return _0x4dc791[_0x5cffc6(0x4f2)](/\[INV(?:|ISIBLE)\]/i);},SceneManager[_0x494efb(0x388)]=function(){const _0x243c48=_0x494efb;return this['_scene']&&this[_0x243c48(0x163)][_0x243c48(0x4bd)]===Scene_Map;},SceneManager[_0x494efb(0x609)]=function(){const _0xa87dec=_0x494efb;return this[_0xa87dec(0x163)]&&this[_0xa87dec(0x163)]instanceof Scene_Map;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x4e8)]=Game_Temp[_0x494efb(0x319)][_0x494efb(0x23a)],Game_Temp[_0x494efb(0x319)][_0x494efb(0x23a)]=function(_0x75886c,_0x49122e){const _0x14edd7=_0x494efb;if(this[_0x14edd7(0x260)](_0x75886c,_0x49122e))return;VisuMZ[_0x14edd7(0x5f3)][_0x14edd7(0x4e8)]['call'](this,_0x75886c,_0x49122e);},Game_Temp[_0x494efb(0x319)]['isEventClickTriggered']=function(_0x29a8fe,_0x3989da){const _0x6de710=_0x494efb,_0x149e0f=$gameMap[_0x6de710(0x1c2)](_0x29a8fe,_0x3989da);for(const _0x3fe2dd of _0x149e0f){if(_0x3fe2dd&&_0x3fe2dd[_0x6de710(0x3a9)]())return _0x3fe2dd[_0x6de710(0x558)](),!![];}return TouchInput['isLongPressed']()&&_0x149e0f['length']>0x0&&_0x149e0f[_0x6de710(0x277)](_0x11495c=>_0x11495c&&_0x11495c[_0x6de710(0x362)]())&&TouchInput['clear'](),![];},Game_Event[_0x494efb(0x319)][_0x494efb(0x362)]=function(){const _0x20aca7=_0x494efb;if(this[_0x20aca7(0x1db)])return![];if(!this[_0x20aca7(0x294)]())return![];if(!this[_0x20aca7(0x3a8)]())return![];let _0x4d4328=this[_0x20aca7(0x3a8)]()[_0x20aca7(0x445)]();return _0x4d4328=_0x4d4328[_0x20aca7(0x415)](_0x1e09b4=>![0x0,0x6c,0x198][_0x20aca7(0x568)](_0x1e09b4[_0x20aca7(0x4e0)])),_0x4d4328[_0x20aca7(0x2df)]>0x0;},Game_Temp['prototype'][_0x494efb(0x5c1)]=function(_0x1f2add){this['_lastPluginCommandInterpreter']=_0x1f2add;},Game_Temp['prototype'][_0x494efb(0x276)]=function(){const _0x2c08a6=_0x494efb;return this[_0x2c08a6(0x604)];},Game_Temp[_0x494efb(0x319)][_0x494efb(0x5fb)]=function(_0x2e0ce6){this['_selfTarget']=_0x2e0ce6;},Game_Temp['prototype'][_0x494efb(0x250)]=function(){const _0x4731c0=_0x494efb;this[_0x4731c0(0x359)]=undefined;},Game_Temp[_0x494efb(0x319)]['getSelfTarget']=function(){const _0xd4b756=_0x494efb;return this[_0xd4b756(0x359)];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x4f1)]=Game_System[_0x494efb(0x319)][_0x494efb(0x4b9)],Game_System[_0x494efb(0x319)][_0x494efb(0x4b9)]=function(){const _0xab02ad=_0x494efb;VisuMZ[_0xab02ad(0x5f3)][_0xab02ad(0x4f1)][_0xab02ad(0x1dc)](this),this['initEventsMoveCore'](),this[_0xab02ad(0x56e)]();},Game_System[_0x494efb(0x319)][_0x494efb(0x5ae)]=function(){const _0x24ca5b=_0x494efb;this[_0x24ca5b(0x332)]={'DashingEnable':!![],'EventAutoMovement':!![],'VisibleEventLabels':!![]},this[_0x24ca5b(0x22b)]={},this[_0x24ca5b(0x15f)]=[],this[_0x24ca5b(0x53d)]={},this[_0x24ca5b(0x2d4)]={},this['_DisablePlayerControl']=![],this['_PlayerDiagonalSetting']=_0x24ca5b(0x401);},Game_System['prototype'][_0x494efb(0x5a7)]=function(){const _0x5c142f=_0x494efb;if(this[_0x5c142f(0x332)]===undefined)this[_0x5c142f(0x5ae)]();if(this[_0x5c142f(0x332)][_0x5c142f(0x322)]===undefined)this[_0x5c142f(0x5ae)]();return this[_0x5c142f(0x332)][_0x5c142f(0x322)];},Game_System['prototype'][_0x494efb(0x41e)]=function(_0x468843){const _0x37e8c2=_0x494efb;if(this[_0x37e8c2(0x332)]===undefined)this[_0x37e8c2(0x5ae)]();if(this[_0x37e8c2(0x332)][_0x37e8c2(0x322)]===undefined)this['initEventsMoveCore']();this[_0x37e8c2(0x332)][_0x37e8c2(0x322)]=_0x468843;},Game_System[_0x494efb(0x319)][_0x494efb(0x51d)]=function(){const _0x538928=_0x494efb;if(this[_0x538928(0x332)]===undefined)this[_0x538928(0x5ae)]();if(this['_EventsMoveCoreSettings']['EventAutoMovement']===undefined)this[_0x538928(0x5ae)]();return this[_0x538928(0x332)][_0x538928(0x2bd)];},Game_System[_0x494efb(0x319)][_0x494efb(0x239)]=function(_0x600e65){const _0xef8a5d=_0x494efb;if(this[_0xef8a5d(0x332)]===undefined)this['initEventsMoveCore']();if(this['_EventsMoveCoreSettings'][_0xef8a5d(0x2bd)]===undefined)this['initEventsMoveCore']();this[_0xef8a5d(0x332)][_0xef8a5d(0x2bd)]=_0x600e65;},Game_System[_0x494efb(0x319)]['eventLabelsVisible']=function(){const _0x2c242f=_0x494efb;if(this[_0x2c242f(0x332)]===undefined)this[_0x2c242f(0x5ae)]();if(this['_EventsMoveCoreSettings'][_0x2c242f(0x48b)]===undefined)this[_0x2c242f(0x5ae)]();return this[_0x2c242f(0x332)]['VisibleEventLabels'];},Game_System[_0x494efb(0x319)]['setEventLabelsVisible']=function(_0x209a4d){const _0x26751c=_0x494efb;if(this[_0x26751c(0x332)]===undefined)this[_0x26751c(0x5ae)]();if(this[_0x26751c(0x332)][_0x26751c(0x48b)]===undefined)this[_0x26751c(0x5ae)]();this[_0x26751c(0x332)]['VisibleEventLabels']=_0x209a4d;},Game_System[_0x494efb(0x319)][_0x494efb(0x3ae)]=function(){const _0x197319=_0x494efb;return this[_0x197319(0x46c)]===undefined&&(this[_0x197319(0x46c)]=![]),this[_0x197319(0x46c)];},Game_System[_0x494efb(0x319)][_0x494efb(0x228)]=function(_0x23d8ef){const _0x546891=_0x494efb;this[_0x546891(0x46c)]=_0x23d8ef;},Game_System[_0x494efb(0x319)][_0x494efb(0x382)]=function(){return this['_PlayerDiagonalSetting'];},Game_System['prototype'][_0x494efb(0x35f)]=function(_0x3a7d68){const _0x298122=_0x494efb;this[_0x298122(0x1d0)]=String(_0x3a7d68)[_0x298122(0x48a)]()['trim']();},Game_System[_0x494efb(0x319)][_0x494efb(0x524)]=function(_0x130346){const _0x1b6acd=_0x494efb;if(this[_0x1b6acd(0x22b)]===undefined)this['initEventsMoveCore']();if(!_0x130346)return null;if(_0x130346===$gamePlayer)return this[_0x1b6acd(0x22b)][_0x1b6acd(0x552)];else{const _0x264f36=VisuMZ[_0x1b6acd(0x5f3)][_0x1b6acd(0x18c)],_0x10397f=_0x1b6acd(0x288)[_0x1b6acd(0x4d8)](_0x130346[_0x1b6acd(0x17e)],_0x130346[_0x1b6acd(0x3ea)]);return this[_0x1b6acd(0x22b)][_0x10397f]=this[_0x1b6acd(0x22b)][_0x10397f]||{'iconIndex':0x0,'bufferX':_0x264f36['Icon'][_0x1b6acd(0x485)],'bufferY':_0x264f36[_0x1b6acd(0x1e0)][_0x1b6acd(0x5d7)],'blendMode':_0x264f36[_0x1b6acd(0x1e0)][_0x1b6acd(0x18a)]},this['_EventIcons'][_0x10397f];}},Game_System[_0x494efb(0x319)]['setEventIconData']=function(_0x410990,_0x3c021d,_0x4d6368,_0x19d9d2,_0x7a95ae){const _0x35afb6=_0x494efb;if(this[_0x35afb6(0x22b)]===undefined)this[_0x35afb6(0x5ae)]();const _0x5d9842=_0x410990===$gamePlayer?_0x35afb6(0x552):_0x35afb6(0x288)[_0x35afb6(0x4d8)](_0x410990[_0x35afb6(0x17e)],_0x410990['_eventId']);this[_0x35afb6(0x22b)][_0x5d9842]={'iconIndex':_0x3c021d,'bufferX':_0x4d6368,'bufferY':_0x19d9d2,'blendMode':_0x7a95ae};},Game_System['prototype'][_0x494efb(0x43f)]=function(_0x53b75c,_0x4954bd,_0x4fd47b,_0x18fda7,_0x143824,_0x45b11d,_0x513583){const _0x52c2cd=_0x494efb;if(this[_0x52c2cd(0x22b)]===undefined)this[_0x52c2cd(0x5ae)]();const _0x17db22=_0x52c2cd(0x288)[_0x52c2cd(0x4d8)](_0x53b75c,_0x4954bd);this[_0x52c2cd(0x22b)][_0x17db22]={'iconIndex':_0x4fd47b,'forced':_0x513583,'bufferX':_0x18fda7,'bufferY':_0x143824,'blendMode':_0x45b11d};},Game_System[_0x494efb(0x319)]['deleteIconsOnEventsData']=function(_0x5f0632){const _0x26e473=_0x494efb;if(this[_0x26e473(0x22b)]===undefined)this['initEventsMoveCore']();if(!_0x5f0632)return null;_0x5f0632===$gamePlayer?delete this[_0x26e473(0x22b)][_0x26e473(0x552)]:this[_0x26e473(0x5f5)](_0x5f0632[_0x26e473(0x17e)],_0x5f0632[_0x26e473(0x3ea)]);},Game_System[_0x494efb(0x319)][_0x494efb(0x5f5)]=function(_0x6378a4,_0x390ac2){const _0x1872ca=_0x494efb;if(this[_0x1872ca(0x22b)]===undefined)this[_0x1872ca(0x5ae)]();this[_0x1872ca(0x43f)](_0x6378a4,_0x390ac2,-0x1,0x0,0x0,0x0,![]);},Game_System[_0x494efb(0x319)][_0x494efb(0x44f)]=function(_0xd76dec){const _0x3b7377=_0x494efb;if(this[_0x3b7377(0x22b)]===undefined)this[_0x3b7377(0x5ae)]();if(!_0xd76dec)return null;_0xd76dec===$gamePlayer?delete this[_0x3b7377(0x22b)][_0x3b7377(0x552)]:this[_0x3b7377(0x1b6)](_0xd76dec[_0x3b7377(0x17e)],_0xd76dec[_0x3b7377(0x3ea)]);},Game_System[_0x494efb(0x319)][_0x494efb(0x1b6)]=function(_0x438746,_0x193185){const _0x380feb=_0x494efb;if(this[_0x380feb(0x22b)]===undefined)this[_0x380feb(0x5ae)]();const _0x12c320=_0x380feb(0x288)[_0x380feb(0x4d8)](_0x438746,_0x193185);if(this[_0x380feb(0x22b)][_0x12c320]){if(this['_EventIcons'][_0x12c320]['iconIndex']<0x0)return;if(this['_EventIcons'][_0x12c320]['forced'])return;}delete this[_0x380feb(0x22b)][_0x12c320];},Game_System[_0x494efb(0x319)][_0x494efb(0x1a3)]=function(_0x8a613a,_0x333aee){const _0x4ce7f4=_0x494efb;if(this[_0x4ce7f4(0x22b)]===undefined)this[_0x4ce7f4(0x5ae)]();const _0x5cf2bf=_0x4ce7f4(0x288)[_0x4ce7f4(0x4d8)](_0x8a613a,_0x333aee);delete this['_EventIcons'][_0x5cf2bf];if(_0x8a613a!==$gameMap[_0x4ce7f4(0x480)]())return;const _0x49127f=$gameMap['event'](_0x333aee);if(!_0x49127f)return;_0x49127f[_0x4ce7f4(0x1c8)]();},Game_System[_0x494efb(0x319)][_0x494efb(0x321)]=function(_0x1e7d68){const _0x11e0ba=_0x494efb;if(this[_0x11e0ba(0x2d4)]===undefined)this[_0x11e0ba(0x5ae)]();if(!_0x1e7d68)return null;const _0xc0a63c=_0x11e0ba(0x288)[_0x11e0ba(0x4d8)](_0x1e7d68[_0x11e0ba(0x17e)],_0x1e7d68['_eventId']);return this[_0x11e0ba(0x2d4)][_0xc0a63c];},Game_System[_0x494efb(0x319)][_0x494efb(0x26e)]=function(_0x41d133){const _0x5345f8=_0x494efb;if(this['_SavedEventLocations']===undefined)this[_0x5345f8(0x5ae)]();if(!_0x41d133)return;const _0x1f665e=_0x5345f8(0x288)['format'](_0x41d133[_0x5345f8(0x17e)],_0x41d133['_eventId']);this[_0x5345f8(0x2d4)][_0x1f665e]={'direction':_0x41d133[_0x5345f8(0x27b)](),'x':Math['round'](_0x41d133['x']),'y':Math[_0x5345f8(0x433)](_0x41d133['y']),'pageIndex':_0x41d133[_0x5345f8(0x144)],'moveRouteIndex':_0x41d133['_moveRouteIndex']};},Game_System[_0x494efb(0x319)]['deleteSavedEventLocation']=function(_0x3e54d3){const _0x22cb35=_0x494efb;if(this[_0x22cb35(0x2d4)]===undefined)this[_0x22cb35(0x5ae)]();if(!_0x3e54d3)return;this['deleteSavedEventLocationKey'](_0x3e54d3[_0x22cb35(0x17e)],_0x3e54d3['_eventId']);},Game_System[_0x494efb(0x319)]['deleteSavedEventLocationKey']=function(_0x46880d,_0x14958e){const _0x2dbe8c=_0x494efb;if(this[_0x2dbe8c(0x2d4)]===undefined)this[_0x2dbe8c(0x5ae)]();const _0x363271=_0x2dbe8c(0x288)[_0x2dbe8c(0x4d8)](_0x46880d,_0x14958e);delete this[_0x2dbe8c(0x2d4)][_0x363271];},Game_System[_0x494efb(0x319)]['createSaveEventLocationData']=function(_0x30e55d,_0x41c08e,_0x9efa67,_0x2fbb59,_0x5d6934,_0x464157,_0xb7c5c){const _0x113e89=_0x494efb;if(this[_0x113e89(0x2d4)]===undefined)this[_0x113e89(0x5ae)]();const _0xd67542=_0x113e89(0x288)[_0x113e89(0x4d8)](_0x30e55d,_0x41c08e);this['_SavedEventLocations'][_0xd67542]={'direction':_0x5d6934,'x':Math[_0x113e89(0x433)](_0x9efa67),'y':Math['round'](_0x2fbb59),'pageIndex':_0x464157,'moveRouteIndex':_0xb7c5c};},Game_System['prototype'][_0x494efb(0x57a)]=function(_0x269814){const _0x51a0af=_0x494efb;if(this['_PreservedEventMorphData']===undefined)this[_0x51a0af(0x5ae)]();if(!_0x269814)return;const _0x1d22ed=_0x51a0af(0x288)[_0x51a0af(0x4d8)](_0x269814[_0x51a0af(0x17e)],_0x269814['_eventId']);return this[_0x51a0af(0x53d)][_0x1d22ed];},Game_System['prototype'][_0x494efb(0x29a)]=function(_0xfc231,_0x19f713,_0x5c8eff,_0x4a1d1b,_0x426fa1){const _0x35c5d8=_0x494efb;if(this[_0x35c5d8(0x53d)]===undefined)this[_0x35c5d8(0x5ae)]();const _0x448f0e=_0x35c5d8(0x288)[_0x35c5d8(0x4d8)](_0xfc231,_0x19f713);this[_0x35c5d8(0x53d)][_0x448f0e]={'template':_0x5c8eff,'mapId':_0x4a1d1b,'eventId':_0x426fa1};},Game_System['prototype'][_0x494efb(0x21a)]=function(_0x318473,_0x5aa001){const _0x32ed06=_0x494efb;if(this['_PreservedEventMorphData']===undefined)this[_0x32ed06(0x5ae)]();const _0x2c8a7f=_0x32ed06(0x288)[_0x32ed06(0x4d8)](_0x318473,_0x5aa001);delete this[_0x32ed06(0x53d)][_0x2c8a7f];},Game_System[_0x494efb(0x319)][_0x494efb(0x505)]=function(_0x2486db){const _0x19e88e=_0x494efb;if(this[_0x19e88e(0x15f)]===undefined)this[_0x19e88e(0x5ae)]();return this[_0x19e88e(0x15f)][_0x2486db]=this[_0x19e88e(0x15f)][_0x2486db]||[],this[_0x19e88e(0x15f)][_0x2486db];},Game_System[_0x494efb(0x319)][_0x494efb(0x170)]=function(_0xa7c271){const _0x4eaea7=_0x494efb,_0x36a84f=this[_0x4eaea7(0x505)](_0xa7c271);for(const _0x118a04 of _0x36a84f){if(!_0x118a04)continue;if(_0x118a04['_spawnPreserved'])continue;const _0x720f84=_0x36a84f[_0x4eaea7(0x430)](_0x118a04);_0x36a84f[_0x720f84]=null;}},Game_System['prototype'][_0x494efb(0x56e)]=function(){const _0x27ad7f=_0x494efb;this[_0x27ad7f(0x15e)]=0x0,this[_0x27ad7f(0x2ff)]=![];},Game_System[_0x494efb(0x319)]['getControlledFollowerID']=function(){const _0x54c6b5=_0x494efb;if(this[_0x54c6b5(0x15e)]===undefined)this[_0x54c6b5(0x56e)]();return this[_0x54c6b5(0x15e)];},Game_System[_0x494efb(0x319)][_0x494efb(0x2da)]=function(_0x2c97bb){const _0x5418d4=_0x494efb;if(this['_followerControlID']===undefined)this[_0x5418d4(0x56e)]();this[_0x5418d4(0x15e)]=_0x2c97bb;;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x470)]=Game_Interpreter[_0x494efb(0x319)][_0x494efb(0x45d)],Game_Interpreter[_0x494efb(0x319)][_0x494efb(0x45d)]=function(_0x93580f){const _0x2bc94c=_0x494efb;if(!$gameParty[_0x2bc94c(0x226)]()&&_0x93580f<0x0){let _0x5a2beb=$gameSystem[_0x2bc94c(0x26c)]();if(_0x5a2beb>0x0)return $gamePlayer[_0x2bc94c(0x184)]()['follower'](_0x5a2beb-0x1);}return VisuMZ[_0x2bc94c(0x5f3)][_0x2bc94c(0x470)][_0x2bc94c(0x1dc)](this,_0x93580f);},Game_System[_0x494efb(0x319)][_0x494efb(0x202)]=function(){const _0x459275=_0x494efb;if(this['_followerChaseOff']===undefined)this['initFollowerController']();return this[_0x459275(0x2ff)];},Game_System[_0x494efb(0x319)][_0x494efb(0x2cd)]=function(_0x238049){const _0x5715fb=_0x494efb;if(this[_0x5715fb(0x2ff)]===undefined)this[_0x5715fb(0x56e)]();this[_0x5715fb(0x2ff)]=_0x238049;;},VisuMZ['EventsMoveCore']['Game_Followers_jumpAll']=Game_Followers[_0x494efb(0x319)][_0x494efb(0x544)],Game_Followers[_0x494efb(0x319)][_0x494efb(0x544)]=function(){const _0x4b1bb7=_0x494efb;if($gameSystem['isStopFollowerChasing']())return;VisuMZ[_0x4b1bb7(0x5f3)][_0x4b1bb7(0x2b1)][_0x4b1bb7(0x1dc)](this);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x2e3)]=Game_Timer[_0x494efb(0x319)][_0x494efb(0x4b9)],Game_Timer['prototype']['initialize']=function(){const _0x2b171=_0x494efb;VisuMZ[_0x2b171(0x5f3)]['Game_Timer_initialize'][_0x2b171(0x1dc)](this),this[_0x2b171(0x5ae)]();},Game_Timer[_0x494efb(0x319)][_0x494efb(0x5ae)]=function(){const _0x559384=_0x494efb;this[_0x559384(0x60c)]=![],this['_speed']=-0x1,this[_0x559384(0x2ca)]=0x0;},Game_Timer['prototype'][_0x494efb(0x38c)]=function(_0x55c89e){const _0x21c60a=_0x494efb;if(!_0x55c89e)return;if(!this['_working'])return;if(this[_0x21c60a(0x60c)])return;if(this[_0x21c60a(0x27a)]<=0x0)return;if(this[_0x21c60a(0x1e6)]===undefined)this[_0x21c60a(0x5ae)]();this[_0x21c60a(0x27a)]+=this[_0x21c60a(0x1e6)],this[_0x21c60a(0x27a)]<=0x0&&this[_0x21c60a(0x55b)]();},VisuMZ[_0x494efb(0x5f3)]['Game_Timer_start']=Game_Timer['prototype'][_0x494efb(0x389)],Game_Timer['prototype'][_0x494efb(0x389)]=function(_0x2513e0){const _0x3fa3a0=_0x494efb;VisuMZ[_0x3fa3a0(0x5f3)][_0x3fa3a0(0x467)][_0x3fa3a0(0x1dc)](this,_0x2513e0);if(this[_0x3fa3a0(0x60c)]===undefined)this[_0x3fa3a0(0x5ae)]();this['_paused']=![];},VisuMZ['EventsMoveCore']['Game_Timer_stop']=Game_Timer[_0x494efb(0x319)][_0x494efb(0x16d)],Game_Timer[_0x494efb(0x319)][_0x494efb(0x16d)]=function(){const _0x5a1b47=_0x494efb;VisuMZ['EventsMoveCore']['Game_Timer_stop']['call'](this);if(this[_0x5a1b47(0x60c)]===undefined)this[_0x5a1b47(0x5ae)]();this[_0x5a1b47(0x60c)]=![];},Game_Timer[_0x494efb(0x319)]['pause']=function(){const _0x41fc47=_0x494efb;if(this[_0x41fc47(0x27a)]<=0x0)return;this[_0x41fc47(0x60c)]=!![],this[_0x41fc47(0x35e)]=!![];},Game_Timer[_0x494efb(0x319)][_0x494efb(0x52d)]=function(){const _0x220038=_0x494efb;if(this[_0x220038(0x27a)]<=0x0)return;this['_paused']=![],this[_0x220038(0x35e)]=!![];},Game_Timer['prototype'][_0x494efb(0x2c2)]=function(_0x51a7ce){const _0x13c490=_0x494efb;this[_0x13c490(0x27a)]=this['_frames']||0x0,this[_0x13c490(0x27a)]+=_0x51a7ce,this[_0x13c490(0x35e)]=!![],this[_0x13c490(0x27a)]=Math[_0x13c490(0x214)](0x1,this[_0x13c490(0x27a)]);},Game_Timer[_0x494efb(0x319)][_0x494efb(0x208)]=function(_0x23579c){const _0xc896fd=_0x494efb;this[_0xc896fd(0x27a)]=this[_0xc896fd(0x27a)]||0x0,this[_0xc896fd(0x27a)]=_0x23579c,this[_0xc896fd(0x35e)]=!![],this[_0xc896fd(0x27a)]=Math[_0xc896fd(0x214)](0x1,this[_0xc896fd(0x27a)]);},Game_Timer[_0x494efb(0x319)][_0x494efb(0x5fd)]=function(_0x37af19){const _0x5221a0=_0x494efb;this[_0x5221a0(0x1e6)]=_0x37af19,this[_0x5221a0(0x35e)]=!![],_0x37af19>0x0&&(this[_0x5221a0(0x27a)]=Math[_0x5221a0(0x214)](this['_frames'],0x1));},Game_Timer[_0x494efb(0x319)][_0x494efb(0x4f8)]=function(_0x132a11){const _0x1d1106=_0x494efb;if(this[_0x1d1106(0x2ca)]===undefined)this[_0x1d1106(0x5ae)]();this['_expireCommonEvent']=_0x132a11;},VisuMZ['EventsMoveCore'][_0x494efb(0x5b9)]=Game_Timer[_0x494efb(0x319)]['onExpire'],Game_Timer[_0x494efb(0x319)][_0x494efb(0x55b)]=function(){const _0x553de4=_0x494efb;if(this[_0x553de4(0x2ca)]===undefined)this[_0x553de4(0x5ae)]();this[_0x553de4(0x2ca)]?$gameTemp[_0x553de4(0x192)](this[_0x553de4(0x2ca)]):VisuMZ[_0x553de4(0x5f3)][_0x553de4(0x5b9)][_0x553de4(0x1dc)](this);},VisuMZ[_0x494efb(0x5f3)]['Game_Message_add']=Game_Message[_0x494efb(0x319)][_0x494efb(0x18b)],Game_Message[_0x494efb(0x319)][_0x494efb(0x18b)]=function(_0x5ccdf1){const _0x34b26b=_0x494efb;VisuMZ[_0x34b26b(0x5f3)][_0x34b26b(0x273)][_0x34b26b(0x1dc)](this,_0x5ccdf1),this[_0x34b26b(0x547)]=$gameTemp[_0x34b26b(0x55d)]();},Game_Message[_0x494efb(0x319)][_0x494efb(0x5e9)]=function(){const _0x1ad346=_0x494efb;$gameTemp[_0x1ad346(0x5fb)](this[_0x1ad346(0x547)]);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x32e)]=Game_Switches[_0x494efb(0x319)][_0x494efb(0x374)],Game_Switches['prototype'][_0x494efb(0x374)]=function(_0x252f71){const _0x42cac2=_0x494efb;typeof _0x252f71===_0x42cac2(0x1a8)&&(_0x252f71=VisuMZ[_0x42cac2(0x23c)][_0x252f71[_0x42cac2(0x30c)]()['trim']()]||0x1);if(DataManager[_0x42cac2(0x473)](_0x252f71))return!!this[_0x42cac2(0x3fd)](_0x252f71);else{if(DataManager[_0x42cac2(0x323)](_0x252f71))return!!this['selfValue'](_0x252f71);else return DataManager[_0x42cac2(0x459)](_0x252f71)?!!this['mapValue'](_0x252f71):VisuMZ[_0x42cac2(0x5f3)]['Game_Switches_value']['call'](this,_0x252f71);}},Game_Switches[_0x494efb(0x2f2)]={},Game_Switches[_0x494efb(0x319)][_0x494efb(0x3fd)]=function(_0x18f153){const _0x1aa92c=_0x494efb;if(!Game_Switches[_0x1aa92c(0x2f2)][_0x18f153]){$dataSystem[_0x1aa92c(0x4c4)][_0x18f153][_0x1aa92c(0x4f2)](/<JS>\s*([\s\S]*)\s*<\/JS>/i);const _0x416d9d=_0x1aa92c(0x50f)['format'](String(RegExp['$1']));Game_Switches[_0x1aa92c(0x2f2)][_0x18f153]=new Function(_0x1aa92c(0x134),_0x416d9d);}const _0x6f7814=$gameTemp['getSelfTarget']()||this;return Game_Switches[_0x1aa92c(0x2f2)][_0x18f153][_0x1aa92c(0x1dc)](_0x6f7814,_0x18f153);},Game_Switches[_0x494efb(0x319)][_0x494efb(0x200)]=function(_0xd21ae7){const _0x42b99a=_0x494efb,_0x404bb8=$gameTemp[_0x42b99a(0x55d)]()||this;if(_0x404bb8['constructor']!==Game_Event)return VisuMZ[_0x42b99a(0x5f3)]['Game_Switches_value'][_0x42b99a(0x1dc)](this,_0xd21ae7);else{const _0x31893f=[_0x404bb8[_0x42b99a(0x17e)],_0x404bb8[_0x42b99a(0x3ea)],_0x42b99a(0x33e)[_0x42b99a(0x4d8)](_0xd21ae7)];return $gameSelfSwitches[_0x42b99a(0x374)](_0x31893f);}},Game_Switches[_0x494efb(0x319)][_0x494efb(0x263)]=function(_0x5a3679){const _0x20d075=_0x494efb,_0x309c47=$gameMap?$gameMap[_0x20d075(0x480)]():0x0,_0x269091=[0x0,0x0,_0x20d075(0x2b7)[_0x20d075(0x4d8)](_0x309c47,_0x5a3679)];return $gameSelfSwitches[_0x20d075(0x374)](_0x269091);},VisuMZ['EventsMoveCore'][_0x494efb(0x257)]=Game_Switches[_0x494efb(0x319)][_0x494efb(0x1be)],Game_Switches[_0x494efb(0x319)]['setValue']=function(_0x36b179,_0x3bd92f){const _0x5eeca2=_0x494efb;typeof _0x36b179===_0x5eeca2(0x1a8)&&(_0x36b179=VisuMZ['RefSwitches'][_0x36b179[_0x5eeca2(0x30c)]()[_0x5eeca2(0x3c4)]()]||0x1);if(DataManager['isSelfSwitch'](_0x36b179))this[_0x5eeca2(0x4a3)](_0x36b179,_0x3bd92f);else DataManager[_0x5eeca2(0x459)](_0x36b179)?this[_0x5eeca2(0x486)](_0x36b179,_0x3bd92f):VisuMZ[_0x5eeca2(0x5f3)][_0x5eeca2(0x257)][_0x5eeca2(0x1dc)](this,_0x36b179,_0x3bd92f);},Game_Switches[_0x494efb(0x319)][_0x494efb(0x4a3)]=function(_0x265ab4,_0x4713ee){const _0x11568a=_0x494efb,_0x48a00a=$gameTemp['getSelfTarget']()||this;if(_0x48a00a[_0x11568a(0x4bd)]!==Game_Event)VisuMZ[_0x11568a(0x5f3)][_0x11568a(0x257)][_0x11568a(0x1dc)](this,_0x265ab4,_0x4713ee);else{const _0x14fa05=[_0x48a00a['_mapId'],_0x48a00a[_0x11568a(0x3ea)],'Self\x20Switch\x20%1'['format'](_0x265ab4)];$gameSelfSwitches[_0x11568a(0x1be)](_0x14fa05,_0x4713ee);}},Game_Switches[_0x494efb(0x319)][_0x494efb(0x486)]=function(_0x385842,_0x3f998a){const _0x4a9131=_0x494efb,_0x45189e=$gameMap?$gameMap[_0x4a9131(0x480)]():0x0,_0xf83b7d=[0x0,0x0,'Map\x20%1\x20Switch\x20%2'[_0x4a9131(0x4d8)](_0x45189e,_0x385842)];return $gameSelfSwitches[_0x4a9131(0x1be)](_0xf83b7d,_0x3f998a);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x2d0)]=Game_Variables[_0x494efb(0x319)][_0x494efb(0x374)],Game_Variables[_0x494efb(0x319)][_0x494efb(0x374)]=function(_0x491d39){const _0x725a27=_0x494efb;typeof _0x491d39===_0x725a27(0x1a8)&&(_0x491d39=VisuMZ['RefVariables'][switchId['toUpperCase']()['trim']()]||0x1);if(DataManager[_0x725a27(0x3a7)](_0x491d39))return this[_0x725a27(0x3fd)](_0x491d39);else{if(DataManager['isSelfVariable'](_0x491d39))return this['selfValue'](_0x491d39);else return DataManager[_0x725a27(0x4be)](_0x491d39)?this['mapValue'](_0x491d39):VisuMZ[_0x725a27(0x5f3)]['Game_Variables_value']['call'](this,_0x491d39);}},Game_Variables[_0x494efb(0x2f2)]={},Game_Variables[_0x494efb(0x319)][_0x494efb(0x3fd)]=function(_0xf91d66){const _0x53365e=_0x494efb;if(!Game_Variables[_0x53365e(0x2f2)][_0xf91d66]){$dataSystem['variables'][_0xf91d66][_0x53365e(0x4f2)](/<JS>\s*([\s\S]*)\s*<\/JS>/i);const _0xf8b764=_0x53365e(0x50f)['format'](String(RegExp['$1']));Game_Variables[_0x53365e(0x2f2)][_0xf91d66]=new Function('variableId',_0xf8b764);}const _0x3adfc1=$gameTemp[_0x53365e(0x55d)]()||this;return Game_Variables['advancedFunc'][_0xf91d66]['call'](_0x3adfc1,_0xf91d66);},Game_Variables['prototype'][_0x494efb(0x200)]=function(_0x523179){const _0x4574e6=_0x494efb,_0x5de5e4=$gameTemp['getSelfTarget']()||this;if(_0x5de5e4[_0x4574e6(0x4bd)]!==Game_Event)return VisuMZ[_0x4574e6(0x5f3)][_0x4574e6(0x2d0)][_0x4574e6(0x1dc)](this,_0x523179);else{const _0x349875=[_0x5de5e4[_0x4574e6(0x17e)],_0x5de5e4[_0x4574e6(0x3ea)],_0x4574e6(0x146)[_0x4574e6(0x4d8)](_0x523179)];return $gameSelfSwitches['value'](_0x349875);}},Game_Variables[_0x494efb(0x319)]['mapValue']=function(_0x446ec4){const _0x4fe7db=_0x494efb,_0x42e4f6=$gameMap?$gameMap[_0x4fe7db(0x480)]():0x0,_0x51350d=[0x0,0x0,_0x4fe7db(0x52f)['format'](_0x42e4f6,_0x446ec4)];return $gameSelfSwitches[_0x4fe7db(0x374)](_0x51350d)||0x0;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x310)]=Game_Variables[_0x494efb(0x319)][_0x494efb(0x1be)],Game_Variables[_0x494efb(0x319)][_0x494efb(0x1be)]=function(_0x2cbe94,_0x44efa4){const _0x3ce9e3=_0x494efb;typeof _0x2cbe94===_0x3ce9e3(0x1a8)&&(_0x2cbe94=VisuMZ[_0x3ce9e3(0x484)][switchId['toUpperCase']()[_0x3ce9e3(0x3c4)]()]||0x1);if(DataManager['isSelfVariable'](_0x2cbe94))this[_0x3ce9e3(0x4a3)](_0x2cbe94,_0x44efa4);else DataManager[_0x3ce9e3(0x4be)](_0x2cbe94)?this['setMapValue'](_0x2cbe94,_0x44efa4):VisuMZ[_0x3ce9e3(0x5f3)]['Game_Variables_setValue'][_0x3ce9e3(0x1dc)](this,_0x2cbe94,_0x44efa4);},Game_Variables[_0x494efb(0x319)][_0x494efb(0x4a3)]=function(_0x173ef6,_0x4dd96b){const _0x30fa9f=_0x494efb,_0x467915=$gameTemp[_0x30fa9f(0x55d)]()||this;if(_0x467915['constructor']!==Game_Event)VisuMZ[_0x30fa9f(0x5f3)]['Game_Variables_setValue']['call'](this,_0x173ef6,_0x4dd96b);else{const _0x35d1cc=[_0x467915[_0x30fa9f(0x17e)],_0x467915['_eventId'],_0x30fa9f(0x146)[_0x30fa9f(0x4d8)](_0x173ef6)];$gameSelfSwitches['setValue'](_0x35d1cc,_0x4dd96b);}},Game_Variables[_0x494efb(0x319)][_0x494efb(0x486)]=function(_0x3fdada,_0x327782){const _0x27e715=_0x494efb,_0x4701e9=$gameMap?$gameMap[_0x27e715(0x480)]():0x0,_0x19d179=[0x0,0x0,'Map\x20%1\x20Variable\x20%2'[_0x27e715(0x4d8)](_0x4701e9,_0x3fdada)];$gameSelfSwitches['setValue'](_0x19d179,_0x327782);},VisuMZ['EventsMoveCore'][_0x494efb(0x5c2)]=Game_SelfSwitches[_0x494efb(0x319)]['value'],Game_SelfSwitches[_0x494efb(0x319)]['value']=function(_0x21a55d){const _0x297ff3=_0x494efb;if(_0x21a55d[0x2][_0x297ff3(0x4f2)](/(?:SELF|MAP)/i))return this['selfValue'](_0x21a55d);else{return VisuMZ[_0x297ff3(0x5f3)][_0x297ff3(0x5c2)]['call'](this,_0x21a55d);;}},Game_SelfSwitches['prototype'][_0x494efb(0x200)]=function(_0x3fa131){const _0xee3f4b=_0x494efb;return _0x3fa131[0x2][_0xee3f4b(0x4f2)](/VAR/i)?this['_data'][_0x3fa131]||0x0:!!this[_0xee3f4b(0x5cc)][_0x3fa131];},VisuMZ['EventsMoveCore'][_0x494efb(0x456)]=Game_SelfSwitches[_0x494efb(0x319)]['setValue'],Game_SelfSwitches[_0x494efb(0x319)][_0x494efb(0x1be)]=function(_0x53fbe2,_0x1110bd){const _0x4460fb=_0x494efb;_0x53fbe2[0x2]['match'](/(?:SELF|MAP)/i)?this['setSelfValue'](_0x53fbe2,_0x1110bd):VisuMZ[_0x4460fb(0x5f3)][_0x4460fb(0x456)][_0x4460fb(0x1dc)](this,_0x53fbe2,_0x1110bd);},Game_SelfSwitches[_0x494efb(0x319)][_0x494efb(0x4a3)]=function(_0x38dd60,_0x2818b4){const _0x3d2f3c=_0x494efb;this[_0x3d2f3c(0x5cc)][_0x38dd60]=_0x38dd60[0x2][_0x3d2f3c(0x4f2)](/VAR/i)?_0x2818b4:!!_0x2818b4,this['onChange']();},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x3cb)]=Scene_Map[_0x494efb(0x319)]['createDisplayObjects'],Scene_Map[_0x494efb(0x319)]['createDisplayObjects']=function(){const _0x36536e=_0x494efb;$gameMap['resetExitSelfSwitches'](),VisuMZ[_0x36536e(0x5f3)][_0x36536e(0x3cb)]['call'](this);},Game_Map['prototype']['resetExitSelfSwitches']=function(){const _0x2a7a17=_0x494efb;if(this[_0x2a7a17(0x2a4)]===this[_0x2a7a17(0x480)]())return;this[_0x2a7a17(0x2a4)]=this[_0x2a7a17(0x480)](),this[_0x2a7a17(0x572)]=undefined;const _0x357a86=this[_0x2a7a17(0x598)]();for(const _0x8a1a5f of _0x357a86){if(_0x8a1a5f)$gameSelfSwitches[_0x2a7a17(0x526)](_0x8a1a5f);}},Game_SelfSwitches[_0x494efb(0x319)][_0x494efb(0x526)]=function(_0x1bb87b){const _0x4f4b9c=_0x494efb;if(!_0x1bb87b)return;if(!_0x1bb87b[_0x4f4b9c(0x115)]())return;const _0x248bce=_0x1bb87b['event']()[_0x4f4b9c(0x3f7)]||'';if(_0x248bce[_0x4f4b9c(0x4f2)](/<(?:EXIT RESET|EXIT|TEMP|TEMPORARY) (?:SELF|SELF SWITCH|SELF SWITCHES|SELF DATA)>/i)){const _0xb63dfe=_0x4f4b9c(0x114)[_0x4f4b9c(0x4d8)]($gameMap[_0x4f4b9c(0x17e)],_0x1bb87b[_0x4f4b9c(0x3ea)]),_0x4e8d63=Object['keys'](this[_0x4f4b9c(0x5cc)])[_0x4f4b9c(0x415)](_0x750e82=>_0x750e82[_0x4f4b9c(0x37e)](_0xb63dfe));while(_0x4e8d63['length']>0x0){const _0x312e45=_0x4e8d63[_0x4f4b9c(0x196)]();delete this[_0x4f4b9c(0x5cc)][_0x312e45];}}},Game_SelfSwitches['prototype'][_0x494efb(0x555)]=function(_0x219094){const _0x67b5e1=_0x494efb,_0x12f137='%1,'[_0x67b5e1(0x4d8)]($gameMap[_0x67b5e1(0x17e)]),_0x7ac635=Object[_0x67b5e1(0x175)](this['_data'])[_0x67b5e1(0x415)](_0x3bc549=>_0x3bc549['startsWith'](_0x12f137));while(_0x7ac635[_0x67b5e1(0x2df)]>0x0){const _0x4e67cf=_0x7ac635['shift']();delete this[_0x67b5e1(0x5cc)][_0x4e67cf];}_0x219094===$gameMap[_0x67b5e1(0x480)]()&&$gameMap[_0x67b5e1(0x121)]();},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x224)]=Game_Enemy[_0x494efb(0x319)][_0x494efb(0x2e6)],Game_Enemy[_0x494efb(0x319)][_0x494efb(0x2e6)]=function(_0xce5bdd){const _0x563dfb=_0x494efb;$gameTemp['registerSelfTarget'](this);const _0x190aa5=VisuMZ[_0x563dfb(0x5f3)]['Game_Enemy_meetsSwitchCondition'][_0x563dfb(0x1dc)](this,_0xce5bdd);return $gameTemp[_0x563dfb(0x250)](),_0x190aa5;},VisuMZ[_0x494efb(0x5f3)]['Game_Party_hasEncounterHalf']=Game_Party[_0x494efb(0x319)]['hasEncounterHalf'],Game_Party[_0x494efb(0x319)][_0x494efb(0x4fb)]=function(){const _0x438414=_0x494efb;if(this[_0x438414(0x539)]())return!![];return VisuMZ[_0x438414(0x5f3)][_0x438414(0x367)][_0x438414(0x1dc)](this);},Game_Party['prototype'][_0x494efb(0x539)]=function(){const _0x54944c=_0x494efb;if(this[_0x54944c(0x3c0)])return![];return $isTileEncounterHalf($gamePlayer['x'],$gamePlayer['y']);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x31f)]=Game_Party[_0x494efb(0x319)][_0x494efb(0x296)],Game_Party[_0x494efb(0x319)][_0x494efb(0x296)]=function(){const _0x40290b=_0x494efb;if(this['isPlayerWithinEncounterNoneEvents']())return!![];return VisuMZ[_0x40290b(0x5f3)][_0x40290b(0x31f)][_0x40290b(0x1dc)](this);},Game_Party['prototype']['isPlayerWithinEncounterNoneEvents']=function(){if(this['_checkEncounterRaw'])return![];return $isTileEncounterNone($gamePlayer['x'],$gamePlayer['y']);};var $isTileEncounterHalf=function(_0x5cc4c6,_0x148170){const _0x74ce83=_0x494efb;if(!$gameMap)return![];_0x5cc4c6=Math[_0x74ce83(0x433)](_0x5cc4c6||0x0),_0x148170=Math['round'](_0x148170||0x0);const _0x38c776=$gameMap[_0x74ce83(0x598)]();for(const _0x128c6a of _0x38c776){if(!_0x128c6a)continue;if(_0x128c6a['_erased'])continue;const _0x1213b8=_0x128c6a[_0x74ce83(0x4b0)](!![]),_0x486ca7=_0x128c6a[_0x74ce83(0x4ca)](!![]);if($gameMap[_0x74ce83(0x5f7)](_0x5cc4c6,_0x148170,_0x128c6a,_0x1213b8,_0x486ca7))return!![];}return![];},$isTileEncounterNone=function(_0xa01ea3,_0x2a71ff){const _0x164a8a=_0x494efb;if(!$gameMap)return![];_0xa01ea3=Math['round'](_0xa01ea3||0x0),_0x2a71ff=Math[_0x164a8a(0x433)](_0x2a71ff||0x0);const _0x209b9b=$gameMap[_0x164a8a(0x598)]();for(const _0x22024a of _0x209b9b){if(!_0x22024a)continue;if(_0x22024a[_0x164a8a(0x51a)])continue;const _0x49d182=_0x22024a[_0x164a8a(0x4b0)](![]),_0x3a0d74=_0x22024a['encounterProximityDistance'](![]);if($gameMap[_0x164a8a(0x5f7)](_0xa01ea3,_0x2a71ff,_0x22024a,_0x49d182,_0x3a0d74))return!![];}return![];};VisuMZ[_0x494efb(0x5f3)]['Game_Troop_meetsConditions']=Game_Troop[_0x494efb(0x319)][_0x494efb(0x2e9)],Game_Troop[_0x494efb(0x319)][_0x494efb(0x2e9)]=function(_0x3bc98a){const _0x334d5c=_0x494efb;$gameTemp[_0x334d5c(0x5fb)](this);const _0x53b238=VisuMZ['EventsMoveCore'][_0x334d5c(0x4d6)][_0x334d5c(0x1dc)](this,_0x3bc98a);return $gameTemp[_0x334d5c(0x250)](),_0x53b238;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x3f9)]=Game_Map[_0x494efb(0x319)][_0x494efb(0x444)],Game_Map[_0x494efb(0x319)][_0x494efb(0x444)]=function(_0x4b249e){const _0x60fd46=_0x494efb;this['removeTemporaryMapSpawnedEvents'](_0x4b249e),this[_0x60fd46(0x211)](),VisuMZ['EventsMoveCore']['Game_Map_setup'][_0x60fd46(0x1dc)](this,_0x4b249e),this['clearEventCache'](),this[_0x60fd46(0x3e1)](),this[_0x60fd46(0x344)](),this[_0x60fd46(0x5c7)](),this[_0x60fd46(0x2dc)](),this[_0x60fd46(0x369)](),this['setupFollowerVisibilityOverrides'](),this[_0x60fd46(0x54d)](),this[_0x60fd46(0x282)](),this[_0x60fd46(0x5de)](),this[_0x60fd46(0x211)]();},VisuMZ[_0x494efb(0x5f3)]['Game_Map_setupEvents']=Game_Map[_0x494efb(0x319)]['setupEvents'],Game_Map[_0x494efb(0x319)][_0x494efb(0x475)]=function(){const _0x4ca7d1=_0x494efb;VisuMZ[_0x4ca7d1(0x5f3)][_0x4ca7d1(0x304)][_0x4ca7d1(0x1dc)](this),this['refreshIfNeeded']();},Game_Map[_0x494efb(0x3c5)]=0xc8,Game_Map[_0x494efb(0x319)][_0x494efb(0x55a)]=function(){const _0x53908e=_0x494efb,_0x19bb81=Game_Map[_0x53908e(0x3c5)];this[_0x53908e(0x215)]=this[_0x53908e(0x598)]()['length']>_0x19bb81;if(this[_0x53908e(0x215)]&&$gameTemp['isPlaytest']()){}},Game_Map[_0x494efb(0x319)]['isEventOverloaded']=function(){const _0x1ffedd=_0x494efb;return this[_0x1ffedd(0x215)];},Game_Map[_0x494efb(0x319)]['clearEventCache']=function(){const _0xeb104f=_0x494efb;this[_0xeb104f(0x572)]=undefined;},Game_Map[_0x494efb(0x319)][_0x494efb(0x3e1)]=function(){const _0x1d593d=_0x494efb;this['_diagonalSupport']=VisuMZ[_0x1d593d(0x5f3)]['Settings'][_0x1d593d(0x53e)][_0x1d593d(0x1ba)];const _0x2258de=$dataMap[_0x1d593d(0x3f7)]||'';if(_0x2258de[_0x1d593d(0x4f2)](/<DIAGONAL MOVEMENT: ON>/i))this[_0x1d593d(0x24d)]=!![];else _0x2258de[_0x1d593d(0x4f2)](/<DIAGONAL MOVEMENT: OFF>/i)&&(this[_0x1d593d(0x24d)]=![]);},Game_Map[_0x494efb(0x317)]=VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x18c)][_0x494efb(0x53e)][_0x494efb(0x1d5)]??![],Game_Map[_0x494efb(0x319)][_0x494efb(0x151)]=function(){const _0x486244=_0x494efb;if(Utils[_0x486244(0x581)]()){if(!Game_Map['MOBILE_DIAGONAL_PATHFINDING'])return![];}const _0x1ff57e=$gameSystem[_0x486244(0x382)]();if(_0x1ff57e===_0x486244(0x35c))return!![];if(_0x1ff57e===_0x486244(0x2aa))return![];if(this['_diagonalSupport']===undefined)this['setupDiagonalSupport']();return this[_0x486244(0x24d)];},Game_Map[_0x494efb(0x319)][_0x494efb(0x412)]=function(_0x4c7462,_0x35c008){const _0x4f1e3c=_0x494efb;if([0x1,0x4,0x7][_0x4f1e3c(0x568)](_0x35c008))_0x4c7462-=0x1;if([0x3,0x6,0x9][_0x4f1e3c(0x568)](_0x35c008))_0x4c7462+=0x1;return this[_0x4f1e3c(0x52a)](_0x4c7462);},Game_Map[_0x494efb(0x319)]['roundYWithDirection']=function(_0x69573b,_0x55aa2b){const _0x4a33df=_0x494efb;if([0x1,0x2,0x3]['includes'](_0x55aa2b))_0x69573b+=0x1;if([0x7,0x8,0x9][_0x4a33df(0x568)](_0x55aa2b))_0x69573b-=0x1;return this[_0x4a33df(0x43e)](_0x69573b);},Game_Map['prototype'][_0x494efb(0x434)]=function(_0x89a212,_0x1da801,_0x171af8,_0x216bd9){const _0x242982=_0x494efb;return Math[_0x242982(0x214)](Math[_0x242982(0x43c)](this['deltaX'](_0x89a212,_0x171af8)),Math[_0x242982(0x43c)](this[_0x242982(0x39e)](_0x1da801,_0x216bd9)));},Game_Map[_0x494efb(0x319)][_0x494efb(0x344)]=function(){const _0x4b729e=_0x494efb,_0x27380b=VisuMZ[_0x4b729e(0x5f3)][_0x4b729e(0x18c)][_0x4b729e(0x39f)],_0x562d6f={},_0x26df82=['Allow','Forbid',_0x4b729e(0x117)],_0x3832f1=[_0x4b729e(0x357),'Walk','Player','Event',_0x4b729e(0x14a),_0x4b729e(0x221),_0x4b729e(0x4e4),_0x4b729e(0x32f)];for(const _0x1aaf4d of _0x26df82){for(const _0x5d0f38 of _0x3832f1){const _0x45a501=_0x4b729e(0x11e)['format'](_0x5d0f38,_0x1aaf4d);_0x27380b[_0x45a501]&&(_0x562d6f[_0x45a501]=_0x27380b[_0x45a501][_0x4b729e(0x426)](0x0));}}const _0x1d5319=$dataMap[_0x4b729e(0x3f7)]||'',_0x52a912=_0x1d5319[_0x4b729e(0x4f2)](/<(.*) (.*) REGION:[ ]*(\d+(?:\s*,\s*\d+)*)>/gi);if(_0x52a912)for(const _0x52bb37 of _0x52a912){_0x52bb37[_0x4b729e(0x4f2)](/<(.*) (.*) REGION:[ ]*(\d+(?:\s*,\s*\d+)*)>/i);let _0xa00c00=String(RegExp['$1'])[_0x4b729e(0x48a)]()[_0x4b729e(0x3c4)](),_0x1be046=String(RegExp['$2'])['toLowerCase']()['trim']();const _0x21e16e=JSON['parse']('['+RegExp['$3'][_0x4b729e(0x4f2)](/\d+/g)+']');_0xa00c00=_0xa00c00['charAt'](0x0)['toUpperCase']()+_0xa00c00[_0x4b729e(0x426)](0x1),_0x1be046=_0x1be046[_0x4b729e(0x481)](0x0)[_0x4b729e(0x30c)]()+_0x1be046[_0x4b729e(0x426)](0x1);const _0x589311=_0x4b729e(0x11e)[_0x4b729e(0x4d8)](_0xa00c00,_0x1be046);if(_0x562d6f[_0x589311])_0x562d6f[_0x589311]=_0x562d6f[_0x589311][_0x4b729e(0x594)](_0x21e16e);}this[_0x4b729e(0x19e)]=_0x562d6f;},Game_Map['prototype']['isRegionAllowPass']=function(_0x16908d,_0x37f2e7,_0x27b00a,_0x357f99){const _0x265c01=_0x494efb,_0x2ecfed=this['roundXWithDirection'](_0x16908d,_0x27b00a),_0x564dd5=this['roundYWithDirection'](_0x37f2e7,_0x27b00a),_0x585798=this['regionId'](_0x2ecfed,_0x564dd5),_0x3030a7=this[_0x265c01(0x19e)];if(_0x3030a7[_0x265c01(0x131)]['includes'](_0x585798))return!![];else{if(_0x357f99===_0x265c01(0x4e3))return _0x3030a7[_0x265c01(0x542)]['includes'](_0x585798)||_0x3030a7[_0x265c01(0x1ac)]['includes'](_0x585798);else{if(_0x357f99==='event')return _0x3030a7[_0x265c01(0x346)][_0x265c01(0x568)](_0x585798)||_0x3030a7[_0x265c01(0x1ac)][_0x265c01(0x568)](_0x585798);else{if(_0x3030a7[_0x265c01(0x4cc)][_0x265c01(0x568)](_0x585798))return!![];else{const _0x52438f=_0x265c01(0x38f)[_0x265c01(0x4d8)](_0x357f99[_0x265c01(0x481)](0x0)[_0x265c01(0x30c)]()+_0x357f99[_0x265c01(0x426)](0x1));if(_0x3030a7[_0x52438f])return _0x3030a7[_0x52438f][_0x265c01(0x568)](_0x585798);}}}}return![];},Game_Map['prototype'][_0x494efb(0x25e)]=function(_0x262062,_0x468a9d,_0x1fa6a2,_0x22dbbb){const _0xeae529=_0x494efb,_0x3728c3=this['roundXWithDirection'](_0x262062,_0x1fa6a2),_0x5741fc=this['roundYWithDirection'](_0x468a9d,_0x1fa6a2),_0x2d525e=this[_0xeae529(0x33f)](_0x3728c3,_0x5741fc),_0x470186=this[_0xeae529(0x19e)];if(_0x470186[_0xeae529(0x595)][_0xeae529(0x568)](_0x2d525e))return!![];else{if(_0x22dbbb==='player')return _0x470186[_0xeae529(0x31e)]['includes'](_0x2d525e)||_0x470186[_0xeae529(0x181)]['includes'](_0x2d525e);else{if(_0x22dbbb===_0xeae529(0x115))return _0x470186['EventForbid']['includes'](_0x2d525e)||_0x470186[_0xeae529(0x181)][_0xeae529(0x568)](_0x2d525e);else{if(_0x470186['VehicleForbid'][_0xeae529(0x568)](_0x2d525e))return!![];else{const _0x21c7b8='%1Forbid'[_0xeae529(0x4d8)](_0x22dbbb[_0xeae529(0x481)](0x0)[_0xeae529(0x30c)]()+_0x22dbbb[_0xeae529(0x426)](0x1));if(_0x470186[_0x21c7b8])return _0x470186[_0x21c7b8][_0xeae529(0x568)](_0x2d525e);}}}}return![];},Game_Map['prototype'][_0x494efb(0x395)]=function(_0x32a682,_0x43b2f3,_0x3b905d,_0xa4a8ba){const _0x3bdcca=_0x494efb;_0x3b905d=_0xa4a8ba===_0x3bdcca(0x204)?0x5:_0x3b905d;const _0x54eb39=this[_0x3bdcca(0x412)](_0x32a682,_0x3b905d),_0x3343a7=this[_0x3bdcca(0x3d2)](_0x43b2f3,_0x3b905d),_0x2b2bb1=this[_0x3bdcca(0x33f)](_0x54eb39,_0x3343a7),_0x52dcb6=this[_0x3bdcca(0x19e)];if(_0x52dcb6[_0x3bdcca(0x513)][_0x3bdcca(0x568)](_0x2b2bb1))return!![];else{const _0x2367c5=_0x3bdcca(0x4a7)[_0x3bdcca(0x4d8)](_0xa4a8ba[_0x3bdcca(0x481)](0x0)[_0x3bdcca(0x30c)]()+_0xa4a8ba[_0x3bdcca(0x426)](0x1));if(_0x52dcb6[_0x2367c5])return _0x52dcb6[_0x2367c5][_0x3bdcca(0x568)](_0x2b2bb1);}return![];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x438)]=Game_Map['prototype'][_0x494efb(0x116)],Game_Map[_0x494efb(0x319)][_0x494efb(0x116)]=function(){const _0x15e02c=_0x494efb;VisuMZ[_0x15e02c(0x5f3)][_0x15e02c(0x438)]['call'](this),this[_0x15e02c(0x1fc)]();},Game_Map[_0x494efb(0x319)]['checkNeedForPeriodicRefresh']=function(){const _0x3a752e=_0x494efb;this[_0x3a752e(0x4bb)]=![];if(this[_0x3a752e(0x598)]()[_0x3a752e(0x277)](_0x1486ec=>_0x1486ec[_0x3a752e(0x16c)]())){this['_needsPeriodicRefresh']=!![];return;}if(this[_0x3a752e(0x598)]()[_0x3a752e(0x277)](_0x5174cc=>_0x5174cc['hasCPCs']())){this[_0x3a752e(0x4bb)]=!![];return;}if(this[_0x3a752e(0x381)][_0x3a752e(0x277)](_0x1acae5=>_0x1acae5[_0x3a752e(0x16c)]())){this[_0x3a752e(0x4bb)]=!![];return;}if(this[_0x3a752e(0x381)]['some'](_0x33578d=>_0x33578d['hasCPCs']())){this[_0x3a752e(0x4bb)]=!![];return;}},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x44b)]=Game_Map['prototype'][_0x494efb(0x38c)],Game_Map[_0x494efb(0x319)][_0x494efb(0x38c)]=function(_0x7c89c8){this['updatePeriodicRefresh'](),VisuMZ['EventsMoveCore']['Game_Map_update']['call'](this,_0x7c89c8);},Game_Map[_0x494efb(0x319)][_0x494efb(0x345)]=function(){const _0x278bbc=_0x494efb;if(!this[_0x278bbc(0x4bb)])return;this[_0x278bbc(0x3e4)]=this['_periodicRefreshTimer']||0x3c,this[_0x278bbc(0x3e4)]--,this[_0x278bbc(0x3e4)]<=0x0&&(this['requestRefresh'](),this[_0x278bbc(0x3e4)]=0x3c);},VisuMZ['EventsMoveCore'][_0x494efb(0x3a3)]=Game_Map[_0x494efb(0x319)][_0x494efb(0x528)],Game_Map[_0x494efb(0x319)]['isDashDisabled']=function(){const _0x7076e9=_0x494efb;if(!$gameSystem[_0x7076e9(0x5a7)]())return!![];return VisuMZ[_0x7076e9(0x5f3)][_0x7076e9(0x3a3)]['call'](this);},Game_Map[_0x494efb(0x319)]['setupSaveEventLocations']=function(){const _0x3a8f9e=_0x494efb;this[_0x3a8f9e(0x19a)]=![];const _0x144381=$dataMap[_0x3a8f9e(0x3f7)]||'';_0x144381[_0x3a8f9e(0x4f2)](/<SAVE EVENT (?:LOCATION|LOCATIONS)>/i)&&(this[_0x3a8f9e(0x19a)]=!![]);},Game_Map['prototype'][_0x494efb(0x605)]=function(){const _0x2618d6=_0x494efb;if(this[_0x2618d6(0x19a)]===undefined)this[_0x2618d6(0x5c7)]();return this[_0x2618d6(0x19a)];},Game_Map[_0x494efb(0x319)][_0x494efb(0x170)]=function(_0x3a0ff1){const _0xfa191c=_0x494efb;_0x3a0ff1!==this[_0xfa191c(0x480)]()&&$gamePlayer&&$gameSystem[_0xfa191c(0x170)](this['mapId']());},Game_Map[_0x494efb(0x319)][_0x494efb(0x2dc)]=function(){const _0x1784dc=_0x494efb;this['_spawnedEvents']=$gameSystem[_0x1784dc(0x505)](this['mapId']()),this['_needsRefresh']=!![];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x5d0)]=Game_Map[_0x494efb(0x319)][_0x494efb(0x598)],Game_Map['prototype'][_0x494efb(0x598)]=function(){const _0x42eb9e=_0x494efb;if(this[_0x42eb9e(0x572)])return this[_0x42eb9e(0x572)];const _0x1345e0=VisuMZ['EventsMoveCore'][_0x42eb9e(0x5d0)][_0x42eb9e(0x1dc)](this),_0x2a4409=_0x1345e0[_0x42eb9e(0x594)](this[_0x42eb9e(0x2cb)]||[]);return this[_0x42eb9e(0x572)]=_0x2a4409[_0x42eb9e(0x415)](_0x24faa0=>!!_0x24faa0),this[_0x42eb9e(0x572)];},VisuMZ[_0x494efb(0x5f3)]['Game_Map_event']=Game_Map[_0x494efb(0x319)][_0x494efb(0x115)],Game_Map['prototype']['event']=function(_0x103ebe){const _0x4b7488=_0x494efb;return _0x103ebe>=0x3e8?(_0x103ebe-=0x3e8,this['_spawnedEvents'][_0x103ebe]):VisuMZ[_0x4b7488(0x5f3)]['Game_Map_event']['call'](this,_0x103ebe);},Game_Map[_0x494efb(0x319)][_0x494efb(0x203)]=function(_0x478dfe){const _0x466a54=_0x494efb,_0x276c09=this[_0x466a54(0x115)](_0x478dfe);if(_0x276c09)_0x276c09[_0x466a54(0x5f6)]();},Game_Map['prototype'][_0x494efb(0x54e)]=function(){const _0x486c22=_0x494efb,_0x5dcdee={'template':'Button','mapId':0x1,'eventId':0xc,'x':$gamePlayer['x']+0x1,'y':$gamePlayer['y']+0x1,'spawnPreserved':!![],'spawnEventId':this[_0x486c22(0x2cb)][_0x486c22(0x2df)]+0x3e8};this[_0x486c22(0x520)](_0x5dcdee);},Game_Map[_0x494efb(0x319)][_0x494efb(0x576)]=function(_0x3c43cd,_0x472b7d){const _0x515ef1=_0x494efb;if(this[_0x515ef1(0x1c2)](_0x3c43cd,_0x472b7d)[_0x515ef1(0x2df)]>0x0)return!![];if($gamePlayer['x']===_0x3c43cd&&$gamePlayer['y']===_0x472b7d)return!![];if(this[_0x515ef1(0x5a0)]()['posNt'](_0x3c43cd,_0x472b7d))return!![];if(this[_0x515ef1(0x38b)]()[_0x515ef1(0x4bf)](_0x3c43cd,_0x472b7d))return!![];return![];},Game_Map[_0x494efb(0x319)][_0x494efb(0x3c8)]=function(_0x12dd69,_0x1d2b1f,_0x534b56){const _0x553197=_0x494efb;$gameTemp[_0x553197(0x182)]=_0x12dd69;const _0x16c799=new Game_Event(_0x12dd69[_0x553197(0x480)],_0x12dd69['eventId']);$gameTemp[_0x553197(0x182)]=undefined,_0x16c799['refresh']();let _0x7086cc=_0x1d2b1f-_0x16c799[_0x553197(0x1d7)][_0x553197(0x258)],_0x50e7af=_0x1d2b1f+_0x16c799[_0x553197(0x1d7)][_0x553197(0x490)],_0x13e90a=_0x534b56-_0x16c799['_addedHitbox']['up'],_0x2db74c=_0x534b56+_0x16c799['_addedHitbox']['down'];for(let _0x19fed5=_0x7086cc;_0x19fed5<=_0x50e7af;_0x19fed5++){for(let _0x4faf75=_0x13e90a;_0x4faf75<=_0x2db74c;_0x4faf75++){if(this[_0x553197(0x576)](_0x19fed5,_0x4faf75))return![];}}return!![];},Game_Map[_0x494efb(0x319)][_0x494efb(0x520)]=function(_0x36acb7){const _0x5150bc=_0x494efb;$gameTemp[_0x5150bc(0x182)]=_0x36acb7;const _0x16215a=new Game_Event(_0x36acb7[_0x5150bc(0x480)],_0x36acb7[_0x5150bc(0x1f9)]);$gameTemp[_0x5150bc(0x182)]=undefined,this[_0x5150bc(0x2cb)]['push'](_0x16215a),_0x16215a[_0x5150bc(0x50b)](_0x36acb7),this[_0x5150bc(0x211)]();},Game_Map[_0x494efb(0x319)]['prepareSpawnedEventAtXY']=function(_0xebac99,_0x1079bf,_0xf1b02b){const _0x4ed511=_0x494efb,_0x4971ae=_0xebac99[_0x4ed511(0x564)][_0x4ed511(0x30c)]()[_0x4ed511(0x3c4)]();if(_0x4971ae!==_0x4ed511(0x281)){const _0x1376c9=VisuMZ[_0x4ed511(0x3f6)][_0x4971ae];_0x1376c9&&(_0xebac99[_0x4ed511(0x480)]=_0x1376c9[_0x4ed511(0x574)],_0xebac99['eventId']=_0x1376c9['EventID']);}const _0x50f840=_0xebac99['x'],_0x2666f6=_0xebac99['y'];if(!this[_0x4ed511(0x347)](_0x50f840,_0x2666f6))return![];if(_0x1079bf){if(this['checkExistingEntitiesAt'](_0x50f840,_0x2666f6))return![];if(!this[_0x4ed511(0x3c8)](_0xebac99,_0x50f840,_0x2666f6))return![];}if(_0xf1b02b){if(!this[_0x4ed511(0x3ed)](_0x50f840,_0x2666f6))return![];}return this[_0x4ed511(0x520)](_0xebac99),!![];},Game_Map[_0x494efb(0x319)]['prepareSpawnedEventAtRegion']=function(_0xa61893,_0x140d00,_0x5f0bf9,_0x2f6ddc){const _0x52f039=_0x494efb,_0x1a18de=_0xa61893[_0x52f039(0x564)]['toUpperCase']()[_0x52f039(0x3c4)]();if(_0x1a18de!=='UNTITLED'){const _0x4bad42=VisuMZ[_0x52f039(0x3f6)][_0x1a18de];_0x4bad42&&(_0xa61893[_0x52f039(0x480)]=_0x4bad42[_0x52f039(0x574)],_0xa61893[_0x52f039(0x1f9)]=_0x4bad42[_0x52f039(0x233)]);}const _0x5a3b8d=[],_0x46afe4=this[_0x52f039(0x59a)](),_0x2c2a7a=this[_0x52f039(0x278)]();for(let _0x479586=0x0;_0x479586<_0x46afe4;_0x479586++){for(let _0x3df958=0x0;_0x3df958<_0x2c2a7a;_0x3df958++){if(!_0x140d00[_0x52f039(0x568)](this[_0x52f039(0x33f)](_0x479586,_0x3df958)))continue;if(!this[_0x52f039(0x347)](_0x479586,_0x3df958))continue;if(_0x5f0bf9){if(this[_0x52f039(0x576)](_0x479586,_0x3df958))continue;if(!this[_0x52f039(0x3c8)](_0xa61893,_0x479586,_0x3df958))continue;}if(_0x2f6ddc){if(!this[_0x52f039(0x3ed)](_0x479586,_0x3df958))continue;}_0x5a3b8d['push']([_0x479586,_0x3df958]);}}if(_0x5a3b8d['length']>0x0){const _0x4d3a19=_0x5a3b8d[Math[_0x52f039(0x4d7)](_0x5a3b8d[_0x52f039(0x2df)])];return _0xa61893['x']=_0x4d3a19[0x0],_0xa61893['y']=_0x4d3a19[0x1],this['createSpawnedEventWithData'](_0xa61893),!![];}return![];},Game_Map[_0x494efb(0x319)][_0x494efb(0x1d8)]=function(_0x1d4fdb,_0x44f58d,_0x541f60,_0x31f96e){const _0x19bac9=_0x494efb,_0x32d6c3=_0x1d4fdb[_0x19bac9(0x564)]['toUpperCase']()['trim']();if(_0x32d6c3!==_0x19bac9(0x281)){const _0x3a1704=VisuMZ[_0x19bac9(0x3f6)][_0x32d6c3];_0x3a1704&&(_0x1d4fdb[_0x19bac9(0x480)]=_0x3a1704[_0x19bac9(0x574)],_0x1d4fdb[_0x19bac9(0x1f9)]=_0x3a1704[_0x19bac9(0x233)]);}const _0x9f1d8f=[],_0x5bad8a=this[_0x19bac9(0x59a)](),_0x5b0845=this[_0x19bac9(0x278)]();for(let _0x5f09fb=0x0;_0x5f09fb<_0x5bad8a;_0x5f09fb++){for(let _0x5ac55e=0x0;_0x5ac55e<_0x5b0845;_0x5ac55e++){if(!_0x44f58d['includes'](this['terrainTag'](_0x5f09fb,_0x5ac55e)))continue;if(!this[_0x19bac9(0x347)](_0x5f09fb,_0x5ac55e))continue;if(_0x541f60){if(this[_0x19bac9(0x576)](_0x5f09fb,_0x5ac55e))continue;if(!this['isSpawnHitboxCollisionOk'](_0x1d4fdb,_0x5f09fb,_0x5ac55e))continue;}if(_0x31f96e){if(!this[_0x19bac9(0x3ed)](_0x5f09fb,_0x5ac55e))continue;}_0x9f1d8f[_0x19bac9(0x436)]([_0x5f09fb,_0x5ac55e]);}}if(_0x9f1d8f['length']>0x0){const _0x180490=_0x9f1d8f[Math[_0x19bac9(0x4d7)](_0x9f1d8f['length'])];return _0x1d4fdb['x']=_0x180490[0x0],_0x1d4fdb['y']=_0x180490[0x1],this[_0x19bac9(0x520)](_0x1d4fdb),!![];}return![];},Game_Map[_0x494efb(0x319)][_0x494efb(0x3ed)]=function(_0xdb4587,_0x2d78c1){const _0xa3fc4e=_0x494efb;if(this[_0xa3fc4e(0x1d4)](_0xdb4587,_0x2d78c1,0x2))return!![];if(this['isPassable'](_0xdb4587,_0x2d78c1,0x4))return!![];if(this[_0xa3fc4e(0x1d4)](_0xdb4587,_0x2d78c1,0x6))return!![];if(this[_0xa3fc4e(0x1d4)](_0xdb4587,_0x2d78c1,0x8))return!![];return![];},Game_Map[_0x494efb(0x319)][_0x494efb(0x18f)]=function(_0x30ea55){const _0x18a349=_0x494efb;if(_0x30ea55<0x3e8)return;if(!this['_spawnedEvents'])return;const _0x5bce6c=this[_0x18a349(0x115)](_0x30ea55);_0x5bce6c['locate'](-0x1,-0x1),_0x5bce6c['erase'](),this['_spawnedEvents'][_0x30ea55-0x3e8]=null,this[_0x18a349(0x211)]();},Game_Map['prototype'][_0x494efb(0x147)]=function(){const _0x540cbe=_0x494efb;for(const _0x4abde8 of this[_0x540cbe(0x2cb)]){if(_0x4abde8)return _0x4abde8;}return null;},Game_Map[_0x494efb(0x319)][_0x494efb(0x210)]=function(){const _0x53a3b0=_0x494efb,_0x5f4efc=this[_0x53a3b0(0x147)]();return _0x5f4efc?_0x5f4efc[_0x53a3b0(0x3ea)]:0x0;},Game_Map[_0x494efb(0x319)]['lastSpawnedEvent']=function(){const _0x223397=_0x494efb,_0x2ebfa0=this['_spawnedEvents'][_0x223397(0x426)](0x0)['reverse']();for(const _0x32f04f of _0x2ebfa0){if(_0x32f04f)return _0x32f04f;}return null;},Game_Map[_0x494efb(0x319)][_0x494efb(0x491)]=function(){const _0x1bae7f=_0x494efb,_0x56c3ac=this[_0x1bae7f(0x31a)]();return _0x56c3ac?_0x56c3ac[_0x1bae7f(0x3ea)]:0x0;},Game_Map[_0x494efb(0x319)][_0x494efb(0x5aa)]=function(_0x1bc358,_0xc76826){const _0x482654=_0x494efb,_0x790fe0=this['eventsXy'](_0x1bc358,_0xc76826);for(const _0x2edea4 of _0x790fe0){if(!_0x2edea4)continue;if(_0x2edea4[_0x482654(0x46e)]())this['despawnEventId'](_0x2edea4[_0x482654(0x3ea)]);}},Game_Map['prototype'][_0x494efb(0x57c)]=function(_0x44fb61){const _0x66429e=_0x494efb;for(const _0x3c4339 of this[_0x66429e(0x2cb)]){if(!_0x3c4339)continue;_0x44fb61[_0x66429e(0x568)](_0x3c4339['regionId']())&&this[_0x66429e(0x18f)](_0x3c4339[_0x66429e(0x3ea)]);}},Game_Map[_0x494efb(0x319)][_0x494efb(0x537)]=function(_0x522e11){const _0xa3f17c=_0x494efb;for(const _0x1e1165 of this[_0xa3f17c(0x2cb)]){if(!_0x1e1165)continue;_0x522e11[_0xa3f17c(0x568)](_0x1e1165[_0xa3f17c(0x514)]())&&this[_0xa3f17c(0x18f)](_0x1e1165[_0xa3f17c(0x3ea)]);}},Game_Map[_0x494efb(0x319)]['despawnEverything']=function(){const _0x4dff13=_0x494efb;for(const _0x4e0473 of this[_0x4dff13(0x2cb)]){if(!_0x4e0473)continue;this[_0x4dff13(0x18f)](_0x4e0473[_0x4dff13(0x3ea)]);}},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x40f)]=Game_Map[_0x494efb(0x319)][_0x494efb(0x174)],Game_Map[_0x494efb(0x319)]['unlockEvent']=function(_0x224513){const _0x2acf30=_0x494efb;VisuMZ[_0x2acf30(0x5f3)][_0x2acf30(0x40f)][_0x2acf30(0x1dc)](this,_0x224513);if(_0x224513>=0x3e8){const _0x267d56=this[_0x2acf30(0x115)](_0x224513);if(_0x267d56)_0x267d56[_0x2acf30(0x58f)]();}},Game_Map[_0x494efb(0x319)][_0x494efb(0x369)]=function(){const _0x112840=_0x494efb;this[_0x112840(0x4fe)]=![],this[_0x112840(0x579)]=![];if(!$dataMap)return;const _0x28886c=$dataMap[_0x112840(0x3f7)]||'';if(_0x28886c['match'](/<HIDE PLAYER>/i))this['_forceShowPlayer']=![],this['_forceHidePlayer']=!![];else _0x28886c[_0x112840(0x4f2)](/<SHOW PLAYER>/i)&&(this[_0x112840(0x4fe)]=!![],this[_0x112840(0x579)]=![]);},Game_Map['prototype'][_0x494efb(0x295)]=function(){return this['_forceShowPlayer']===undefined&&this['setupPlayerVisibilityOverrides'](),this['_forceShowPlayer'];},Game_Map[_0x494efb(0x319)]['isPlayerForceHidden']=function(){const _0x2152db=_0x494efb;return this[_0x2152db(0x579)]===undefined&&this[_0x2152db(0x369)](),this[_0x2152db(0x579)];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x2d3)]=Game_CharacterBase['prototype'][_0x494efb(0x5bb)],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x5bb)]=function(){const _0x174963=_0x494efb;if(this===$gamePlayer){if($gameMap['isPlayerForceShown']())return![];if($gameMap[_0x174963(0x365)]())return!![];}return VisuMZ[_0x174963(0x5f3)]['Game_CharacterBase_isTransparent'][_0x174963(0x1dc)](this);},Game_Map[_0x494efb(0x319)]['setupFollowerVisibilityOverrides']=function(){const _0x37e489=_0x494efb;this[_0x37e489(0x589)]=![],this[_0x37e489(0x3be)]=![];if(!$dataMap)return;const _0x599d93=$dataMap[_0x37e489(0x3f7)]||'';if(_0x599d93['match'](/<HIDE FOLLOWERS>/i))this[_0x37e489(0x589)]=![],this[_0x37e489(0x3be)]=!![];else _0x599d93[_0x37e489(0x4f2)](/<SHOW FOLLOWERS>/i)&&(this[_0x37e489(0x589)]=!![],this[_0x37e489(0x3be)]=![]);},Game_Map[_0x494efb(0x319)]['areFollowersForceShown']=function(){const _0x4fa277=_0x494efb;return this[_0x4fa277(0x589)]===undefined&&this[_0x4fa277(0x205)](),this[_0x4fa277(0x589)];},Game_Map[_0x494efb(0x319)][_0x494efb(0x360)]=function(){const _0x50b096=_0x494efb;return this['_forceHideFollower']===undefined&&this[_0x50b096(0x205)](),this['_forceHideFollower'];},VisuMZ['EventsMoveCore'][_0x494efb(0x127)]=Game_Followers[_0x494efb(0x319)][_0x494efb(0x1ae)],Game_Followers[_0x494efb(0x319)]['isVisible']=function(){const _0x34f8d6=_0x494efb;if($gameMap[_0x34f8d6(0x42b)]())return!![];if($gameMap['areFollowersForceHidden']())return![];return VisuMZ[_0x34f8d6(0x5f3)][_0x34f8d6(0x127)][_0x34f8d6(0x1dc)](this);},Game_Map['prototype'][_0x494efb(0x54d)]=function(){const _0x5911a3=_0x494efb,_0x5770eb=this['events'](),_0x5f0abd=[];$gameParty[_0x5911a3(0x3c0)]=!![];for(const _0xd07b4c of _0x5770eb){if(!_0xd07b4c)continue;if(_0xd07b4c[_0x5911a3(0x51a)])continue;_0xd07b4c[_0x5911a3(0x2b3)]()&&_0x5f0abd[_0x5911a3(0x436)](_0xd07b4c);}$gameParty[_0x5911a3(0x3c0)]=undefined;for(const _0x170045 of _0x5f0abd){if(!_0x170045)continue;if(_0x170045[_0x5911a3(0x51a)])continue;this[_0x5911a3(0x203)](_0x170045['eventId']());}},Game_Event['prototype'][_0x494efb(0x2b3)]=function(){const _0x3becba=_0x494efb,_0x5b4442=this['event']()['note']||'';if(_0x5b4442[_0x3becba(0x4f2)](/<ERASE IF ENC(?:|OUNTER) HALF>/i)){if($gameParty[_0x3becba(0x4fb)]())return!![];if($isTileEncounterHalf(this['x'],this['y']))return!![];}if(_0x5b4442[_0x3becba(0x4f2)](/<ERASE IF ENC(?:|OUNTER) NONE>/i)){if($gameParty[_0x3becba(0x296)]())return!![];if($isTileEncounterNone(this['x'],this['y']))return!![];}return![];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x209)]=Scene_Map['prototype'][_0x494efb(0x309)],Scene_Map[_0x494efb(0x319)][_0x494efb(0x309)]=function(){const _0x3fbed3=_0x494efb;VisuMZ[_0x3fbed3(0x5f3)][_0x3fbed3(0x209)][_0x3fbed3(0x1dc)](this),$gameMap['processEraseEncounterEvents']();},Game_Map[_0x494efb(0x319)][_0x494efb(0x282)]=function(){const _0x196c8e=_0x494efb;if(!$dataMap)return;if(!$dataMap[_0x196c8e(0x3f7)])return;const _0x3b8fa4=$dataMap[_0x196c8e(0x3f7)];if(_0x3b8fa4[_0x196c8e(0x4f2)](/<MAP LOAD COMMON EVENT(?:|S):[ ](.*)>/i)){const _0x3c4a93=String(RegExp['$1'])['split'](',')[_0x196c8e(0x4f7)](_0x5e3857=>Number(_0x5e3857));for(const _0x504ecd of _0x3c4a93){$gameTemp[_0x196c8e(0x192)](_0x504ecd);}}},Game_Map[_0x494efb(0x319)][_0x494efb(0x5de)]=function(){const _0x29023b=_0x494efb;if(!$dataMap)return;if(!$dataMap[_0x29023b(0x3f7)])return;const _0x43d84f=$dataMap['note'];if(_0x43d84f[_0x29023b(0x4f2)](/<JS ON MAP LOAD>\s*([\s\S]*)\s*<\/JS ON MAP LOAD>/i)){const _0x59f6fa=String(RegExp['$1']);try{eval(_0x59f6fa);}catch(_0x362231){console[_0x29023b(0x353)](_0x29023b(0x130));}}},Game_Map['prototype'][_0x494efb(0x1bb)]=function(){const _0x107b3d=_0x494efb;if(!$gamePlayer)return;if(!$gamePlayer[_0x107b3d(0x50c)]())return;if(!$dataMap)return;if(!$dataMap[_0x107b3d(0x3f7)])return;const _0x14f9a4=$dataMap[_0x107b3d(0x3f7)];if(_0x14f9a4['match'](/<JS ON MAP EXIT>\s*([\s\S]*)\s*<\/JS ON MAP EXIT>/i)){const _0x190e30=String(RegExp['$1']);try{eval(_0x190e30);}catch(_0x2a9340){console[_0x107b3d(0x353)]('<JS\x20ON\x20MAP\x20EXIT>\x20code\x20error');}}},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x399)]=Scene_Map[_0x494efb(0x319)]['create'],Scene_Map['prototype'][_0x494efb(0x427)]=function(){const _0x1f0f45=_0x494efb;if($gameMap)$gameMap[_0x1f0f45(0x1bb)]();VisuMZ['EventsMoveCore'][_0x1f0f45(0x399)][_0x1f0f45(0x1dc)](this);},Game_CommonEvent[_0x494efb(0x319)][_0x494efb(0x16c)]=function(){const _0x3bf923=_0x494efb,_0x194c27=this[_0x3bf923(0x115)]();return this[_0x3bf923(0x153)]()&&_0x194c27['trigger']>=0x1&&DataManager[_0x3bf923(0x473)](_0x194c27[_0x3bf923(0x134)]);},Game_CommonEvent[_0x494efb(0x319)][_0x494efb(0x48d)]=function(){const _0x2a2a4c=_0x494efb;return VisuMZ[_0x2a2a4c(0x5f3)][_0x2a2a4c(0x408)][_0x2a2a4c(0x381)]['includes'](this['_commonEventId']);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x4f9)]=Game_CommonEvent[_0x494efb(0x319)][_0x494efb(0x153)],Game_CommonEvent[_0x494efb(0x319)][_0x494efb(0x153)]=function(){const _0x4136fd=_0x494efb;if(VisuMZ[_0x4136fd(0x5f3)][_0x4136fd(0x4f9)]['call'](this))return!![];else{const _0x3b7ec3=this[_0x4136fd(0x115)]();return VisuMZ[_0x4136fd(0x5f3)][_0x4136fd(0x408)][_0x4136fd(0x5a8)](this['event']()['CPC'],this[_0x4136fd(0x1f8)],_0x3b7ec3);}},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x123)]=Game_Map[_0x494efb(0x319)]['parallelCommonEvents'],Game_Map[_0x494efb(0x319)][_0x494efb(0x5a1)]=function(){const _0x1564ee=_0x494efb,_0x41120f=VisuMZ[_0x1564ee(0x5f3)]['Game_Map_parallelCommonEvents']['call'](this),_0x5821ab=VisuMZ['EventsMoveCore'][_0x1564ee(0x408)]['_commonEvents'][_0x1564ee(0x4f7)](_0x12c67b=>$dataCommonEvents[_0x12c67b]);return _0x41120f['concat'](_0x5821ab)[_0x1564ee(0x415)]((_0x1b020e,_0x38f34a,_0x4d05fa)=>_0x4d05fa[_0x1564ee(0x430)](_0x1b020e)===_0x38f34a);},Game_CharacterBase[_0x494efb(0x1ee)]=VisuMZ['EventsMoveCore']['Settings'][_0x494efb(0x53e)][_0x494efb(0x2a6)]??![],VisuMZ[_0x494efb(0x5f3)]['Game_CharacterBase_initMembers']=Game_CharacterBase[_0x494efb(0x319)]['initMembers'],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x24f)]=function(){const _0xd5db4c=_0x494efb;VisuMZ[_0xd5db4c(0x5f3)][_0xd5db4c(0x292)][_0xd5db4c(0x1dc)](this),this[_0xd5db4c(0x30d)]();},Game_CharacterBase['prototype'][_0x494efb(0x30d)]=function(){const _0x3b7831=_0x494efb;this[_0x3b7831(0x283)]=0x1,this[_0x3b7831(0x4b4)]=0x1,this[_0x3b7831(0x120)]=![],this[_0x3b7831(0x5bf)](),this[_0x3b7831(0x5fc)](),this[_0x3b7831(0x274)](),this[_0x3b7831(0x1cc)]();},VisuMZ[_0x494efb(0x5f3)]['Game_CharacterBase_opacity']=Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x2cf)],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x2cf)]=function(){const _0x34062d=_0x494efb;let _0x3ab275=VisuMZ[_0x34062d(0x5f3)][_0x34062d(0x15d)][_0x34062d(0x1dc)](this);return _0x3ab275=this[_0x34062d(0x1d6)](_0x3ab275),_0x3ab275;},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x1d6)]=function(_0xb39f5){return _0xb39f5;},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x553)]=function(){const _0xd9564b=_0x494efb;if(this['constructor']===Game_Player&&this['isInVehicle']())return this['vehicle']()['characterName']()['match'](/\[VS8\]/i);else return Imported['VisuMZ_2_DragonbonesUnion']&&this[_0xd9564b(0x4eb)]()?!![]:this['characterName']()[_0xd9564b(0x4f2)](/\[VS8\]/i);},VisuMZ['EventsMoveCore'][_0x494efb(0x166)]=Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x27b)],Game_CharacterBase[_0x494efb(0x319)]['direction']=function(){const _0x46f55c=_0x494efb;if(!$dataMap)return this[_0x46f55c(0x11c)]||0x2;if(this[_0x46f55c(0x2dd)]()&&!this[_0x46f55c(0x4aa)]()&&this[_0x46f55c(0x553)]())return this['directionOnLadderSpriteVS8dir']();else{if(this[_0x46f55c(0x2dd)]()&&!this[_0x46f55c(0x4aa)]())return 0x8;else return this[_0x46f55c(0x237)]()&&this['isSpriteVS8dir']()?this[_0x46f55c(0x14c)]():VisuMZ['EventsMoveCore']['Game_CharacterBase_direction']['call'](this);}},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x39b)]=Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x1ca)],Game_CharacterBase['prototype'][_0x494efb(0x1ca)]=function(_0x33d4c3){const _0x121658=_0x494efb;if(!this['isSpriteVS8dir']())_0x33d4c3=this[_0x121658(0x28b)](_0x33d4c3);VisuMZ[_0x121658(0x5f3)][_0x121658(0x39b)]['call'](this,_0x33d4c3),this[_0x121658(0x566)]();},Game_CharacterBase[_0x494efb(0x319)]['correctFacingDirection']=function(_0x407dca){const _0x557ce9=_0x494efb;if(_0x407dca===0x1)return this[_0x557ce9(0x45c)](this['_x'],this['_y'],0x4)?0x4:0x2;if(_0x407dca===0x3)return this[_0x557ce9(0x45c)](this['_x'],this['_y'],0x6)?0x6:0x2;if(_0x407dca===0x7)return this[_0x557ce9(0x45c)](this['_x'],this['_y'],0x4)?0x4:0x8;if(_0x407dca===0x9)return this[_0x557ce9(0x45c)](this['_x'],this['_y'],0x6)?0x6:0x8;return _0x407dca;},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x1e3)]=function(_0x35c023){const _0x5913d8=_0x494efb;return[0x1,0x3,0x5,0x7,0x9][_0x5913d8(0x568)](_0x35c023);},Game_CharacterBase[_0x494efb(0x319)]['lastMovedDirection']=function(){const _0x5a098f=_0x494efb;return this[_0x5a098f(0x518)]||0x0;},VisuMZ[_0x494efb(0x5f3)]['Game_CharacterBase_moveStraight']=Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x225)],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x225)]=function(_0x144799){const _0x459be3=_0x494efb;this[_0x459be3(0x518)]=_0x144799,VisuMZ[_0x459be3(0x5f3)][_0x459be3(0x44d)][_0x459be3(0x1dc)](this,_0x144799);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x3de)]=function(_0x58d734){const _0xb9c462=_0x494efb;if(!this[_0xb9c462(0x1e3)](_0x58d734))return this['moveStraight'](_0x58d734);let _0x2f401f=0x0,_0x3b6443=0x0;switch(_0x58d734){case 0x1:_0x2f401f=0x4,_0x3b6443=0x2;break;case 0x3:_0x2f401f=0x6,_0x3b6443=0x2;break;case 0x7:_0x2f401f=0x4,_0x3b6443=0x8;break;case 0x9:_0x2f401f=0x6,_0x3b6443=0x8;break;}if(VisuMZ[_0xb9c462(0x5f3)][_0xb9c462(0x18c)][_0xb9c462(0x53e)][_0xb9c462(0x4e6)]){if(!this['canPass'](this['_x'],this['_y'],_0x2f401f))return this[_0xb9c462(0x225)](_0x3b6443);if(!this[_0xb9c462(0x45c)](this['_x'],this['_y'],_0x3b6443))return this['moveStraight'](_0x2f401f);if(!this['canPassDiagonally'](this['_x'],this['_y'],_0x2f401f,_0x3b6443)){let _0x362c87=VisuMZ['EventsMoveCore']['Settings'][_0xb9c462(0x53e)][_0xb9c462(0x5ed)]?_0x2f401f:_0x3b6443;return this['moveStraight'](_0x362c87);}}this[_0xb9c462(0x518)]=_0x58d734,this[_0xb9c462(0x1a0)](_0x2f401f,_0x3b6443);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x22f)]=Game_CharacterBase[_0x494efb(0x319)]['realMoveSpeed'],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x270)]=function(){const _0x50fca2=_0x494efb;let _0x5957c2=this[_0x50fca2(0x33c)];return this['isDashing']()&&(_0x5957c2+=this[_0x50fca2(0x42e)]()),this[_0x50fca2(0x42f)](_0x5957c2);},Game_CharacterBase[_0x494efb(0x319)]['dashSpeedModifier']=function(){const _0x439446=_0x494efb,_0x510f77=VisuMZ[_0x439446(0x5f3)]['Settings'][_0x439446(0x53e)];return _0x510f77[_0x439446(0x30b)]!==undefined?_0x510f77[_0x439446(0x30b)]:VisuMZ[_0x439446(0x5f3)][_0x439446(0x22f)]['call'](this)-this[_0x439446(0x33c)];},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x42f)]=function(_0x5d1986){const _0x56317c=_0x494efb,_0x44d844=VisuMZ[_0x56317c(0x5f3)][_0x56317c(0x18c)][_0x56317c(0x53e)];if(!_0x44d844['SlowerSpeed'])return _0x5d1986;return[0x1,0x3,0x7,0x9][_0x56317c(0x568)](this[_0x56317c(0x518)])&&(_0x5d1986*=_0x44d844['DiagonalSpeedMultiplier']||0.01),_0x5d1986;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x2e1)]=Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x5b7)],Game_CharacterBase[_0x494efb(0x319)]['isDashing']=function(){const _0x16aa6c=_0x494efb;if(!Game_CharacterBase['ALLOW_LADDER_DASH']&&this['isOnLadder']())return![];if(this[_0x16aa6c(0x2a8)])return!![];return VisuMZ[_0x16aa6c(0x5f3)][_0x16aa6c(0x2e1)][_0x16aa6c(0x1dc)](this);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x231)]=function(){const _0x3a1e6c=_0x494efb;return this[_0x3a1e6c(0x5b7)]()&&this['_stopCount']===0x0;},VisuMZ['EventsMoveCore'][_0x494efb(0x592)]=Game_CharacterBase[_0x494efb(0x319)]['pattern'],Game_CharacterBase['prototype']['pattern']=function(){const _0x2a884e=_0x494efb;return this[_0x2a884e(0x237)]()?this['getPosingCharacterPattern']():VisuMZ['EventsMoveCore'][_0x2a884e(0x592)]['call'](this);},VisuMZ[_0x494efb(0x5f3)]['Game_CharacterBase_increaseSteps']=Game_CharacterBase[_0x494efb(0x319)]['increaseSteps'],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x152)]=function(){const _0x2dcdb0=_0x494efb;VisuMZ[_0x2dcdb0(0x5f3)][_0x2dcdb0(0x186)][_0x2dcdb0(0x1dc)](this),this[_0x2dcdb0(0x5bf)]();},VisuMZ['EventsMoveCore']['Game_CharacterBase_characterIndex']=Game_CharacterBase['prototype'][_0x494efb(0x453)],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x453)]=function(){const _0x280741=_0x494efb;if(this[_0x280741(0x553)]())return this[_0x280741(0x4a1)]();return VisuMZ[_0x280741(0x5f3)][_0x280741(0x394)][_0x280741(0x1dc)](this);},Game_CharacterBase[_0x494efb(0x319)]['characterIndexVS8']=function(){const _0x2022b2=_0x494efb,_0x58fb80=this[_0x2022b2(0x27b)]();if(this[_0x2022b2(0x4aa)]()){if([0x2,0x4,0x6,0x8][_0x2022b2(0x568)](_0x58fb80))return 0x4;if([0x1,0x3,0x7,0x9][_0x2022b2(0x568)](_0x58fb80))return 0x5;}else{if(this[_0x2022b2(0x2dd)]())return 0x6;else{if(this[_0x2022b2(0x237)]())return this['getPosingCharacterIndex']();else{if(this[_0x2022b2(0x4ef)]){if([0x2,0x4,0x6,0x8][_0x2022b2(0x568)](_0x58fb80))return 0x4;if([0x1,0x3,0x7,0x9][_0x2022b2(0x568)](_0x58fb80))return 0x5;}else{if(this[_0x2022b2(0x2b5)]()&&this[_0x2022b2(0x148)]()){if([0x2,0x4,0x6,0x8][_0x2022b2(0x568)](_0x58fb80))return 0x4;if([0x1,0x3,0x7,0x9][_0x2022b2(0x568)](_0x58fb80))return 0x5;}else{if(this[_0x2022b2(0x231)]()){if([0x2,0x4,0x6,0x8][_0x2022b2(0x568)](_0x58fb80))return 0x2;if([0x1,0x3,0x7,0x9][_0x2022b2(0x568)](_0x58fb80))return 0x3;}else{if([0x2,0x4,0x6,0x8][_0x2022b2(0x568)](_0x58fb80))return 0x0;if([0x1,0x3,0x7,0x9][_0x2022b2(0x568)](_0x58fb80))return 0x1;}}}}}}},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x148)]=function(){const _0x6ba9c8=_0x494efb;return VisuMZ[_0x6ba9c8(0x5f3)][_0x6ba9c8(0x18c)][_0x6ba9c8(0x4cf)][_0x6ba9c8(0x256)];},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x5d5)]=function(){const _0x1ef4ad=_0x494efb;return this[_0x1ef4ad(0x2dd)]()&&this['terrainTag']()===VisuMZ[_0x1ef4ad(0x5f3)]['Settings'][_0x1ef4ad(0x272)]['Rope'];},Game_CharacterBase[_0x494efb(0x319)]['directionOnLadderSpriteVS8dir']=function(){return this['isOnRope']()?0x4:0x2;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x569)]=Game_CharacterBase[_0x494efb(0x319)]['update'],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x38c)]=function(){const _0x4d8c3b=_0x494efb;this['updateScaleBase'](),VisuMZ[_0x4d8c3b(0x5f3)]['Game_CharacterBase_update']['call'](this),this[_0x4d8c3b(0x4cb)]();},Game_CharacterBase['prototype'][_0x494efb(0x3b4)]=function(){const _0x1e5014=_0x494efb;this[_0x1e5014(0x5b8)]=this[_0x1e5014(0x283)]??0x1,this['_scaleY']=this[_0x1e5014(0x4b4)]??0x1;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x34d)]=Game_CharacterBase[_0x494efb(0x319)]['bushDepth'],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x2d9)]=function(){const _0x502a6b=_0x494efb;let _0x57a11d=VisuMZ[_0x502a6b(0x5f3)][_0x502a6b(0x34d)][_0x502a6b(0x1dc)](this);return this['_scaleY']!==undefined&&(_0x57a11d/=Math[_0x502a6b(0x214)](this[_0x502a6b(0x5b5)],0.00001)),Math[_0x502a6b(0x3f1)](_0x57a11d);},Game_CharacterBase['prototype'][_0x494efb(0x4cb)]=function(){const _0x38f492=_0x494efb;this['_poseDuration']=this[_0x38f492(0x46b)]||0x0;if(this['_poseDuration']>0x0){this[_0x38f492(0x46b)]--;if(this[_0x38f492(0x46b)]<=0x0&&this[_0x38f492(0x2fb)]!==_0x38f492(0x4d3))this[_0x38f492(0x5bf)]();}},VisuMZ['EventsMoveCore'][_0x494efb(0x424)]=Game_CharacterBase[_0x494efb(0x319)]['moveDiagonally'],Game_CharacterBase['prototype'][_0x494efb(0x1a0)]=function(_0x5eee25,_0x116cc2){const _0x322f70=_0x494efb;VisuMZ[_0x322f70(0x5f3)][_0x322f70(0x424)][_0x322f70(0x1dc)](this,_0x5eee25,_0x116cc2);if(this['isSpriteVS8dir']())this[_0x322f70(0x4c6)](_0x5eee25,_0x116cc2);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x4c6)]=function(_0x20af91,_0x49770f){const _0x143e89=_0x494efb;if(_0x20af91===0x4&&_0x49770f===0x2)this[_0x143e89(0x1ca)](0x1);if(_0x20af91===0x6&&_0x49770f===0x2)this[_0x143e89(0x1ca)](0x3);if(_0x20af91===0x4&&_0x49770f===0x8)this['setDirection'](0x7);if(_0x20af91===0x6&&_0x49770f===0x8)this[_0x143e89(0x1ca)](0x9);},VisuMZ['EventsMoveCore']['Game_CharacterBase_hasStepAnime']=Game_CharacterBase[_0x494efb(0x319)]['hasStepAnime'],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x4c8)]=function(){const _0x2ee489=_0x494efb;if(this['isPosing']()&&this[_0x2ee489(0x557)]()===_0x2ee489(0x4d3))return!![];return VisuMZ[_0x2ee489(0x5f3)][_0x2ee489(0x3e9)][_0x2ee489(0x1dc)](this);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x379)]=function(_0x8beafc,_0x251239){const _0x23329b=_0x494efb;if(_0x8beafc[_0x23329b(0x4f2)](/Z/i))_0x8beafc=_0x23329b(0x4d3);if(_0x8beafc[_0x23329b(0x4f2)](/SLEEP/i))_0x8beafc=_0x23329b(0x4d3);this['isSpriteVS8dir']()&&(this[_0x23329b(0x2fb)]=_0x8beafc[_0x23329b(0x30c)]()['trim'](),this[_0x23329b(0x46b)]=_0x251239||Infinity);},Game_CharacterBase['prototype'][_0x494efb(0x557)]=function(){const _0x4a476e=_0x494efb;return this['isSpriteVS8dir']()?(this[_0x4a476e(0x2fb)]||'')['toUpperCase']()[_0x4a476e(0x3c4)]():''[_0x4a476e(0x30c)]()[_0x4a476e(0x3c4)]();},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x5cd)]=function(_0x8de4ae,_0x2f307c){const _0x3b7c45=_0x494efb;if(this['isSpriteVS8dir']()){const _0x4211c9=['',_0x3b7c45(0x3df),_0x3b7c45(0x406),_0x3b7c45(0x265),'HEART',_0x3b7c45(0x21c),_0x3b7c45(0x435),_0x3b7c45(0x565),_0x3b7c45(0x20c),_0x3b7c45(0x40c),_0x3b7c45(0x4d3),'','','','',''][_0x8de4ae];this[_0x3b7c45(0x379)](_0x4211c9,_0x2f307c);}},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x5bf)]=function(){const _0x314dda=_0x494efb;this[_0x314dda(0x2fb)]='',this[_0x314dda(0x46b)]=0x0;},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x237)]=function(){const _0x4df93b=_0x494efb;return this[_0x4df93b(0x553)]()&&!!this[_0x4df93b(0x2fb)];},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x307)]=function(){const _0x2837dd=_0x494efb,_0x3c7e3b=this[_0x2837dd(0x2fb)][_0x2837dd(0x30c)]();switch(this[_0x2837dd(0x2fb)][_0x2837dd(0x30c)]()[_0x2837dd(0x3c4)]()){case _0x2837dd(0x386):case _0x2837dd(0x40b):case _0x2837dd(0x2a2):case _0x2837dd(0x149):case _0x2837dd(0x59e):case _0x2837dd(0x20b):return 0x6;break;default:return 0x7;break;}},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x14c)]=function(){const _0x361f06=_0x494efb;switch(this[_0x361f06(0x2fb)][_0x361f06(0x30c)]()){case _0x361f06(0x3df):case'QUESTION':case _0x361f06(0x265):case'!':case'?':return 0x2;break;case'HEART':case _0x361f06(0x21c):case _0x361f06(0x435):return 0x4;break;case'ITEM':case'HMPH':case _0x361f06(0x2a2):case _0x361f06(0x565):case _0x361f06(0x20c):case _0x361f06(0x40c):return 0x6;break;case _0x361f06(0x149):case _0x361f06(0x59e):case _0x361f06(0x20b):case'ZZZ':case _0x361f06(0x457):return 0x8;break;default:return VisuMZ[_0x361f06(0x5f3)][_0x361f06(0x39b)][_0x361f06(0x1dc)](this);break;}},Game_CharacterBase[_0x494efb(0x319)]['getPosingCharacterPattern']=function(){const _0x4bc2e0=_0x494efb;switch(this[_0x4bc2e0(0x2fb)][_0x4bc2e0(0x30c)]()){case _0x4bc2e0(0x386):case _0x4bc2e0(0x149):case _0x4bc2e0(0x3df):case'!':case _0x4bc2e0(0x3dc):case _0x4bc2e0(0x565):return 0x0;break;case _0x4bc2e0(0x40b):case _0x4bc2e0(0x59e):case _0x4bc2e0(0x406):case'?':case'ANGER':case _0x4bc2e0(0x20c):return 0x1;break;case'VICTORY':case _0x4bc2e0(0x20b):case _0x4bc2e0(0x265):case _0x4bc2e0(0x435):case _0x4bc2e0(0x40c):return 0x2;break;default:return VisuMZ[_0x4bc2e0(0x5f3)]['Game_CharacterBase_pattern'][_0x4bc2e0(0x1dc)](this);break;}},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x5d4)]=function(){this['_forceCarrying']=!![];},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x16e)]=function(){const _0x2dd72f=_0x494efb;this[_0x2dd72f(0x4ef)]=![];},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x448)]=function(){const _0x1a2aa8=_0x494efb;this[_0x1a2aa8(0x2a8)]=!![];},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x5fc)]=function(){const _0x360a9a=_0x494efb;this[_0x360a9a(0x2a8)]=![];},Game_CharacterBase[_0x494efb(0x319)]['isShadowVisible']=function(){const _0x199f34=_0x494efb;if(this['isTile']())return![];if(this[_0x199f34(0x5dc)])return![];if(this['_characterName']==='')return![];if(this['constructor']===Game_Vehicle)return![];if(this[_0x199f34(0x5bb)]())return![];if(this[_0x199f34(0x137)])return![];return!![];},Game_Follower[_0x494efb(0x319)][_0x494efb(0x3b8)]=function(){const _0x860fd7=_0x494efb;if($gamePlayer[_0x860fd7(0x251)])return![];return Game_CharacterBase[_0x860fd7(0x319)][_0x860fd7(0x3b8)]['call'](this);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x58c)]=function(){const _0x2d3ecb=_0x494efb;if(this[_0x2d3ecb(0x2dd)]())return!![];if(this[_0x2d3ecb(0x4bd)]===Game_Player&&this['isInVehicle']())return!![];return![];},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x591)]=function(){const _0x5e246c=_0x494efb;return VisuMZ['EventsMoveCore']['Settings'][_0x5e246c(0x53e)][_0x5e246c(0x383)];},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x41a)]=function(){const _0x955dee=_0x494efb;return this[_0x955dee(0x18d)]();},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x57e)]=function(){const _0x1dead8=_0x494efb,_0x2f6100=$gameMap['tileHeight']();return Math[_0x1dead8(0x3f1)](this[_0x1dead8(0x23f)]()*_0x2f6100+_0x2f6100);},Game_CharacterBase[_0x494efb(0x5bd)]=0x64,Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x5ee)]=function(_0x2cd19b,_0x376c4f){const _0xd10e4d=_0x494efb;if(TouchInput[_0xd10e4d(0x329)]())return![];if(!$gameMap[_0xd10e4d(0x151)]())return![];if($gameMap[_0xd10e4d(0x421)](_0x2cd19b,_0x376c4f)[_0xd10e4d(0x2df)]>0x0)return![];if(!$gameMap[_0xd10e4d(0x3ed)](_0x2cd19b,_0x376c4f))return![];const _0xda92ac=$gameMap['_events'][_0xd10e4d(0x2df)];if(_0xda92ac>=Game_CharacterBase[_0xd10e4d(0x5bd)])return![];return!![];},Game_Character[_0x494efb(0x319)]['findDiagonalDirectionTo']=function(_0x240f21,_0x13e3af){const _0x335a91=_0x494efb;let _0x284a00=this[_0x335a91(0x229)](_0x240f21,_0x13e3af);if(!this[_0x335a91(0x5ee)](_0x240f21,_0x13e3af))return _0x284a00;if(this[_0x335a91(0x22a)](_0x240f21,_0x13e3af))return _0x284a00;const _0x5e275a=_0x284a00;if(_0x284a00===0x2){if(_0x240f21>this['x']&&this[_0x335a91(0x45c)](this['x'],this['y'],0x6))_0x284a00=0x3;if(_0x240f21<this['x']&&this[_0x335a91(0x45c)](this['x'],this['y'],0x4))_0x284a00=0x1;}else{if(_0x284a00===0x4){if(_0x13e3af>this['y']&&this[_0x335a91(0x45c)](this['x'],this['y'],0x4))_0x284a00=0x1;if(_0x13e3af<this['y']&&this[_0x335a91(0x45c)](this['x'],this['y'],0x6))_0x284a00=0x7;}else{if(_0x284a00===0x6){if(_0x13e3af>this['y']&&this[_0x335a91(0x45c)](this['x'],this['y'],0x4))_0x284a00=0x3;if(_0x13e3af<this['y']&&this[_0x335a91(0x45c)](this['x'],this['y'],0x6))_0x284a00=0x9;}else{if(_0x284a00===0x8){if(_0x240f21>this['x']&&this['canPass'](this['x'],this['y'],0x6))_0x284a00=0x9;if(_0x240f21<this['x']&&this[_0x335a91(0x45c)](this['x'],this['y'],0x4))_0x284a00=0x7;}}}}if(!this[_0x335a91(0x45c)](this['x'],this['y'],_0x284a00))return _0x5e275a;const _0x2a0d5f=$gameMap[_0x335a91(0x412)](this['x'],_0x284a00),_0x26f704=$gameMap[_0x335a91(0x3d2)](this['y'],_0x284a00);if(this[_0x335a91(0x22a)](_0x2a0d5f,_0x26f704))_0x284a00=_0x5e275a;return _0x284a00;},VisuMZ['EventsMoveCore'][_0x494efb(0x3bd)]=Game_CharacterBase['prototype'][_0x494efb(0x45c)],Game_CharacterBase[_0x494efb(0x319)]['canPass']=function(_0xec8580,_0x144f69,_0x42cfde){const _0x53e9c8=_0x494efb;return this[_0x53e9c8(0x4c3)]==='airship'?this[_0x53e9c8(0x358)]()[_0x53e9c8(0x128)](_0xec8580,_0x144f69,_0x42cfde):VisuMZ[_0x53e9c8(0x5f3)][_0x53e9c8(0x3bd)]['call'](this,_0xec8580,_0x144f69,_0x42cfde);},Game_CharacterBase['prototype']['clearSpriteOffsets']=function(){const _0x93c0ec=_0x494efb;this[_0x93c0ec(0x60b)]=0x0,this[_0x93c0ec(0x393)]=0x0;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x407)]=Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x18d)],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x18d)]=function(){const _0x5e5633=_0x494efb;return VisuMZ['EventsMoveCore'][_0x5e5633(0x407)][_0x5e5633(0x1dc)](this)+(this[_0x5e5633(0x60b)]||0x0);},VisuMZ['EventsMoveCore'][_0x494efb(0x5e0)]=Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x2c4)],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x2c4)]=function(){const _0x461990=_0x494efb;return VisuMZ[_0x461990(0x5f3)][_0x461990(0x5e0)]['call'](this)+(this[_0x461990(0x393)]||0x0);},Game_CharacterBase[_0x494efb(0x472)]=VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x18c)][_0x494efb(0x53e)][_0x494efb(0x21d)]??-0x6,Game_CharacterBase['prototype'][_0x494efb(0x1f0)]=function(){const _0x231008=_0x494efb;let _0x36dc0c=this[_0x231008(0x5b6)]()?0x0:-Game_CharacterBase[_0x231008(0x472)];return this[_0x231008(0x5b5)]&&(_0x36dc0c*=this[_0x231008(0x5b5)]),Math[_0x231008(0x433)](_0x36dc0c);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x1cc)]=function(){const _0x330e0c=_0x494efb;this[_0x330e0c(0x48f)]='';},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x262)]=Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x2f7)],Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x2f7)]=function(){const _0x200a68=_0x494efb;if(this[_0x200a68(0x120)])return;if(this[_0x200a68(0x466)]())return;VisuMZ[_0x200a68(0x5f3)][_0x200a68(0x262)][_0x200a68(0x1dc)](this);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x466)]=function(){const _0x88b0e0=_0x494efb;if(!this[_0x88b0e0(0x4c8)]()&&this['_stopCount']>0x0)return![];switch(String(this[_0x88b0e0(0x48f)])[_0x88b0e0(0x30c)]()[_0x88b0e0(0x3c4)]()){case _0x88b0e0(0x35b):this[_0x88b0e0(0x559)]+=0x1;if(this['_pattern']>0x2)this[_0x88b0e0(0x47d)](0x0);break;case _0x88b0e0(0x55f):this[_0x88b0e0(0x559)]-=0x1;if(this[_0x88b0e0(0x559)]<0x0)this[_0x88b0e0(0x47d)](0x2);break;case _0x88b0e0(0x483):case _0x88b0e0(0x5a2):this[_0x88b0e0(0x1d3)]();break;case _0x88b0e0(0x29f):case _0x88b0e0(0x30a):case _0x88b0e0(0x41f):case'SPIN\x20ACW':this[_0x88b0e0(0x350)]();break;default:return![];}return!![];},Game_CharacterBase['prototype'][_0x494efb(0x524)]=function(){const _0x12f422=_0x494efb;return $gameSystem[_0x12f422(0x524)](this);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x2b5)]=function(){const _0x1f99a9=_0x494efb,_0x197162=this[_0x1f99a9(0x524)]();if(!_0x197162)return![];return _0x197162[_0x1f99a9(0x298)]>0x0;},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x451)]=function(){const _0x1b4313=_0x494efb,_0x25ceb3=this[_0x1b4313(0x27b)]();return $gameMap[_0x1b4313(0x412)](this['x'],_0x25ceb3);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x1bd)]=function(){const _0x14d602=this['direction']();return $gameMap['roundYWithDirection'](this['y'],_0x14d602);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x15a)]=function(){const _0x48c953=_0x494efb,_0xef5145=this[_0x48c953(0x3ba)](this[_0x48c953(0x27b)]());return $gameMap[_0x48c953(0x412)](this['x'],_0xef5145);},Game_CharacterBase[_0x494efb(0x319)]['backY']=function(){const _0x375cb5=_0x494efb,_0x315a03=this[_0x375cb5(0x3ba)](this[_0x375cb5(0x27b)]());return $gameMap['roundYWithDirection'](this['y'],_0x315a03);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x315)]=function(){const _0x233491=_0x494efb,_0x3670dc=[0x0,0x3,0x6,0x9,0x2,0x5,0x8,0x1,0x4,0x7][this[_0x233491(0x27b)]()];return $gameMap[_0x233491(0x412)](this['x'],_0x3670dc);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x28c)]=function(){const _0x2fd065=_0x494efb,_0x596263=[0x0,0x3,0x6,0x9,0x2,0x5,0x8,0x1,0x4,0x7][this[_0x2fd065(0x27b)]()];return $gameMap[_0x2fd065(0x3d2)](this['y'],_0x596263);},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x377)]=function(){const _0x59ca27=[0x0,0x7,0x4,0x1,0x8,0x5,0x2,0x9,0x6,0x3][this['direction']()];return $gameMap['roundXWithDirection'](this['x'],_0x59ca27);},Game_CharacterBase[_0x494efb(0x319)]['cwY']=function(){const _0x2969c4=_0x494efb,_0x4054a5=[0x0,0x7,0x4,0x1,0x8,0x5,0x2,0x9,0x6,0x3][this[_0x2969c4(0x27b)]()];return $gameMap[_0x2969c4(0x3d2)](this['y'],_0x4054a5);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x3ad)]=Game_Character[_0x494efb(0x319)][_0x494efb(0x4ff)],Game_Character[_0x494efb(0x319)]['setMoveRoute']=function(_0x166bf8){const _0x4bc6ac=_0x494efb;route=JsonEx['makeDeepCopy'](_0x166bf8),VisuMZ[_0x4bc6ac(0x5f3)][_0x4bc6ac(0x3ad)][_0x4bc6ac(0x1dc)](this,route);},VisuMZ[_0x494efb(0x5f3)]['Game_Character_forceMoveRoute']=Game_Character[_0x494efb(0x319)][_0x494efb(0x198)],Game_Character[_0x494efb(0x319)][_0x494efb(0x198)]=function(_0x1dc20b){const _0x1c39f4=_0x494efb;route=JsonEx[_0x1c39f4(0x252)](_0x1dc20b),VisuMZ[_0x1c39f4(0x5f3)]['Game_Character_forceMoveRoute'][_0x1c39f4(0x1dc)](this,route);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x5d2)]=Game_Character[_0x494efb(0x319)]['processMoveCommand'],Game_Character['prototype'][_0x494efb(0x238)]=function(_0x1a015d){const _0x4cc4db=_0x494efb,_0x3a9b7b=Game_Character,_0x30509f=_0x1a015d['parameters'];if(_0x1a015d[_0x4cc4db(0x4e0)]===_0x3a9b7b[_0x4cc4db(0x189)]){let _0x2cd385=_0x1a015d[_0x4cc4db(0x3d3)][0x0];_0x2cd385=this[_0x4cc4db(0x419)](_0x2cd385),_0x2cd385=this['convertSelfVariableValuesInScriptCall'](_0x2cd385),this[_0x4cc4db(0x4b1)](_0x1a015d,_0x2cd385);}else VisuMZ[_0x4cc4db(0x5f3)][_0x4cc4db(0x5d2)]['call'](this,_0x1a015d);},Game_Character['prototype']['convertVariableValuesInScriptCall']=function(_0x264d11){const _0x35458e=_0x494efb,_0x2a2c7d=/\$gameVariables\.value\((\d+)\)/gi,_0x35b6dc=/\\V\[(\d+)\]/gi;while(_0x264d11[_0x35458e(0x4f2)](_0x2a2c7d)){_0x264d11=_0x264d11[_0x35458e(0x1da)](_0x2a2c7d,(_0x1dc849,_0x346255)=>$gameVariables[_0x35458e(0x374)](parseInt(_0x346255)));}while(_0x264d11[_0x35458e(0x4f2)](_0x35b6dc)){_0x264d11=_0x264d11[_0x35458e(0x1da)](_0x35b6dc,(_0x102095,_0x37a30a)=>$gameVariables[_0x35458e(0x374)](parseInt(_0x37a30a)));}return _0x264d11;},Game_Character[_0x494efb(0x319)]['convertSelfVariableValuesInScriptCall']=function(_0x20a5af){const _0x13d9b2=_0x494efb,_0x17dc6d=/\\SELFVAR\[(\d+)\]/gi;while(_0x20a5af[_0x13d9b2(0x4f2)](_0x17dc6d)){_0x20a5af=_0x20a5af[_0x13d9b2(0x1da)](_0x17dc6d,(_0x28fb36,_0x597a6c)=>getSelfVariableValue(this[_0x13d9b2(0x17e)],this[_0x13d9b2(0x3ea)],parseInt(_0x597a6c)));}return _0x20a5af;},Game_Character['prototype'][_0x494efb(0x4b1)]=function(_0x4bd7c7,_0x4ec097){const _0x156ee1=_0x494efb;if(_0x4ec097[_0x156ee1(0x4f2)](/ANIMATION:[ ](\d+)/i))return this[_0x156ee1(0x607)](Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/BALLOON:[ ](.*)/i))return this[_0x156ee1(0x515)](String(RegExp['$1']));if(_0x4ec097['match'](/FADE IN:[ ](\d+)/i))return this[_0x156ee1(0x2f1)](Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/FADE OUT:[ ](\d+)/i))return this[_0x156ee1(0x216)](Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/FORCE (?:CARRY|CARRYING|HOLD|HOLDING):[ ](?:TRUE|ON)/i))return this[_0x156ee1(0x5d4)]();if(_0x4ec097[_0x156ee1(0x4f2)](/FORCE (?:CARRY|CARRYING|HOLD|HOLDING):[ ](?:FALSE|OFF)/i))return this[_0x156ee1(0x16e)]();if(_0x4ec097['match'](/FORCE (?:DASH|DASHING|RUN|RUNNING):[ ](?:TRUE|ON)/i))return this[_0x156ee1(0x448)]();if(_0x4ec097[_0x156ee1(0x4f2)](/FORCE (?:DASH|DASHING|RUN|RUNNING):[ ](?:FALSE|OFF)/i))return this['clearDashing']();if(_0x4ec097['match'](/HUG:[ ]LEFT/i))return this['processMoveRouteHugWall'](_0x156ee1(0x258));if(_0x4ec097[_0x156ee1(0x4f2)](/HUG:[ ]RIGHT/i))return this[_0x156ee1(0x391)](_0x156ee1(0x490));if(_0x4ec097[_0x156ee1(0x4f2)](/INDEX:[ ](\d+)/i))return this[_0x156ee1(0x1a9)](Number(RegExp['$1']));if(_0x4ec097['match'](/INDEX:[ ]([\+\-]\d+)/i)){const _0x1bf5a1=this[_0x156ee1(0x34e)]+Number(RegExp['$1']);return this[_0x156ee1(0x1a9)](_0x1bf5a1);}if(_0x4ec097['match'](/JUMP FORWARD:[ ](\d+)/i))return this[_0x156ee1(0x217)](Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/JUMP TO:\s*(\d+)\s*[, ]\s*(\d+)/i))return this['processMoveRouteJumpTo'](Number(RegExp['$1']),Number(RegExp['$2']));if(_0x4ec097[_0x156ee1(0x4f2)](/JUMP TO EVENT:[ ](\d+)/i)){const _0x25ce3d=$gameMap['event'](Number(RegExp['$1']));return this[_0x156ee1(0x311)](_0x25ce3d);}if(_0x4ec097[_0x156ee1(0x4f2)](/JUMP TO PLAYER/i))return this[_0x156ee1(0x311)]($gamePlayer);if(_0x4ec097[_0x156ee1(0x4f2)](/JUMP TO HOME/i)&&this[_0x156ee1(0x1f9)]){const _0x56ed2d=this['_randomHomeX'],_0x3061f4=this['_randomHomeY'];return this[_0x156ee1(0x1ab)](_0x56ed2d,_0x3061f4);}if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE[ ](.*)[ ]UNTIL STOP/i)){const _0x518ec1=String(RegExp['$1']),_0x311e43=this[_0x156ee1(0x5ec)](_0x4ec097);return this[_0x156ee1(0x3cc)](_0x518ec1,_0x311e43);}if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE TO:\s*(\d+)\s*[, ]\s*(\d+)/i)){const _0x491d2b=Number(RegExp['$1']),_0x33b31d=Number(RegExp['$2']),_0x19cc9d=this[_0x156ee1(0x5ec)](_0x4ec097);return this['processMoveRouteMoveTo'](_0x491d2b,_0x33b31d,_0x19cc9d);}if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE TO EVENT:[ ](\d+)/i)){const _0x531fcb=$gameMap['event'](Number(RegExp['$1'])),_0x2bf9bc=this[_0x156ee1(0x5ec)](_0x4ec097);return this[_0x156ee1(0x41d)](_0x531fcb,_0x2bf9bc);}if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE TO PLAYER/i)){const _0x1380f8=this[_0x156ee1(0x5ec)](_0x4ec097);return this[_0x156ee1(0x41d)]($gamePlayer,_0x1380f8);}if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE TO HOME/i)&&this[_0x156ee1(0x1f9)]){const _0x29b4cf=this[_0x156ee1(0x159)],_0x2f6261=this[_0x156ee1(0x5a3)],_0x1b30d5=this['checkCollisionKeywords'](_0x4ec097);return this['processMoveRouteMoveTo'](_0x29b4cf,_0x2f6261,_0x1b30d5);}if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE LOWER LEFT:[ ](\d+)/i))return this[_0x156ee1(0x449)](0x1,Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE DOWN:[ ](\d+)/i))return this[_0x156ee1(0x449)](0x2,Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE LOWER RIGHT:[ ](\d+)/i))return this[_0x156ee1(0x449)](0x3,Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE LEFT:[ ](\d+)/i))return this[_0x156ee1(0x449)](0x4,Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE RIGHT:[ ](\d+)/i))return this[_0x156ee1(0x449)](0x6,Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE UPPER LEFT:[ ](\d+)/i))return this['processMoveRouteMoveRepeat'](0x7,Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE UP:[ ](\d+)/i))return this[_0x156ee1(0x449)](0x8,Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/MOVE UPPER RIGHT:[ ](\d+)/i))return this[_0x156ee1(0x449)](0x9,Number(RegExp['$1']));if(_0x4ec097[_0x156ee1(0x4f2)](/OPACITY:[ ](\d+)([%％])/i)){const _0x3b7c23=Math[_0x156ee1(0x433)](Number(RegExp['$1'])/0x64*0xff);return this[_0x156ee1(0x337)](_0x3b7c23[_0x156ee1(0x437)](0x0,0xff));}if(_0x4ec097[_0x156ee1(0x4f2)](/OPACITY:[ ]([\+\-]\d+)([%％])/i)){const _0xd7d7=this[_0x156ee1(0x2fe)]+Math[_0x156ee1(0x433)](Number(RegExp['$1'])/0x64*0xff);return this[_0x156ee1(0x337)](_0xd7d7[_0x156ee1(0x437)](0x0,0xff));}if(_0x4ec097[_0x156ee1(0x4f2)](/OPACITY:[ ]([\+\-]\d+)/i)){const _0x582768=this[_0x156ee1(0x2fe)]+Number(RegExp['$1']);return this[_0x156ee1(0x337)](_0x582768['clamp'](0x0,0xff));}if(_0x4ec097[_0x156ee1(0x4f2)](/PATTERN LOCK:[ ](\d+)/i))return this[_0x156ee1(0x1d9)](Number(RegExp['$1']));if(_0x4ec097['match'](/PATTERN UNLOCK/i))return this[_0x156ee1(0x120)]=![];if(_0x4ec097['match'](/POSE:[ ](.*)/i)){const _0x430a56=String(RegExp['$1'])[_0x156ee1(0x30c)]()[_0x156ee1(0x3c4)]();return this[_0x156ee1(0x379)](_0x430a56);}if(_0x4ec097['match'](/STEP TOWARD:\s*(\d+)\s*[, ]\s*(\d+)/i)){const _0x2aa9ec=Number(RegExp['$1']),_0x1a4840=Number(RegExp['$2']);return this[_0x156ee1(0x1b7)](_0x2aa9ec,_0x1a4840);}if(_0x4ec097[_0x156ee1(0x4f2)](/STEP TOWARD EVENT:[ ](\d+)/i)){const _0x2aa51a=$gameMap[_0x156ee1(0x115)](Number(RegExp['$1']));return this[_0x156ee1(0x387)](_0x2aa51a);}if(_0x4ec097[_0x156ee1(0x4f2)](/STEP TOWARD PLAYER/i))return this[_0x156ee1(0x387)]($gamePlayer);if(_0x4ec097[_0x156ee1(0x4f2)](/STEP TOWARD HOME/i)&&this['eventId']){const _0x2cb0e0=this[_0x156ee1(0x159)],_0x2e6388=this['_randomHomeY'];return this['processMoveRouteStepTo'](_0x2cb0e0,_0x2e6388);}if(_0x4ec097[_0x156ee1(0x4f2)](/STEP AWAY FROM:\s*(\d+)\s*[, ]\s*(\d+)/i))return this[_0x156ee1(0x5fe)](Number(RegExp['$1']),Number(RegExp['$2']));if(_0x4ec097['match'](/STEP AWAY FROM EVENT:[ ](\d+)/i)){const _0x46ef80=$gameMap['event'](Number(RegExp['$1']));return this[_0x156ee1(0x2f4)](_0x46ef80);}if(_0x4ec097['match'](/STEP AWAY FROM PLAYER/i))return this['moveAwayFromCharacter']($gamePlayer);if(_0x4ec097[_0x156ee1(0x4f2)](/STEP AWAY FROM HOME/i)&&this['eventId']){const _0x2e9a94=this[_0x156ee1(0x159)],_0x145a3f=this['_randomHomeY'];return this[_0x156ee1(0x5fe)](_0x2e9a94,_0x145a3f);}if(_0x4ec097[_0x156ee1(0x4f2)](/TURN TO:\s*(\d+)\s*[, ]\s*(\d+)/i))return this[_0x156ee1(0x303)](Number(RegExp['$1']),Number(RegExp['$2']));if(_0x4ec097[_0x156ee1(0x4f2)](/TURN TO EVENT:[ ](\d+)/i)){const _0x511282=$gameMap[_0x156ee1(0x115)](Number(RegExp['$1']));return this[_0x156ee1(0x368)](_0x511282);}if(_0x4ec097[_0x156ee1(0x4f2)](/TURN TO PLAYER/i))return this[_0x156ee1(0x368)]($gamePlayer);if(_0x4ec097[_0x156ee1(0x4f2)](/TURN TO HOME/i)&&this[_0x156ee1(0x1f9)]){const _0x5bebeb=this[_0x156ee1(0x159)],_0x5b72b1=this[_0x156ee1(0x5a3)];return this[_0x156ee1(0x5bc)](_0x5bebeb,_0x5b72b1);}if(_0x4ec097[_0x156ee1(0x4f2)](/TURN AWAY FROM:\s*(\d+)\s*[, ]\s*(\d+)/i))return this[_0x156ee1(0x305)](Number(RegExp['$1']),Number(RegExp['$2']));if(_0x4ec097[_0x156ee1(0x4f2)](/TURN AWAY FROM EVENT:[ ](\d+)/i)){const _0x1efa5b=$gameMap[_0x156ee1(0x115)](Number(RegExp['$1']));return this['turnAwayFromCharacter'](_0x1efa5b);}if(_0x4ec097[_0x156ee1(0x4f2)](/TURN AWAY FROM PLAYER/i))return this['turnAwayFromCharacter']($gamePlayer);if(_0x4ec097['match'](/TURN AWAY FROM HOME/i)&&this['eventId']){const _0x4b5071=this[_0x156ee1(0x159)],_0x420338=this[_0x156ee1(0x5a3)];return this['turnAwayFromPoint'](_0x4b5071,_0x420338);}if(_0x4ec097[_0x156ee1(0x4f2)](/TURN LOWER LEFT/i))return this['setDirection'](0x1);if(_0x4ec097[_0x156ee1(0x4f2)](/TURN LOWER RIGHT/i))return this[_0x156ee1(0x1ca)](0x3);if(_0x4ec097['match'](/TURN UPPER LEFT/i))return this[_0x156ee1(0x1ca)](0x7);if(_0x4ec097[_0x156ee1(0x4f2)](/TURN UPPER RIGHT/i))return this[_0x156ee1(0x1ca)](0x9);if(_0x4ec097[_0x156ee1(0x4f2)](/Self Switch[ ](.*):[ ](.*)/i))return this['processMoveRouteSelfSwitch'](RegExp['$1'],RegExp['$2']);if(_0x4ec097[_0x156ee1(0x4f2)](/Self Variable[ ](.*):[ ](.*)/i))return this['processMoveRouteSelfVariable'](RegExp['$1'],RegExp['$2']);if(_0x4ec097[_0x156ee1(0x4f2)](/TELEPORT TO:\s*(\d+)\s*[, ]\s*(\d+)/i))return this[_0x156ee1(0x339)](Number(RegExp['$1']),Number(RegExp['$2']));if(_0x4ec097[_0x156ee1(0x4f2)](/TELEPORT TO EVENT:[ ](\d+)/i)){const _0x918c5e=$gameMap['event'](Number(RegExp['$1']));return this[_0x156ee1(0x536)](_0x918c5e);}if(_0x4ec097[_0x156ee1(0x4f2)](/TELEPORT TO PLAYER/i))return this[_0x156ee1(0x536)]($gamePlayer);if(_0x4ec097['match'](/TELEPORT TO HOME/i)&&this['eventId']){const _0x30ecb2=this[_0x156ee1(0x159)],_0x25512b=this['_randomHomeY'];return this[_0x156ee1(0x339)](_0x30ecb2,_0x25512b);}try{VisuMZ[_0x156ee1(0x5f3)][_0x156ee1(0x5d2)][_0x156ee1(0x1dc)](this,_0x4bd7c7);}catch(_0x54bdd3){if($gameTemp[_0x156ee1(0x1e5)]())console[_0x156ee1(0x353)](_0x54bdd3);}},Game_Character[_0x494efb(0x319)][_0x494efb(0x607)]=function(_0x8dafc8){const _0x28e796=_0x494efb;$gameTemp[_0x28e796(0x597)]([this],_0x8dafc8);},Game_Character[_0x494efb(0x319)][_0x494efb(0x515)]=function(_0x234265){const _0x14d6e0=_0x494efb;let _0x115728=0x0;switch(_0x234265['toUpperCase']()[_0x14d6e0(0x3c4)]()){case'!':case _0x14d6e0(0x3df):_0x115728=0x1;break;case'?':case _0x14d6e0(0x406):_0x115728=0x2;break;case _0x14d6e0(0x13d):case _0x14d6e0(0x51f):case'MUSIC\x20NOTE':case _0x14d6e0(0x24a):case _0x14d6e0(0x1ea):_0x115728=0x3;break;case _0x14d6e0(0x3dc):case _0x14d6e0(0x29e):_0x115728=0x4;break;case _0x14d6e0(0x21c):_0x115728=0x5;break;case _0x14d6e0(0x435):_0x115728=0x6;break;case _0x14d6e0(0x565):case _0x14d6e0(0x549):case _0x14d6e0(0x543):_0x115728=0x7;break;case'SILENCE':case _0x14d6e0(0x32c):_0x115728=0x8;break;case _0x14d6e0(0x3b1):case _0x14d6e0(0x3d6):case'LIGHT\x20BULB':case _0x14d6e0(0x11a):case _0x14d6e0(0x39d):_0x115728=0x9;break;case'Z':case'ZZ':case _0x14d6e0(0x4d3):case _0x14d6e0(0x457):_0x115728=0xa;break;case _0x14d6e0(0x18e):_0x115728=0xb;break;case _0x14d6e0(0x5d1):_0x115728=0xc;break;case _0x14d6e0(0x476):_0x115728=0xd;break;case _0x14d6e0(0x2a7):_0x115728=0xe;break;case _0x14d6e0(0x12e):_0x115728=0xf;break;}$gameTemp[_0x14d6e0(0x504)](this,_0x115728);},Game_Character[_0x494efb(0x319)][_0x494efb(0x2f1)]=function(_0x1e75e8){const _0x51c329=_0x494efb;_0x1e75e8+=this[_0x51c329(0x2fe)],this['setOpacity'](_0x1e75e8[_0x51c329(0x437)](0x0,0xff));if(this[_0x51c329(0x2fe)]<0xff)this[_0x51c329(0x38d)]--;},Game_Character[_0x494efb(0x319)][_0x494efb(0x216)]=function(_0x391b23){const _0x36bfd1=_0x494efb;_0x391b23=this[_0x36bfd1(0x2fe)]-_0x391b23,this[_0x36bfd1(0x337)](_0x391b23['clamp'](0x0,0xff));if(this[_0x36bfd1(0x2fe)]>0x0)this[_0x36bfd1(0x38d)]--;},Game_Character['prototype'][_0x494efb(0x391)]=function(_0x10ed34){const _0x558da3=_0x494efb,_0x2ea505=[0x0,0x3,0x6,0x9,0x2,0x0,0x8,0x1,0x4,0x7],_0x8461fb=[0x0,0x7,0x4,0x1,0x8,0x0,0x2,0x9,0x6,0x3],_0x252e02=this[_0x558da3(0x27b)](),_0x56c695=(_0x10ed34===_0x558da3(0x258)?_0x2ea505:_0x8461fb)[_0x252e02],_0x2a189d=(_0x10ed34===_0x558da3(0x258)?_0x8461fb:_0x2ea505)[_0x252e02];if(this[_0x558da3(0x45c)](this['x'],this['y'],_0x56c695))_0x10ed34==='left'?this[_0x558da3(0x350)]():this[_0x558da3(0x1d3)]();else!this['canPass'](this['x'],this['y'],this['direction']())&&(this[_0x558da3(0x45c)](this['x'],this['y'],_0x2a189d)?_0x10ed34===_0x558da3(0x258)?this['turnRight90']():this[_0x558da3(0x350)]():this['turn180']());this[_0x558da3(0x45c)](this['x'],this['y'],this[_0x558da3(0x27b)]())&&this[_0x558da3(0x501)]();},Game_Character['prototype'][_0x494efb(0x1a9)]=function(_0x45cf73){const _0x35ac64=_0x494efb;if(ImageManager[_0x35ac64(0x35a)](this[_0x35ac64(0x26b)]))return;_0x45cf73=_0x45cf73[_0x35ac64(0x437)](0x0,0x7),this[_0x35ac64(0x340)](this[_0x35ac64(0x26b)],_0x45cf73);},Game_Character[_0x494efb(0x319)][_0x494efb(0x217)]=function(_0x2b6059){const _0x5ceb80=_0x494efb;switch(this[_0x5ceb80(0x27b)]()){case 0x1:this[_0x5ceb80(0x155)](-_0x2b6059,_0x2b6059);break;case 0x2:this[_0x5ceb80(0x155)](0x0,_0x2b6059);break;case 0x3:this[_0x5ceb80(0x155)](_0x2b6059,_0x2b6059);break;case 0x4:this[_0x5ceb80(0x155)](-_0x2b6059,0x0);break;case 0x6:this[_0x5ceb80(0x155)](_0x2b6059,0x0);break;case 0x7:this[_0x5ceb80(0x155)](-_0x2b6059,-_0x2b6059);break;case 0x8:this[_0x5ceb80(0x155)](0x0,-_0x2b6059);break;case 0x9:this['jump'](_0x2b6059,-_0x2b6059);break;}},Game_Character[_0x494efb(0x319)]['processMoveRouteJumpTo']=function(_0x3a526c,_0x2ab479){const _0x5394dc=_0x494efb,_0xbe69d9=Math[_0x5394dc(0x433)](_0x3a526c-this['x']),_0x18afe4=Math[_0x5394dc(0x433)](_0x2ab479-this['y']);this[_0x5394dc(0x155)](_0xbe69d9,_0x18afe4);},Game_Character[_0x494efb(0x319)][_0x494efb(0x311)]=function(_0x300eb4){const _0x14cec0=_0x494efb;if(_0x300eb4)this[_0x14cec0(0x1ab)](_0x300eb4['x'],_0x300eb4['y']);},Game_Character[_0x494efb(0x319)]['processMoveRouteStepTo']=function(_0x5b1af4,_0x474dbd,_0x52e929){const _0x168ef2=_0x494efb;let _0x1bb608=0x0;if(_0x52e929)$gameTemp[_0x168ef2(0x4ab)]=!![];$gameMap[_0x168ef2(0x151)]()?_0x1bb608=this['findDiagonalDirectionTo'](_0x5b1af4,_0x474dbd):_0x1bb608=this['findDirectionTo'](_0x5b1af4,_0x474dbd);if(_0x52e929)$gameTemp[_0x168ef2(0x4ab)]=![];this[_0x168ef2(0x3de)](_0x1bb608),this[_0x168ef2(0x4f4)](!![]);},Game_Character[_0x494efb(0x319)][_0x494efb(0x387)]=function(_0x2a8b26){const _0x40e5c8=_0x494efb;if(_0x2a8b26)this[_0x40e5c8(0x1b7)](_0x2a8b26['x'],_0x2a8b26['y']);},Game_Character[_0x494efb(0x319)][_0x494efb(0x545)]=function(_0x1d0cb2,_0x2725ed){const _0x45c25d=_0x494efb,_0x383fe6=this[_0x45c25d(0x1c9)](_0x1d0cb2),_0x2afdea=this[_0x45c25d(0x5e7)](_0x2725ed);},Game_Character['prototype'][_0x494efb(0x5ec)]=function(_0x2fe437){const _0x27cd52=_0x494efb;if(_0x2fe437['match'](/(?:CRASH|COLLIDE|COLLISION|ENCOUNTER|TOUCH)/i))return!![];else return _0x2fe437[_0x27cd52(0x4f2)](/(?:AVOID|EVADE|DODGE)/i)?![]:![];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x2b8)]=Game_Event['prototype'][_0x494efb(0x1b5)],Game_Event[_0x494efb(0x319)]['isCollidedWithPlayerCharacters']=function(_0x538952,_0x97dd48){const _0x171f0e=_0x494efb;if($gameTemp['_moveAllowPlayerCollision'])return![];return VisuMZ[_0x171f0e(0x5f3)][_0x171f0e(0x2b8)][_0x171f0e(0x1dc)](this,_0x538952,_0x97dd48);},Game_Character['prototype'][_0x494efb(0x3cc)]=function(_0x5c03e5,_0x379f04){const _0x270fb9=_0x494efb,_0x414423=['','LOWER\x20LEFT','DOWN','LOWER\x20RIGHT','LEFT','',_0x270fb9(0x5c8),_0x270fb9(0x460),'UP',_0x270fb9(0x60a)],_0x230917=_0x414423[_0x270fb9(0x430)](_0x5c03e5[_0x270fb9(0x30c)]()['trim']());if(_0x230917<=0x0)return;_0x379f04&&($gameTemp[_0x270fb9(0x4ab)]=!![]),this[_0x270fb9(0x45c)](this['x'],this['y'],_0x230917)&&(_0x379f04&&($gameTemp[_0x270fb9(0x4ab)]=![]),this[_0x270fb9(0x3de)](_0x230917),this[_0x270fb9(0x38d)]-=0x1),_0x379f04&&($gameTemp['_moveAllowPlayerCollision']=![]);},VisuMZ['EventsMoveCore'][_0x494efb(0x1e4)]=Game_Event[_0x494efb(0x319)][_0x494efb(0x452)],Game_Event[_0x494efb(0x319)][_0x494efb(0x452)]=function(_0x256794,_0xeafaac){const _0x366c41=_0x494efb;if(VisuMZ[_0x366c41(0x5f3)][_0x366c41(0x1e4)][_0x366c41(0x1dc)](this,_0x256794,_0xeafaac))return!![];if($gameMap[_0x366c41(0x1a6)]())return![];for(let _0x319c44=-this[_0x366c41(0x1d7)][_0x366c41(0x258)];_0x319c44<=this[_0x366c41(0x1d7)][_0x366c41(0x490)];_0x319c44++){for(let _0x5b945f=-this[_0x366c41(0x1d7)]['up'];_0x5b945f<=this[_0x366c41(0x1d7)][_0x366c41(0x4ed)];_0x5b945f++){if(VisuMZ['EventsMoveCore'][_0x366c41(0x1e4)][_0x366c41(0x1dc)](this,_0x256794+_0x319c44,_0xeafaac+_0x5b945f))return!![];}}return![];},Game_Character[_0x494efb(0x319)][_0x494efb(0x2ba)]=function(_0x50a782,_0xce9dd2,_0x36fc6c){const _0x58f0a9=_0x494efb;this[_0x58f0a9(0x1b7)](_0x50a782,_0xce9dd2,_0x36fc6c);if(this['x']!==_0x50a782||this['y']!==_0xce9dd2)this['_moveRouteIndex']--;},Game_Character['prototype'][_0x494efb(0x41d)]=function(_0x526b00,_0x45b54c){const _0x5e379f=_0x494efb;if(_0x526b00&&!_0x526b00[_0x5e379f(0x51a)]){this[_0x5e379f(0x2ba)](_0x526b00['x'],_0x526b00['y'],_0x45b54c);if(_0x526b00[_0x5e379f(0x2fc)]()&&this[_0x5e379f(0x2fc)]()){const _0x2b61f0=$gameMap['distance'](this['x'],this['y'],_0x526b00['x'],_0x526b00['y']);if(_0x2b61f0<=0x1)this[_0x5e379f(0x38d)]++;}}},Game_Character[_0x494efb(0x319)][_0x494efb(0x449)]=function(_0x1cc652,_0x4a483){const _0x1c61b8=_0x494efb;_0x4a483=_0x4a483||0x0;const _0x28c6aa={'code':0x1,'indent':null,'parameters':[]};_0x28c6aa[_0x1c61b8(0x4e0)]=[0x0,0x5,0x1,0x6,0x2,0x0,0x3,0x7,0x4,0x8][_0x1cc652],this[_0x1c61b8(0x36b)][_0x1c61b8(0x3a8)][this[_0x1c61b8(0x38d)]][_0x1c61b8(0x3d3)][0x0]='';while(_0x4a483--){this['_moveRoute'][_0x1c61b8(0x3a8)]['splice'](this[_0x1c61b8(0x38d)]+0x1,0x0,_0x28c6aa);}},Game_Character['prototype'][_0x494efb(0x1d9)]=function(_0x250cd8){const _0x460cae=_0x494efb;this[_0x460cae(0x120)]=!![],this[_0x460cae(0x47d)](_0x250cd8);},Game_Character['prototype'][_0x494efb(0x2c8)]=function(_0x358758,_0x42da3a){const _0x36f596=_0x494efb;if(this===$gamePlayer)return;const _0xfac6a7=[this['_mapId'],this['_eventId'],'A'];_0x358758[_0x36f596(0x4f2)](/\b[ABCD]\b/i)?_0xfac6a7[0x2]=String(_0x358758)[_0x36f596(0x481)](0x0)[_0x36f596(0x30c)]()[_0x36f596(0x3c4)]():_0xfac6a7[0x2]=_0x36f596(0x33e)[_0x36f596(0x4d8)](_0x358758);switch(_0x42da3a[_0x36f596(0x30c)]()[_0x36f596(0x3c4)]()){case'ON':case _0x36f596(0x511):$gameSelfSwitches[_0x36f596(0x1be)](_0xfac6a7,!![]);break;case _0x36f596(0x13a):case'FALSE':$gameSelfSwitches[_0x36f596(0x1be)](_0xfac6a7,![]);break;case'TOGGLE':$gameSelfSwitches[_0x36f596(0x1be)](_0xfac6a7,!$gameSelfSwitches[_0x36f596(0x374)](_0xfac6a7));break;}},Game_Character['prototype'][_0x494efb(0x5f9)]=function(_0x40c410,_0x2c6d37){const _0x3f65a6=_0x494efb;if(this===$gamePlayer)return;const _0x4ac258=[this[_0x3f65a6(0x17e)],this[_0x3f65a6(0x3ea)],_0x3f65a6(0x146)[_0x3f65a6(0x4d8)](_0x40c410)];$gameSelfSwitches[_0x3f65a6(0x1be)](_0x4ac258,Number(_0x2c6d37));},Game_Character['prototype'][_0x494efb(0x339)]=function(_0x268ffa,_0x25f9d7){const _0x11b142=_0x494efb;this[_0x11b142(0x2b0)](_0x268ffa,_0x25f9d7);},Game_Character[_0x494efb(0x319)][_0x494efb(0x536)]=function(_0x3f9954){const _0x290368=_0x494efb;if(_0x3f9954)this[_0x290368(0x339)](_0x3f9954['x'],_0x3f9954['y']);},Game_Character[_0x494efb(0x319)][_0x494efb(0x1d3)]=function(){const _0x2d7c9b=_0x494efb;switch(this[_0x2d7c9b(0x27b)]()){case 0x1:this[_0x2d7c9b(0x1ca)](0x7);break;case 0x2:this[_0x2d7c9b(0x1ca)](0x4);break;case 0x3:this[_0x2d7c9b(0x1ca)](0x1);break;case 0x4:this['setDirection'](0x8);break;case 0x6:this[_0x2d7c9b(0x1ca)](0x2);break;case 0x7:this['setDirection'](0x9);break;case 0x8:this[_0x2d7c9b(0x1ca)](0x6);break;case 0x9:this[_0x2d7c9b(0x1ca)](0x3);break;}},Game_Character[_0x494efb(0x319)][_0x494efb(0x350)]=function(){const _0x2e5fec=_0x494efb;switch(this[_0x2e5fec(0x27b)]()){case 0x1:this[_0x2e5fec(0x1ca)](0x3);break;case 0x2:this[_0x2e5fec(0x1ca)](0x6);break;case 0x3:this[_0x2e5fec(0x1ca)](0x9);break;case 0x4:this['setDirection'](0x2);break;case 0x6:this[_0x2e5fec(0x1ca)](0x8);break;case 0x7:this['setDirection'](0x1);break;case 0x8:this[_0x2e5fec(0x1ca)](0x4);break;case 0x9:this[_0x2e5fec(0x1ca)](0x7);break;}},Game_Character[_0x494efb(0x319)][_0x494efb(0x1c5)]=function(_0x1ae03b,_0x2e95b6,_0x46da98){const _0x50e946=_0x494efb,_0x39b8e2=this[_0x50e946(0x1c9)](_0x1ae03b),_0x316529=this[_0x50e946(0x5e7)](_0x2e95b6);if($gameMap[_0x50e946(0x151)]()){if(_0x46da98||this[_0x50e946(0x553)]()){if(_0x39b8e2>0x0&&_0x316529<0x0)return 0x1;if(_0x39b8e2<0x0&&_0x316529<0x0)return 0x3;if(_0x39b8e2>0x0&&_0x316529>0x0)return 0x7;if(_0x39b8e2<0x0&&_0x316529>0x0)return 0x9;}}if(Math['abs'](_0x39b8e2)>Math[_0x50e946(0x43c)](_0x316529))return _0x39b8e2>0x0?0x4:0x6;else{if(_0x316529!==0x0)return _0x316529>0x0?0x8:0x2;}return 0x0;},Game_Character[_0x494efb(0x319)][_0x494efb(0x3b2)]=function(_0x242461,_0x539115,_0x182f7d){const _0xb2a415=_0x494efb,_0x2dffb7=this[_0xb2a415(0x1c9)](_0x242461),_0x5de9ad=this[_0xb2a415(0x5e7)](_0x539115);if($gameMap[_0xb2a415(0x151)]()){if(_0x182f7d||this[_0xb2a415(0x553)]()){if(_0x2dffb7>0x0&&_0x5de9ad<0x0)return 0x9;if(_0x2dffb7<0x0&&_0x5de9ad<0x0)return 0x7;if(_0x2dffb7>0x0&&_0x5de9ad>0x0)return 0x3;if(_0x2dffb7<0x0&&_0x5de9ad>0x0)return 0x1;}}if(Math[_0xb2a415(0x43c)](_0x2dffb7)>Math[_0xb2a415(0x43c)](_0x5de9ad))return _0x2dffb7>0x0?0x6:0x4;else{if(_0x5de9ad!==0x0)return _0x5de9ad>0x0?0x2:0x8;}return 0x0;},Game_Character[_0x494efb(0x319)][_0x494efb(0x303)]=function(_0x45639e,_0xa0736c){const _0x42f232=_0x494efb,_0x1220f4=this['getDirectionToPoint'](_0x45639e,_0xa0736c,!![]);if(_0x1220f4)this[_0x42f232(0x3de)](_0x1220f4);},Game_Character[_0x494efb(0x319)][_0x494efb(0x5fe)]=function(_0x578303,_0x51e4e0){const _0x5d6eb3=_0x494efb,_0xe36911=this[_0x5d6eb3(0x3b2)](_0x578303,_0x51e4e0,!![]);if(_0xe36911)this[_0x5d6eb3(0x3de)](_0xe36911);},Game_Character[_0x494efb(0x319)]['turnTowardPoint']=function(_0x313fa8,_0x50b416){const _0x276671=_0x494efb,_0x2a965e=this[_0x276671(0x1c5)](_0x313fa8,_0x50b416,![]);if(_0x2a965e)this[_0x276671(0x1ca)](_0x2a965e);},Game_Character[_0x494efb(0x319)][_0x494efb(0x305)]=function(_0x507151,_0x1ea508){const _0x4cf337=_0x494efb,_0x2fa445=this['getDirectionFromPoint'](_0x507151,_0x1ea508,![]);if(_0x2fa445)this[_0x4cf337(0x1ca)](_0x2fa445);},Game_Character[_0x494efb(0x319)]['moveTowardCharacter']=function(_0x3a2f74){const _0x4cb6ce=_0x494efb;if(_0x3a2f74)this[_0x4cb6ce(0x303)](_0x3a2f74['x'],_0x3a2f74['y']);},Game_Character['prototype'][_0x494efb(0x2f4)]=function(_0x4d0e2f){const _0x33613f=_0x494efb;if(_0x4d0e2f)this[_0x33613f(0x5fe)](_0x4d0e2f['x'],_0x4d0e2f['y']);},Game_Character['prototype'][_0x494efb(0x368)]=function(_0x143b7a){const _0x8874b4=_0x494efb;if(_0x143b7a)this[_0x8874b4(0x5bc)](_0x143b7a['x'],_0x143b7a['y']);},Game_Character[_0x494efb(0x319)][_0x494efb(0x3fa)]=function(_0x33a988){const _0x50ff53=_0x494efb;if(_0x33a988)this[_0x50ff53(0x305)](_0x33a988['x'],_0x33a988['y']);},VisuMZ['EventsMoveCore'][_0x494efb(0x602)]=Game_Player[_0x494efb(0x319)][_0x494efb(0x5b7)],Game_Player[_0x494efb(0x319)][_0x494efb(0x5b7)]=function(){const _0xfec7d5=_0x494efb;if(!Game_CharacterBase[_0xfec7d5(0x1ee)]&&this['isOnLadder']())return![];if(this[_0xfec7d5(0x2a8)])return!![];return VisuMZ[_0xfec7d5(0x5f3)][_0xfec7d5(0x602)][_0xfec7d5(0x1dc)](this);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x12f)]=Game_Player['prototype'][_0x494efb(0x17c)],Game_Player['prototype'][_0x494efb(0x17c)]=function(){const _0x1db180=_0x494efb;return $gameMap[_0x1db180(0x151)]()?this[_0x1db180(0x529)]():VisuMZ['EventsMoveCore'][_0x1db180(0x12f)]['call'](this);},Game_Player[_0x494efb(0x319)][_0x494efb(0x529)]=function(){const _0x401dab=_0x494efb;return Input[_0x401dab(0x5eb)];},Game_Player[_0x494efb(0x319)][_0x494efb(0x4ce)]=function(){const _0x42fcde=_0x494efb;if($gameSystem[_0x42fcde(0x3ae)]())return 0x0;if(!this[_0x42fcde(0x5c5)]()&&this[_0x42fcde(0x1f5)]()){let _0x13df89=this[_0x42fcde(0x17c)]();if(_0x13df89>0x0)$gameTemp['clearDestination']();else{if($gameTemp[_0x42fcde(0x42a)]()){const _0x1dacad=$gameTemp[_0x42fcde(0x164)](),_0x1acdc7=$gameTemp['destinationY']();this[_0x42fcde(0x5ee)](_0x1dacad,_0x1acdc7)?_0x13df89=this[_0x42fcde(0x26d)](_0x1dacad,_0x1acdc7):_0x13df89=this[_0x42fcde(0x229)](_0x1dacad,_0x1acdc7);}}_0x13df89>0x0?(this[_0x42fcde(0x246)]=this[_0x42fcde(0x246)]||0x0,this[_0x42fcde(0x195)]()?this['setDirection'](_0x13df89):this[_0x42fcde(0x235)](_0x13df89),this[_0x42fcde(0x246)]++):this[_0x42fcde(0x246)]=0x0;}},Game_Player[_0x494efb(0x319)][_0x494efb(0x195)]=function(){const _0x3ccc37=_0x494efb,_0x2bc3bc=VisuMZ[_0x3ccc37(0x5f3)][_0x3ccc37(0x18c)][_0x3ccc37(0x53e)];if(!_0x2bc3bc[_0x3ccc37(0x176)])return![];if($gameTemp[_0x3ccc37(0x42a)]())return![];if(this['isDashing']()||this['isMoving']()||this[_0x3ccc37(0x2dd)]())return![];return this[_0x3ccc37(0x246)]<_0x2bc3bc[_0x3ccc37(0x56c)];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x46d)]=Game_Player['prototype'][_0x494efb(0x235)],Game_Player['prototype'][_0x494efb(0x235)]=function(_0x581c90){const _0x160ce3=_0x494efb;$gameMap[_0x160ce3(0x151)]()?this['executeMoveDir8'](_0x581c90):VisuMZ[_0x160ce3(0x5f3)][_0x160ce3(0x46d)][_0x160ce3(0x1dc)](this,_0x581c90);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x1f1)]=Game_Player['prototype']['isMapPassable'],Game_Player[_0x494efb(0x319)][_0x494efb(0x2ec)]=function(_0x14857c,_0x22039d,_0x31695b){const _0x257c9f=_0x494efb;if($gameMap['isRegionAllowPass'](_0x14857c,_0x22039d,_0x31695b,'player'))return this['isInVehicle']()&&this[_0x257c9f(0x358)]()?this[_0x257c9f(0x358)]()[_0x257c9f(0x2ec)](_0x14857c,_0x22039d,_0x31695b):!![];if($gameMap[_0x257c9f(0x25e)](_0x14857c,_0x22039d,_0x31695b,_0x257c9f(0x4e3)))return![];return VisuMZ['EventsMoveCore']['Game_Player_isMapPassable'][_0x257c9f(0x1dc)](this,_0x14857c,_0x22039d,_0x31695b);},VisuMZ[_0x494efb(0x5f3)]['Game_Player_checkEventTriggerHere']=Game_Player['prototype']['checkEventTriggerHere'],Game_Player[_0x494efb(0x319)][_0x494efb(0x336)]=function(_0x4b13f6){const _0x474f8a=_0x494efb;VisuMZ[_0x474f8a(0x5f3)][_0x474f8a(0x187)][_0x474f8a(0x1dc)](this,_0x4b13f6);if(this[_0x474f8a(0x461)]()){this[_0x474f8a(0x5fa)](_0x4b13f6);if(_0x4b13f6[_0x474f8a(0x568)](0x0)&&this[_0x474f8a(0x2fa)]()===_0x474f8a(0x41b))this['startMapCommonEventOnOK'](this['x'],this['y']);else(_0x4b13f6[_0x474f8a(0x568)](0x1)||_0x4b13f6[_0x474f8a(0x568)](0x2))&&this['startMapCommonEventOnTouch']();}},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x366)]=Game_Player[_0x494efb(0x319)][_0x494efb(0x3dd)],Game_Player[_0x494efb(0x319)][_0x494efb(0x3dd)]=function(_0x2c7d65){const _0x993fbb=_0x494efb;VisuMZ['EventsMoveCore'][_0x993fbb(0x366)][_0x993fbb(0x1dc)](this,_0x2c7d65);if(this[_0x993fbb(0x461)]()&&_0x2c7d65[_0x993fbb(0x568)](0x0)&&this[_0x993fbb(0x2fa)]()==='front'){const _0x2b8847=this[_0x993fbb(0x27b)](),_0x1d2c78=$gameMap[_0x993fbb(0x412)](this['x'],_0x2b8847),_0xe6f2eb=$gameMap[_0x993fbb(0x3d2)](this['y'],_0x2b8847);this[_0x993fbb(0x3f4)](_0x1d2c78,_0xe6f2eb);}},Game_Player[_0x494efb(0x319)]['checkEventTriggerEventsMoveCore']=function(_0x431393){const _0x5a111c=_0x494efb;if($gameMap[_0x5a111c(0x1a6)]())return;if($gameMap[_0x5a111c(0x3bf)]())return;const _0x183299=$gameMap[_0x5a111c(0x598)]();for(const _0x4633e4 of _0x183299){if(!_0x4633e4)continue;if(!_0x4633e4[_0x5a111c(0x58a)](_0x431393))continue;if(this['meetActivationRegionConditions'](_0x4633e4))return _0x4633e4['start']();if(this[_0x5a111c(0x562)](_0x4633e4))return _0x4633e4['start']();}},Game_Player['prototype'][_0x494efb(0x25d)]=function(_0x58d7a3){const _0x3196a0=_0x494efb;if($gameMap[_0x3196a0(0x1a6)]())return![];if($gameMap[_0x3196a0(0x3bf)]())return![];return _0x58d7a3[_0x3196a0(0x26a)]()[_0x3196a0(0x568)](this['regionId']());},Game_Player[_0x494efb(0x319)]['meetActivationProximityConditions']=function(_0x23a93f){const _0x148478=_0x494efb;if($gameMap[_0x148478(0x1a6)]())return![];if($gameMap[_0x148478(0x3bf)]())return![];if(['none',_0x148478(0x172)][_0x148478(0x568)](_0x23a93f[_0x148478(0x230)]()))return![];const _0x71726b=_0x23a93f[_0x148478(0x230)](),_0x147494=_0x23a93f['activationProximityDistance']();return this['checkEventProximity'](_0x23a93f,_0x71726b,_0x147494);},Game_Map[_0x494efb(0x319)]['checkEventProximity']=function(_0x3719cf,_0x47cdef,_0x43d84a,_0xd09fe0,_0x28961a){const _0x48e25e=_0x494efb;switch(_0xd09fe0){case'square':return _0x28961a>=Math['abs'](_0x43d84a[_0x48e25e(0x1c9)](_0x3719cf))&&_0x28961a>=Math[_0x48e25e(0x43c)](_0x43d84a[_0x48e25e(0x5e7)](_0x47cdef));break;case _0x48e25e(0x551):const _0x285a7b=Math[_0x48e25e(0x318)](_0x43d84a['x']-_0x3719cf,0x2),_0x56e84e=Math[_0x48e25e(0x318)](_0x43d84a['y']-_0x47cdef,0x2);return _0x28961a>=Math[_0x48e25e(0x433)](Math['sqrt'](_0x285a7b+_0x56e84e));break;case _0x48e25e(0x409):case'delta':case'diamond':const _0x5614e6=$gameMap[_0x48e25e(0x2e4)](_0x3719cf,_0x47cdef,_0x43d84a['x'],_0x43d84a['y']);return _0x28961a>=_0x5614e6;break;case _0x48e25e(0x261):return _0x28961a>=Math[_0x48e25e(0x43c)](_0x43d84a[_0x48e25e(0x5e7)](_0x47cdef));break;case'column':return _0x28961a>=Math['abs'](_0x43d84a[_0x48e25e(0x1c9)](_0x3719cf));break;}return![];},Game_Player['prototype'][_0x494efb(0x5f7)]=function(_0x1ce438,_0x288dd8,_0x13096d){const _0x54fbb3=this['x'],_0x1685ae=this['y'];return $gameMap['checkEventProximity'](_0x54fbb3,_0x1685ae,_0x1ce438,_0x288dd8,_0x13096d);},Game_Player[_0x494efb(0x319)]['startMapCommonEventOnOK']=function(_0x1d4168,_0x1d4c03){const _0x30e307=_0x494efb;if($gameMap[_0x30e307(0x1a6)]())return;if($gameMap[_0x30e307(0x3bf)]())return;let _0x1673e4=VisuMZ[_0x30e307(0x5f3)][_0x30e307(0x18c)][_0x30e307(0x17f)],_0x94c028=$gameMap[_0x30e307(0x33f)](_0x1d4168,_0x1d4c03);const _0x548c28=_0x30e307(0x4e5)['format'](_0x94c028);_0x1673e4[_0x548c28]&&$gameTemp[_0x30e307(0x192)](_0x1673e4[_0x548c28]);},Game_Player[_0x494efb(0x319)][_0x494efb(0x2fa)]=function(){const _0x5afb79=_0x494efb;return VisuMZ['EventsMoveCore'][_0x5afb79(0x18c)]['RegionOkTarget'];},Game_Player['prototype'][_0x494efb(0x47a)]=function(){const _0x1ffed2=_0x494efb;if($gameMap['isEventRunning']())return;if($gameMap[_0x1ffed2(0x3bf)]())return;let _0x4f1f51=VisuMZ[_0x1ffed2(0x5f3)][_0x1ffed2(0x18c)][_0x1ffed2(0x13f)];const _0x4055a8=_0x1ffed2(0x4e5)['format'](this[_0x1ffed2(0x33f)]());_0x4f1f51[_0x4055a8]&&$gameTemp[_0x1ffed2(0x192)](_0x4f1f51[_0x4055a8]);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x499)]=Game_Player['prototype'][_0x494efb(0x152)],Game_Player[_0x494efb(0x319)][_0x494efb(0x152)]=function(){const _0x1c806d=_0x494efb;VisuMZ[_0x1c806d(0x5f3)][_0x1c806d(0x499)][_0x1c806d(0x1dc)](this),VisuMZ[_0x1c806d(0x19f)](0x0);},Game_Player[_0x494efb(0x319)]['updateMoveSynchDirection']=function(){const _0x36b189=_0x494efb;VisuMZ[_0x36b189(0x126)](0x0);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x244)]=Game_Follower[_0x494efb(0x319)][_0x494efb(0x4b9)],Game_Follower[_0x494efb(0x319)][_0x494efb(0x4b9)]=function(_0x23c6c6){const _0x20210b=_0x494efb;VisuMZ['EventsMoveCore'][_0x20210b(0x244)][_0x20210b(0x1dc)](this,_0x23c6c6),this[_0x20210b(0x443)]=![];},Game_Follower[_0x494efb(0x319)][_0x494efb(0x5b7)]=function(){const _0x502f6d=_0x494efb;if(this[_0x502f6d(0x443)])return Game_Character[_0x502f6d(0x319)][_0x502f6d(0x5b7)][_0x502f6d(0x1dc)](this);return $gamePlayer[_0x502f6d(0x5b7)]();},Game_Follower['prototype'][_0x494efb(0x231)]=function(){const _0x1a37ef=_0x494efb;if(this[_0x1a37ef(0x443)])return Game_Character[_0x1a37ef(0x319)]['isDashingAndMoving'][_0x1a37ef(0x1dc)](this);return $gamePlayer[_0x1a37ef(0x231)]()&&this[_0x1a37ef(0x21b)];},Game_Follower[_0x494efb(0x319)]['realMoveSpeed']=function(){return $gamePlayer['realMoveSpeed']();},Game_Follower['prototype'][_0x494efb(0x417)]=function(){const _0x15c9d7=_0x494efb;Game_Character[_0x15c9d7(0x319)][_0x15c9d7(0x417)][_0x15c9d7(0x1dc)](this),this[_0x15c9d7(0x59b)]>0x0&&(this['_actuallyMoving']=![]);},Game_Follower[_0x494efb(0x319)][_0x494efb(0x3cd)]=function(_0x2c39a1){const _0x2d8516=_0x494efb;this[_0x2d8516(0x443)]=_0x2c39a1;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x222)]=Game_Follower['prototype'][_0x494efb(0x447)],Game_Follower[_0x494efb(0x319)][_0x494efb(0x447)]=function(_0x53d09f){const _0x5c39e0=_0x494efb;if(this['_chaseOff'])return;if($gameSystem['isStopFollowerChasing']())return;VisuMZ[_0x5c39e0(0x5f3)][_0x5c39e0(0x222)]['call'](this,_0x53d09f),this[_0x5c39e0(0x21b)]=!![];},VisuMZ['EventsMoveCore'][_0x494efb(0x352)]=Game_Vehicle[_0x494efb(0x319)][_0x494efb(0x2ec)],Game_Vehicle[_0x494efb(0x319)][_0x494efb(0x2ec)]=function(_0x1b5b42,_0x31a603,_0x52f89d){const _0x406654=_0x494efb;if($gameMap['isRegionAllowPass'](_0x1b5b42,_0x31a603,_0x52f89d,this[_0x406654(0x4db)]))return!![];if($gameMap[_0x406654(0x25e)](_0x1b5b42,_0x31a603,_0x52f89d,this[_0x406654(0x4db)]))return![];return VisuMZ[_0x406654(0x5f3)]['Game_Vehicle_isMapPassable'][_0x406654(0x1dc)](this,_0x1b5b42,_0x31a603,_0x52f89d);},Game_Vehicle[_0x494efb(0x319)][_0x494efb(0x128)]=function(_0x23a7f3,_0x59cef9,_0x365e74){const _0x32dc4a=_0x494efb;if($gameMap[_0x32dc4a(0x24e)](_0x23a7f3,_0x59cef9,_0x365e74,this[_0x32dc4a(0x4db)]))return!![];if($gameMap[_0x32dc4a(0x25e)](_0x23a7f3,_0x59cef9,_0x365e74,this[_0x32dc4a(0x4db)]))return![];return VisuMZ[_0x32dc4a(0x5f3)][_0x32dc4a(0x3bd)]['call']($gamePlayer,_0x23a7f3,_0x59cef9,_0x365e74);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x3cf)]=Game_Vehicle[_0x494efb(0x319)][_0x494efb(0x1cb)],Game_Vehicle['prototype'][_0x494efb(0x1cb)]=function(_0xbc0d95,_0x1ff41e,_0x2b85b0){const _0x310f77=_0x494efb;if($gameMap[_0x310f77(0x395)](_0xbc0d95,_0x1ff41e,_0x2b85b0,this[_0x310f77(0x4db)]))return!![];const _0x1853e6=this[_0x310f77(0x4db)][_0x310f77(0x481)](0x0)[_0x310f77(0x30c)]()+this[_0x310f77(0x4db)][_0x310f77(0x426)](0x1),_0x4286d5=_0x310f77(0x2f0)[_0x310f77(0x4d8)](_0x1853e6);return VisuMZ[_0x310f77(0x5f3)][_0x310f77(0x18c)][_0x310f77(0x39f)][_0x4286d5]?![]:VisuMZ[_0x310f77(0x5f3)][_0x310f77(0x3cf)]['call'](this,_0xbc0d95,_0x1ff41e,_0x2b85b0);},VisuMZ['EventsMoveCore'][_0x494efb(0x29c)]=Game_Vehicle[_0x494efb(0x319)]['initMoveSpeed'],Game_Vehicle['prototype']['initMoveSpeed']=function(){const _0x1f6421=_0x494efb;VisuMZ['EventsMoveCore'][_0x1f6421(0x29c)][_0x1f6421(0x1dc)](this);const _0x327b55=VisuMZ[_0x1f6421(0x5f3)][_0x1f6421(0x18c)][_0x1f6421(0x53e)];if(this['isBoat']()){if(_0x327b55[_0x1f6421(0x227)])this['setMoveSpeed'](_0x327b55['BoatSpeed']);}else{if(this[_0x1f6421(0x575)]()){if(_0x327b55[_0x1f6421(0x606)])this[_0x1f6421(0x2e2)](_0x327b55[_0x1f6421(0x606)]);}else{if(this[_0x1f6421(0x2a0)]()){if(_0x327b55[_0x1f6421(0x468)])this['setMoveSpeed'](_0x327b55['AirshipSpeed']);}}}},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x5ad)]=Game_Event[_0x494efb(0x319)][_0x494efb(0x4b9)],Game_Event['prototype']['initialize']=function(_0x2d9b04,_0x4b13a3){const _0x2a6471=_0x494efb;this[_0x2a6471(0x425)]=!![],VisuMZ[_0x2a6471(0x5f3)][_0x2a6471(0x5ad)][_0x2a6471(0x1dc)](this,_0x2d9b04,_0x4b13a3),this[_0x2a6471(0x425)]=undefined,this[_0x2a6471(0x2a5)](),this[_0x2a6471(0x3e7)](),this['restoreSavedEventPosition']();},Game_Map[_0x494efb(0x319)][_0x494efb(0x1f2)]=function(_0x1c97df,_0x1edea7){const _0x36c761=_0x494efb;return _0x1c97df===$gameMap['mapId']()?$dataMap[_0x36c761(0x598)][_0x1edea7]:VisuMZ['PreloadedMaps'][_0x1c97df]['events'][_0x1edea7];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x372)]=Game_Event[_0x494efb(0x319)][_0x494efb(0x115)],Game_Event['prototype'][_0x494efb(0x115)]=function(){const _0xf609af=_0x494efb;if(this[_0xf609af(0x54b)]!==undefined){const _0x29a3db=this['_eventMorphData']['mapId'],_0x550481=this[_0xf609af(0x54b)]['eventId'];return $gameMap[_0xf609af(0x1f2)](_0x29a3db,_0x550481);}if(this[_0xf609af(0x125)]!==undefined){const _0x2f0a3e=this['_eventCopyData'][_0xf609af(0x480)],_0x441a1e=this['_eventCopyData']['eventId'];return $gameMap[_0xf609af(0x1f2)](_0x2f0a3e,_0x441a1e);}if(this[_0xf609af(0x4e9)]!==undefined){const _0x28b949=this[_0xf609af(0x4e9)][_0xf609af(0x480)],_0x7a11a0=this[_0xf609af(0x4e9)][_0xf609af(0x1f9)];return $gameMap['referEvent'](_0x28b949,_0x7a11a0);}if($gameTemp['_spawnData']!==undefined){const _0xe13ff8=$gameTemp[_0xf609af(0x182)][_0xf609af(0x480)],_0x2cdf7d=$gameTemp[_0xf609af(0x182)][_0xf609af(0x1f9)];return $gameMap['referEvent'](_0xe13ff8,_0x2cdf7d);}return VisuMZ[_0xf609af(0x5f3)][_0xf609af(0x372)][_0xf609af(0x1dc)](this);},Game_Event[_0x494efb(0x319)][_0x494efb(0x521)]=function(_0x5eb77b,_0x35f804){const _0x1d3d18=_0x494efb;if(_0x5eb77b===0x0||_0x35f804===0x0)return![];if(_0x5eb77b===$gameMap[_0x1d3d18(0x480)]())return!![];if(!VisuMZ['PreloadedMaps'][_0x5eb77b]&&_0x5eb77b!==$gameMap[_0x1d3d18(0x480)]())return $gameTemp[_0x1d3d18(0x1e5)]()&&console['log'](_0x1d3d18(0x179)[_0x1d3d18(0x4d8)](_0x5eb77b)),![];return!![];},VisuMZ[_0x494efb(0x5f3)]['Game_Event_start']=Game_Event['prototype'][_0x494efb(0x389)],Game_Event[_0x494efb(0x319)][_0x494efb(0x389)]=function(){const _0x2544fe=_0x494efb;VisuMZ[_0x2544fe(0x5f3)][_0x2544fe(0x220)][_0x2544fe(0x1dc)](this),Imported['VisuMZ_1_MessageCore']&&Input['isPressed'](VisuMZ[_0x2544fe(0x14d)][_0x2544fe(0x18c)][_0x2544fe(0x410)][_0x2544fe(0x13e)])&&Input[_0x2544fe(0x22c)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x2a5)]=function(){const _0x385649=_0x494efb,_0x225d1d=this[_0x385649(0x115)]()[_0x385649(0x3f7)];if(_0x225d1d==='')return;if(DataManager['isBattleTest']()||DataManager[_0x385649(0x313)]())return;const _0x2cf782=VisuMZ['EventsMoveCore']['Settings']['Template'];let _0x493626=null,_0xb7c847=0x0,_0x3ce043=0x0;if(_0x225d1d[_0x385649(0x4f2)](/<COPY EVENT:[ ]MAP[ ](\d+),[ ]EVENT[ ](\d+)>/i)){_0xb7c847=Number(RegExp['$1']),_0x3ce043=Number(RegExp['$2']);if(_0xb7c847===0x0)_0xb7c847=$gameMap[_0x385649(0x480)]();}else{if(_0x225d1d[_0x385649(0x4f2)](/<COPY EVENT:[ ](\d+),[ ](\d+)>/i)){_0xb7c847=Number(RegExp['$1']),_0x3ce043=Number(RegExp['$2']);if(_0xb7c847===0x0)_0xb7c847=$gameMap[_0x385649(0x480)]();}else{if(_0x225d1d[_0x385649(0x4f2)](/<COPY EVENT:[ ](.*?)>/i)){const _0x1f14db=String(RegExp['$1'])[_0x385649(0x30c)]()[_0x385649(0x3c4)]();_0x493626=VisuMZ[_0x385649(0x3f6)][_0x1f14db];if(!_0x493626)return;_0xb7c847=_0x493626[_0x385649(0x574)],_0x3ce043=_0x493626['EventID'];}}}if(!this[_0x385649(0x521)](_0xb7c847,_0x3ce043))return;_0x2cf782['PreCopyJS'][_0x385649(0x1dc)](this,_0xb7c847,_0x3ce043,this);if(_0x493626)_0x493626[_0x385649(0x429)][_0x385649(0x1dc)](this,_0xb7c847,_0x3ce043,this);this[_0x385649(0x125)]={'mapId':_0xb7c847,'eventId':_0x3ce043},this['_pageIndex']=-0x2,this['refresh'](),_0x2cf782[_0x385649(0x5cb)][_0x385649(0x1dc)](this,_0xb7c847,_0x3ce043,this);if(_0x493626)_0x493626[_0x385649(0x5cb)][_0x385649(0x1dc)](this,_0xb7c847,_0x3ce043,this);$gameMap[_0x385649(0x211)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x3e7)]=function(){const _0x26e8ac=_0x494efb,_0x22e7c6=$gameSystem[_0x26e8ac(0x57a)](this);if(!_0x22e7c6)return;const _0x5725b3=_0x22e7c6[_0x26e8ac(0x564)]['toUpperCase']()[_0x26e8ac(0x3c4)]();_0x5725b3!==_0x26e8ac(0x281)?this[_0x26e8ac(0x510)](_0x5725b3,!![]):this[_0x26e8ac(0x3b0)](_0x22e7c6['mapId'],_0x22e7c6['eventId'],!![]);},Game_Event['prototype']['morphInto']=function(_0x493600,_0x3c624a,_0x4a92f8){const _0x5697c8=_0x494efb;if(!this['checkValidEventerMap'](_0x493600,_0x3c624a))return;const _0x5926e0=VisuMZ['EventsMoveCore'][_0x5697c8(0x18c)][_0x5697c8(0x355)];if(!_0x4a92f8)_0x5926e0[_0x5697c8(0x5f0)][_0x5697c8(0x1dc)](this,_0x493600,_0x3c624a,this);this[_0x5697c8(0x54b)]={'mapId':_0x493600,'eventId':_0x3c624a},this[_0x5697c8(0x144)]=-0x2,this[_0x5697c8(0x116)]();if(!_0x4a92f8)_0x5926e0[_0x5697c8(0x1ce)]['call'](this,_0x493600,_0x3c624a,this);$gameMap[_0x5697c8(0x211)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x510)]=function(_0x5b1d45,_0x5894cf){const _0x152b04=_0x494efb;_0x5b1d45=_0x5b1d45[_0x152b04(0x30c)]()['trim']();const _0x10b387=VisuMZ[_0x152b04(0x3f6)][_0x5b1d45];if(!_0x10b387)return;const _0x4bc1ab=_0x10b387[_0x152b04(0x574)],_0x38579b=_0x10b387['EventID'];if(!this[_0x152b04(0x521)](_0x4bc1ab,_0x38579b))return;if(!_0x5894cf)_0x10b387[_0x152b04(0x5f0)][_0x152b04(0x1dc)](this,_0x4bc1ab,_0x38579b,this);this[_0x152b04(0x3b0)](_0x4bc1ab,_0x38579b,_0x5894cf);if(!_0x5894cf)_0x10b387[_0x152b04(0x1ce)]['call'](this,_0x4bc1ab,_0x38579b,this);if($gameMap)$gameMap[_0x152b04(0x211)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x141)]=function(){const _0x27c238=_0x494efb;this['_eventMorphData']=undefined,this[_0x27c238(0x144)]=-0x2,this[_0x27c238(0x116)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x50b)]=function(_0x25df04){const _0x17ba4b=_0x494efb,_0x4ffa4a=VisuMZ[_0x17ba4b(0x5f3)][_0x17ba4b(0x18c)][_0x17ba4b(0x355)],_0x37a516=_0x25df04[_0x17ba4b(0x564)][_0x17ba4b(0x30c)]()[_0x17ba4b(0x3c4)](),_0x34e91f=!['','UNTITLED'][_0x17ba4b(0x568)](_0x37a516);let _0x1dc13b=0x0,_0x21db46=0x0;if(_0x34e91f){const _0x3d8d81=VisuMZ[_0x17ba4b(0x3f6)][_0x37a516];if(!_0x3d8d81)return;_0x1dc13b=_0x3d8d81[_0x17ba4b(0x574)],_0x21db46=_0x3d8d81[_0x17ba4b(0x233)];}else _0x1dc13b=_0x25df04[_0x17ba4b(0x480)],_0x21db46=_0x25df04[_0x17ba4b(0x1f9)];if(!this['checkValidEventerMap'](_0x1dc13b,_0x21db46))return;if(_0x34e91f){const _0x51f23d=VisuMZ[_0x17ba4b(0x3f6)][_0x37a516];_0x51f23d['PreSpawnJS'][_0x17ba4b(0x1dc)](this,_0x1dc13b,_0x21db46,this);}_0x4ffa4a[_0x17ba4b(0x1e8)]['call'](this,_0x1dc13b,_0x21db46,this),this[_0x17ba4b(0x4e9)]=_0x25df04,this[_0x17ba4b(0x144)]=-0x2,this[_0x17ba4b(0x17e)]=$gameMap['mapId'](),this[_0x17ba4b(0x3ea)]=_0x25df04['spawnEventId'],this[_0x17ba4b(0x38a)]=_0x25df04[_0x17ba4b(0x390)],this['locate'](_0x25df04['x'],_0x25df04['y']),this[_0x17ba4b(0x1ca)](_0x25df04['direction']),this[_0x17ba4b(0x116)]();if(_0x34e91f){const _0x5c1c19=VisuMZ['EventTemplates'][_0x37a516];if(!_0x5c1c19)return;_0x5c1c19[_0x17ba4b(0x316)]['call'](this,_0x1dc13b,_0x21db46,this);}_0x4ffa4a[_0x17ba4b(0x316)][_0x17ba4b(0x1dc)](this,_0x1dc13b,_0x21db46,this);const _0x3cea40=SceneManager[_0x17ba4b(0x163)];if(_0x3cea40&&_0x3cea40['_spriteset'])_0x3cea40[_0x17ba4b(0x38e)][_0x17ba4b(0x185)](this);},Game_Event[_0x494efb(0x319)][_0x494efb(0x46e)]=function(){const _0x150120=_0x494efb;return!!this[_0x150120(0x4e9)];},Game_Event[_0x494efb(0x319)][_0x494efb(0x389)]=function(){const _0x5d9a88=_0x494efb;if(!this[_0x5d9a88(0x3a8)]())return;const _0x38aae2=this['list']()['filter'](_0x477931=>_0x477931['code']!==0x6c&&_0x477931[_0x5d9a88(0x4e0)]!==0x198);_0x38aae2[_0x5d9a88(0x2df)]>0x1&&(this[_0x5d9a88(0x28f)]=!![],this[_0x5d9a88(0x58a)]([0x0,0x1,0x2])&&this['lock']());},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x314)]=Game_Event[_0x494efb(0x319)][_0x494efb(0x5d9)],Game_Event[_0x494efb(0x319)][_0x494efb(0x5d9)]=function(){const _0x55d86a=_0x494efb;VisuMZ[_0x55d86a(0x5f3)][_0x55d86a(0x314)][_0x55d86a(0x1dc)](this),this[_0x55d86a(0x3db)](),this[_0x55d86a(0x25f)]();},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x571)]=Game_Event[_0x494efb(0x319)][_0x494efb(0x1c8)],Game_Event[_0x494efb(0x319)]['setupPageSettings']=function(){const _0x2a3831=_0x494efb;this[_0x2a3831(0x5ba)]=!![],VisuMZ[_0x2a3831(0x5f3)]['Game_Event_setupPageSettings'][_0x2a3831(0x1dc)](this),this[_0x2a3831(0x554)](),this[_0x2a3831(0x25f)](),this[_0x2a3831(0x5ba)]=![];},Game_Event[_0x494efb(0x319)][_0x494efb(0x554)]=function(){const _0x71bb85=_0x494efb;if(!this[_0x71bb85(0x115)]())return;this['initEventsMoveCoreEffects'](),this[_0x71bb85(0x2ea)](),this[_0x71bb85(0x2b2)](),this[_0x71bb85(0x154)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x2ea)]=function(){const _0x42f19a=_0x494efb,_0xeaa54d=this[_0x42f19a(0x115)]()[_0x42f19a(0x3f7)];if(_0xeaa54d==='')return;this[_0x42f19a(0x2d7)](_0xeaa54d);},Game_Event[_0x494efb(0x319)][_0x494efb(0x2b2)]=function(){const _0x382f4e=_0x494efb;if(!this[_0x382f4e(0x294)]())return;const _0x3a189e=this[_0x382f4e(0x3a8)]();let _0x14b470='';for(const _0x2c9613 of _0x3a189e){if([0x6c,0x198][_0x382f4e(0x568)](_0x2c9613[_0x382f4e(0x4e0)])){if(_0x14b470!=='')_0x14b470+='\x0a';_0x14b470+=_0x2c9613[_0x382f4e(0x3d3)][0x0];}}this[_0x382f4e(0x2d7)](_0x14b470);},Game_Event[_0x494efb(0x319)]['initEventsMoveCoreEffects']=function(){const _0x4da2c3=_0x494efb,_0x3103e3=VisuMZ[_0x4da2c3(0x5f3)]['Settings'];this['_activationProximity']={'type':_0x4da2c3(0x2c7),'distance':0x0,'regionList':[]},this['_alwaysUpdateMove']=![],this[_0x4da2c3(0x1db)]=![],this['clearAttachPictureSettings'](),this[_0x4da2c3(0x24b)]=![],this[_0x4da2c3(0x2cc)]=![],(this[_0x4da2c3(0x223)]()||this['isObjectCharacter']())&&this['_priorityType']===0x0&&(this[_0x4da2c3(0x2cc)]=0x0),this[_0x4da2c3(0x1d7)]={'up':0x0,'down':0x0,'left':0x0,'right':0x0},this[_0x4da2c3(0x5ac)]={'type':'none','distance':0x0},this[_0x4da2c3(0x5ca)]={'type':'none','distance':0x0},$gameSystem['resetIconsOnEventsData'](this),this['_eventIcon']=$gameSystem[_0x4da2c3(0x524)](this),this['_labelWindow']={'originalText':'','text':'','visibleRange':_0x3103e3[_0x4da2c3(0x3ee)][_0x4da2c3(0x422)],'rangeType':_0x3103e3[_0x4da2c3(0x3ee)][_0x4da2c3(0x5ef)],'offsetX':_0x3103e3[_0x4da2c3(0x3ee)][_0x4da2c3(0x11b)],'offsetY':_0x3103e3[_0x4da2c3(0x3ee)][_0x4da2c3(0x5a4)],'hueShift':0x0},this[_0x4da2c3(0x446)]=![],this[_0x4da2c3(0x3a2)]=[],this[_0x4da2c3(0x3a0)]={'target':-0x1,'type':'random','delay':0x1,'opacityDelta':0x0},this['_randomMoveWeight']=_0x3103e3[_0x4da2c3(0x53e)][_0x4da2c3(0x2c5)]??0x0,this[_0x4da2c3(0x373)]=![],this[_0x4da2c3(0x283)]=0x1,this[_0x4da2c3(0x4b4)]=0x1,this[_0x4da2c3(0x570)]=![],this[_0x4da2c3(0x12a)]=![],this[_0x4da2c3(0x269)]=![],this[_0x4da2c3(0x1b9)]={'visible':!![],'filename':_0x3103e3[_0x4da2c3(0x53e)][_0x4da2c3(0x383)]},this[_0x4da2c3(0x199)]={'up':0x0,'down':0x0,'left':0x0,'right':0x0},this[_0x4da2c3(0x274)](),this[_0x4da2c3(0x1cc)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x2d7)]=function(_0x72eb65){const _0x5ea21c=_0x494efb;if(_0x72eb65[_0x5ea21c(0x4f2)](/<ACTIVATION[ ](?:REGION|REGIONS):[ ]*(\d+(?:\s*,\s*\d+)*)>/i))this[_0x5ea21c(0x583)]['regionList']=JSON['parse']('['+RegExp['$1'][_0x5ea21c(0x4f2)](/\d+/g)+']'),this['_activationProximity'][_0x5ea21c(0x30e)]='region';else _0x72eb65[_0x5ea21c(0x4f2)](/<ACTIVATION[ ](.*?):[ ](\d+)>/i)&&(type=String(RegExp['$1'])[_0x5ea21c(0x48a)]()[_0x5ea21c(0x3c4)](),this['_activationProximity'][_0x5ea21c(0x30e)]=type,this['_activationProximity']['distance']=Number(RegExp['$2']));_0x72eb65[_0x5ea21c(0x4f2)](/<(?:ATTACH |)PICTURE FILENAME:[ ](.*?)>/i)&&(this[_0x5ea21c(0x3c9)]['filename']=String(RegExp['$1']),this[_0x5ea21c(0x3c9)][_0x5ea21c(0x30e)]='picture');if(_0x72eb65['match'](/<(?:ATTACH |)(?:PICTURE|ENEMY|SV ENEMY) BLEND MODE:[ ](.*?)>/i)){const _0xcbe75e=String(RegExp['$1'])['toUpperCase']()['trim'](),_0x494de5=[_0x5ea21c(0x4d5),_0x5ea21c(0x16f),'MULTIPLY',_0x5ea21c(0x5ab)];this[_0x5ea21c(0x3c9)][_0x5ea21c(0x343)]=_0x494de5[_0x5ea21c(0x430)](_0xcbe75e)['clamp'](0x0,0x3);}_0x72eb65['match'](/<(?:ATTACH |)(?:PICTURE|ENEMY|SV ENEMY) (?:SIZE|MAX SIZE|MAX):[ ](\d+)>/i)&&(this[_0x5ea21c(0x3c9)][_0x5ea21c(0x503)]=Number(RegExp['$1']));_0x72eb65['match'](/<(?:ATTACH |)(?:PICTURE|ENEMY|SV ENEMY) OFFSET X:[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x3c9)][_0x5ea21c(0x254)]=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<(?:ATTACH |)(?:PICTURE|ENEMY|SV ENEMY) OFFSET Y:[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x3c9)][_0x5ea21c(0x207)]=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<(?:ATTACH |)(?:PICTURE|ENEMY|SV ENEMY) OFFSET:[ ]([\+\-]\d+),[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x3c9)][_0x5ea21c(0x254)]=Number(RegExp['$1']),this['_attachPicture'][_0x5ea21c(0x207)]=Number(RegExp['$2']));_0x72eb65[_0x5ea21c(0x4f2)](/<(?:ATTACH |)(?:PICTURE|ENEMY|SV ENEMY) SCALE:[ ](\d+)([%％])>/i)&&(this[_0x5ea21c(0x3c9)][_0x5ea21c(0x53a)]=Number(RegExp['$1'])*0.01);_0x72eb65[_0x5ea21c(0x4f2)](/<(?:ATTACH |)PICTURE TYPE:[ ](.*?)>/i)&&(this['_attachPicture']['type']=String(RegExp['$1'])[_0x5ea21c(0x48a)]()['trim']());_0x72eb65['match'](/<(?:ATTACH |)ENEMY FILENAME:[ ](.*?)>/i)&&(this['_attachPicture'][_0x5ea21c(0x1b0)]=String(RegExp['$1']),this[_0x5ea21c(0x3c9)][_0x5ea21c(0x30e)]=_0x5ea21c(0x1b1));_0x72eb65[_0x5ea21c(0x4f2)](/<(?:ATTACH |)SV ENEMY FILENAME:[ ](.*?)>/i)&&(this[_0x5ea21c(0x3c9)][_0x5ea21c(0x1b0)]=String(RegExp['$1']),this[_0x5ea21c(0x3c9)]['type']=_0x5ea21c(0x4b2));_0x72eb65[_0x5ea21c(0x4f2)](/<ALWAYS UPDATE MOVEMENT>/i)&&(this[_0x5ea21c(0x1fd)]=!![]);_0x72eb65[_0x5ea21c(0x4f2)](/<BYPASS CLICK STOP>/i)&&(this[_0x5ea21c(0x1db)]=!![]);_0x72eb65['match'](/<CLICK TRIGGER>/i)&&(this[_0x5ea21c(0x24b)]=!![]);_0x72eb65[_0x5ea21c(0x4f2)](/<CUSTOM Z:[ ](.*?)>/i)&&(this[_0x5ea21c(0x2cc)]=Number(RegExp['$1'])||0x0);_0x72eb65[_0x5ea21c(0x4f2)](/<ENC(?:|OUNTER) HALF[ ](.*?):[ ](\d+)>/i)&&(type=String(RegExp['$1'])[_0x5ea21c(0x48a)]()['trim'](),this[_0x5ea21c(0x5ac)]['type']=type,this[_0x5ea21c(0x5ac)][_0x5ea21c(0x2e4)]=Number(RegExp['$2']));_0x72eb65[_0x5ea21c(0x4f2)](/<ENC(?:|OUNTER) NONE[ ](.*?):[ ](\d+)>/i)&&(type=String(RegExp['$1'])[_0x5ea21c(0x48a)]()[_0x5ea21c(0x3c4)](),this[_0x5ea21c(0x5ca)][_0x5ea21c(0x30e)]=type,this[_0x5ea21c(0x5ca)]['distance']=Number(RegExp['$2']));const _0x4db620=_0x72eb65[_0x5ea21c(0x4f2)](/<HITBOX[ ](.*?):[ ](\d+)>/gi);if(_0x4db620)for(const _0x1ea9ed of _0x4db620){if(_0x1ea9ed['match'](/<HITBOX[ ](.*?):[ ](\d+)>/i)){const _0x3e4e7e=String(RegExp['$1'])[_0x5ea21c(0x48a)]()[_0x5ea21c(0x3c4)](),_0x52481d=Number(RegExp['$2']);this[_0x5ea21c(0x1d7)][_0x3e4e7e]=_0x52481d;}}if(this['_eventIcon']['iconIndex']>=0x0&&!this[_0x5ea21c(0x17a)][_0x5ea21c(0x44a)]){_0x72eb65[_0x5ea21c(0x4f2)](/<ICON:[ ](\d+)>/i)&&(this['_eventIcon']['iconIndex']=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<ICON (?:BUFFER|OFFSET) X:[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x17a)][_0x5ea21c(0x3da)]=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<ICON (?:BUFFER|OFFSET) Y:[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x17a)][_0x5ea21c(0x348)]=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<ICON (?:BUFFER|OFFSET):[ ]([\+\-]\d+),[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x17a)][_0x5ea21c(0x3da)]=Number(RegExp['$1']),this[_0x5ea21c(0x17a)][_0x5ea21c(0x348)]=Number(RegExp['$2']));if(_0x72eb65['match'](/<ICON BLEND MODE:[ ](.*?)>/i)){const _0x4f27ea=String(RegExp['$1'])['toUpperCase']()[_0x5ea21c(0x3c4)](),_0x31f386=['NORMAL',_0x5ea21c(0x16f),_0x5ea21c(0x57f),_0x5ea21c(0x5ab)];this[_0x5ea21c(0x17a)][_0x5ea21c(0x343)]=_0x31f386[_0x5ea21c(0x430)](_0x4f27ea)[_0x5ea21c(0x437)](0x0,0x3);}$gameSystem[_0x5ea21c(0x2f8)](this,this[_0x5ea21c(0x17a)][_0x5ea21c(0x298)],this[_0x5ea21c(0x17a)]['bufferX'],this[_0x5ea21c(0x17a)][_0x5ea21c(0x348)],this[_0x5ea21c(0x17a)][_0x5ea21c(0x343)]);}if(_0x72eb65[_0x5ea21c(0x4f2)](/<LABEL:[ ](.*?)>/i)){let _0x5851fc=String(RegExp['$1'])[_0x5ea21c(0x3c4)]();this['_labelWindow'][_0x5ea21c(0x168)]=_0x5851fc,this['_labelWindow'][_0x5ea21c(0x58b)]=_0x5851fc;}if(_0x72eb65[_0x5ea21c(0x4f2)](/<LABEL>\s*([\s\S]*)\s*<\/LABEL>/i)){let _0x56e5c0=String(RegExp['$1'])[_0x5ea21c(0x3c4)]();this[_0x5ea21c(0x2c9)][_0x5ea21c(0x168)]=_0x56e5c0,this[_0x5ea21c(0x2c9)][_0x5ea21c(0x58b)]=_0x56e5c0;}_0x72eb65[_0x5ea21c(0x4f2)](/<LABEL (?:BUFFER|OFFSET) X:[ ]([\+\-]\d+)>/i)&&(this['_labelWindow'][_0x5ea21c(0x254)]=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<LABEL (?:BUFFER|OFFSET) Y:[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x2c9)][_0x5ea21c(0x207)]=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<LABEL (?:BUFFER|OFFSET):[ ]([\+\-]\d+),[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x2c9)][_0x5ea21c(0x254)]=Number(RegExp['$1']),this[_0x5ea21c(0x2c9)][_0x5ea21c(0x207)]=Number(RegExp['$2']));_0x72eb65['match'](/<LABEL HUE SHIFT:[ ](.*?)>/i)&&(this['_labelWindow'][_0x5ea21c(0x45a)]=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<LABEL RANGE:[ ](\d+)>/i)&&(this[_0x5ea21c(0x2c9)][_0x5ea21c(0x331)]=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<LABEL RANGE TYPE: SQUARE>/i)&&(this[_0x5ea21c(0x2c9)][_0x5ea21c(0x194)]=_0x5ea21c(0x297));_0x72eb65['match'](/<LABEL RANGE TYPE: (?:RADIUS|DELTA|DIAMOND)>/i)&&(this['_labelWindow'][_0x5ea21c(0x194)]=_0x5ea21c(0x509));_0x72eb65[_0x5ea21c(0x4f2)](/<LABEL RANGE TYPE: CIRCLE>/i)&&(this[_0x5ea21c(0x2c9)]['rangeType']=_0x5ea21c(0x551));this['updateEventLabelText']();_0x72eb65['match'](/<MIRROR SPRITE>/i)&&(this[_0x5ea21c(0x446)]=!![]);if(_0x72eb65['match'](/<MOVE ONLY (?:REGION|REGIONS):[ ](\d+(?:\s*,\s*\d+)*)>/i)){const _0xd6ab6c=JSON[_0x5ea21c(0x249)]('['+RegExp['$1'][_0x5ea21c(0x4f2)](/\d+/g)+']');this[_0x5ea21c(0x3a2)]=this[_0x5ea21c(0x3a2)][_0x5ea21c(0x594)](_0xd6ab6c),this['_moveOnlyRegions'][_0x5ea21c(0x573)](0x0);}if(_0x72eb65[_0x5ea21c(0x4f2)](/<MOVE SYNCH TARGET:[ ](.*?)>/i)){const _0x33dc26=String(RegExp['$1']);if(_0x33dc26['match'](/PLAYER/i))this[_0x5ea21c(0x3a0)][_0x5ea21c(0x5b4)]=0x0;else _0x33dc26[_0x5ea21c(0x4f2)](/EVENT[ ](\d+)/i)&&(this[_0x5ea21c(0x3a0)][_0x5ea21c(0x5b4)]=Number(RegExp['$1']));}_0x72eb65['match'](/<MOVE SYNCH TYPE:[ ](.*?)>/i)&&(this[_0x5ea21c(0x3a0)]['type']=String(RegExp['$1'])[_0x5ea21c(0x48a)]()[_0x5ea21c(0x3c4)]());_0x72eb65['match'](/<MOVE SYNCH DELAY:[ ](\d+)>/i)&&(this[_0x5ea21c(0x3a0)][_0x5ea21c(0x603)]=Number(RegExp['$1']));_0x72eb65[_0x5ea21c(0x4f2)](/<MOVE SYNCH DISTANCE OPACITY:[ ](.*?)>/i)&&(this[_0x5ea21c(0x3a0)][_0x5ea21c(0x600)]=Number(RegExp['$1']));if(_0x72eb65['match'](/<TRUE RANDOM MOVE>/i))this['_randomMoveWeight']=0x0;else _0x72eb65[_0x5ea21c(0x4f2)](/<RANDOM MOVE WEIGHT:[ ](.*?)>/i)&&(this[_0x5ea21c(0x4ea)]=Number(RegExp['$1'])||0x0);_0x72eb65[_0x5ea21c(0x4f2)](/<SAVE EVENT (?:LOCATION|LOCATIONS)>/i)&&(this['_saveEventLocation']=!![]);_0x72eb65[_0x5ea21c(0x4f2)](/<SCALE X:[ ](\d+)([%％])>/i)&&(this['_scaleBaseX']=Number(RegExp['$1'])*0.01);_0x72eb65[_0x5ea21c(0x4f2)](/<SCALE Y:[ ](\d+)([%％])>/i)&&(this[_0x5ea21c(0x4b4)]=Number(RegExp['$1'])*0.01);if(_0x72eb65['match'](/<SCALE:[ ](\d+)([%％])>/i)){const _0x2fa762=Number(RegExp['$1'])*0.01;this[_0x5ea21c(0x283)]=_0x2fa762,this[_0x5ea21c(0x4b4)]=_0x2fa762;}_0x72eb65[_0x5ea21c(0x4f2)](/<SCREEN ACTIVATION>/i)&&(this['_screenActivation']=!![],this[_0x5ea21c(0x12a)]=![],this[_0x5ea21c(0x269)]=![]);if(_0x72eb65['match'](/<SCREEN PARALLEL>/i))this[_0x5ea21c(0x570)]=![],this[_0x5ea21c(0x12a)]=!![],this['_screenParallelOnce']=![];else _0x72eb65[_0x5ea21c(0x4f2)](/<SCREEN PARALLEL ONCE>/i)&&(this['_screenActivation']=![],this['_screenParallel']=!![],this[_0x5ea21c(0x269)]=!![]);_0x72eb65[_0x5ea21c(0x4f2)](/<HIDE SHADOW>/i)&&(this[_0x5ea21c(0x1b9)]['visible']=![]),_0x72eb65[_0x5ea21c(0x4f2)](/<SHADOW FILENAME:[ ](.*?)>/i)&&(this[_0x5ea21c(0x1b9)][_0x5ea21c(0x1b0)]=String(RegExp['$1'])),_0x72eb65[_0x5ea21c(0x4f2)](/<SPRITE OFFSET X:[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x60b)]=Number(RegExp['$1'])),_0x72eb65[_0x5ea21c(0x4f2)](/<SPRITE OFFSET Y:[ ]([\+\-]\d+)>/i)&&(this['_spriteOffsetY']=Number(RegExp['$1'])),_0x72eb65['match'](/<SPRITE OFFSET:[ ]([\+\-]\d+),[ ]([\+\-]\d+)>/i)&&(this[_0x5ea21c(0x60b)]=Number(RegExp['$1']),this[_0x5ea21c(0x393)]=Number(RegExp['$2'])),_0x72eb65[_0x5ea21c(0x4f2)](/<STEP PATTERN:[ ](.*)>/i)&&(this[_0x5ea21c(0x48f)]=String(RegExp['$1'])[_0x5ea21c(0x30c)]()['trim']()),_0x72eb65[_0x5ea21c(0x4f2)](/<(?:TILE EXPAND|EXPAND TILE) UP:[ ](\d+)>/i)&&(this[_0x5ea21c(0x199)]=this[_0x5ea21c(0x199)]||{},this['_tileExpand']['up']=Number(RegExp['$1'])),_0x72eb65[_0x5ea21c(0x4f2)](/<(?:TILE EXPAND|EXPAND TILE) DOWN:[ ](\d+)>/i)&&(this['_tileExpand']=this[_0x5ea21c(0x199)]||{},this[_0x5ea21c(0x199)][_0x5ea21c(0x4ed)]=Number(RegExp['$1'])),_0x72eb65[_0x5ea21c(0x4f2)](/<(?:TILE EXPAND|EXPAND TILE) LEFT:[ ](\d+)>/i)&&(this[_0x5ea21c(0x199)]=this['_tileExpand']||{},this['_tileExpand'][_0x5ea21c(0x258)]=Number(RegExp['$1'])),_0x72eb65[_0x5ea21c(0x4f2)](/<(?:TILE EXPAND|EXPAND TILE) RIGHT:[ ](\d+)>/i)&&(this[_0x5ea21c(0x199)]=this[_0x5ea21c(0x199)]||{},this[_0x5ea21c(0x199)][_0x5ea21c(0x490)]=Number(RegExp['$1']));},Game_Event[_0x494efb(0x319)][_0x494efb(0x1ad)]=function(){const _0x3dfc17=_0x494efb;$gameTemp[_0x3dfc17(0x5fb)](this),this[_0x3dfc17(0x2c9)]['text']=this[_0x3dfc17(0x2c9)][_0x3dfc17(0x58b)];for(;;){if(this[_0x3dfc17(0x2c9)][_0x3dfc17(0x168)][_0x3dfc17(0x4f2)](/\\V\[(\d+)\]/gi))this['_labelWindow'][_0x3dfc17(0x168)]=this[_0x3dfc17(0x2c9)][_0x3dfc17(0x58b)][_0x3dfc17(0x1da)](/\\V\[(\d+)\]/gi,(_0x4d3b56,_0x41f793)=>$gameVariables[_0x3dfc17(0x374)](parseInt(_0x41f793)));else break;}$gameTemp[_0x3dfc17(0x250)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x154)]=function(){this['updateShadowChanges']();},Game_Event[_0x494efb(0x319)][_0x494efb(0x49d)]=function(){const _0x2eca74=_0x494efb;if(this[_0x2eca74(0x1fd)])return!![];return Game_Character[_0x2eca74(0x319)][_0x2eca74(0x49d)][_0x2eca74(0x1dc)](this);},VisuMZ['EventsMoveCore']['Game_Event_updateSelfMovement']=Game_Event['prototype'][_0x494efb(0x3bc)],Game_Event[_0x494efb(0x319)][_0x494efb(0x3bc)]=function(){const _0x422d50=_0x494efb;if(this['isPreventSelfMovement']())return;VisuMZ[_0x422d50(0x5f3)][_0x422d50(0x540)][_0x422d50(0x1dc)](this),this['isMoving']()&&VisuMZ['MoveAllSynchTargets'](this['_eventId']);},Game_Event[_0x494efb(0x319)]['isPreventSelfMovement']=function(){const _0x13100a=_0x494efb,_0x436686=VisuMZ[_0x13100a(0x5f3)][_0x13100a(0x18c)]['Movement'];if($gameMap[_0x13100a(0x1a6)]()&&_0x436686['StopAutoMoveEvents'])return!![];if($gameMessage[_0x13100a(0x5e2)]()&&_0x436686[_0x13100a(0x2d6)])return!![];if(!$gameSystem[_0x13100a(0x51d)]())return!![];if(this[_0x13100a(0x51b)]()>=0x0)return!![];if(!SceneManager[_0x13100a(0x163)][_0x13100a(0x300)])return!![];return![];},Game_Event[_0x494efb(0x319)]['updateShadowChanges']=function(){const _0x21a88e=_0x494efb,_0x55652e=SceneManager[_0x21a88e(0x163)][_0x21a88e(0x38e)];if(_0x55652e){const _0x3876cf=_0x55652e[_0x21a88e(0x4a9)](this);_0x3876cf&&_0x3876cf['_shadowSprite']&&_0x3876cf[_0x21a88e(0x50a)][_0x21a88e(0x31b)]!==this[_0x21a88e(0x591)]()&&(_0x3876cf[_0x21a88e(0x50a)][_0x21a88e(0x31b)]=this[_0x21a88e(0x591)](),_0x3876cf[_0x21a88e(0x50a)][_0x21a88e(0x1c6)]=ImageManager[_0x21a88e(0x320)](_0x3876cf[_0x21a88e(0x50a)]['_filename']));}},Game_Event[_0x494efb(0x319)][_0x494efb(0x591)]=function(){const _0x36e41e=_0x494efb;return this[_0x36e41e(0x1b9)][_0x36e41e(0x1b0)];},Game_Event['prototype'][_0x494efb(0x3b8)]=function(){const _0x3ce4ff=_0x494efb;if(!this[_0x3ce4ff(0x1b9)][_0x3ce4ff(0x4fd)])return![];if($gamePlayer[_0x3ce4ff(0x27d)])return![];return Game_CharacterBase[_0x3ce4ff(0x319)][_0x3ce4ff(0x3b8)][_0x3ce4ff(0x1dc)](this);},Game_Event[_0x494efb(0x319)]['labelWindowText']=function(){const _0x50b3f1=_0x494efb;return this['_labelWindow'][_0x50b3f1(0x168)];},Game_Event[_0x494efb(0x319)][_0x494efb(0x25b)]=function(){const _0x495e02=_0x494efb;return this['_labelWindow'][_0x495e02(0x331)]??VisuMZ[_0x495e02(0x5f3)]['Settings'][_0x495e02(0x3ee)][_0x495e02(0x422)];},Game_Event[_0x494efb(0x319)][_0x494efb(0x587)]=function(){const _0x1cc50c=_0x494efb;return this[_0x1cc50c(0x2c9)][_0x1cc50c(0x194)]??VisuMZ[_0x1cc50c(0x5f3)]['Settings'][_0x1cc50c(0x3ee)][_0x1cc50c(0x5ef)]??_0x1cc50c(0x297);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x560)]=function(_0x2b0a6f){const _0x29f2fa=_0x494efb,_0x9130cd=_0x2b0a6f[_0x29f2fa(0x587)](),_0x579c59=_0x2b0a6f['labelWindowRange']();return $gameMap[_0x29f2fa(0x5f7)]($gamePlayer['x'],$gamePlayer['y'],_0x2b0a6f,_0x9130cd,_0x579c59);},Game_Event[_0x494efb(0x319)][_0x494efb(0x2ec)]=function(_0x36d206,_0x5a4610,_0x224139){const _0x5a98b5=_0x494efb;if(this[_0x5a98b5(0x596)]())return this[_0x5a98b5(0x494)](_0x36d206,_0x5a4610,_0x224139);if($gameMap[_0x5a98b5(0x24e)](_0x36d206,_0x5a4610,_0x224139,_0x5a98b5(0x115)))return!![];if($gameMap['isRegionForbidPass'](_0x36d206,_0x5a4610,_0x224139,_0x5a98b5(0x115)))return![];return Game_Character[_0x5a98b5(0x319)]['isMapPassable'][_0x5a98b5(0x1dc)](this,_0x36d206,_0x5a4610,_0x224139);},Game_Event[_0x494efb(0x319)][_0x494efb(0x596)]=function(){const _0x1f3fe3=_0x494efb;if(this[_0x1f3fe3(0x3a2)]===undefined)this[_0x1f3fe3(0x3db)]();return this[_0x1f3fe3(0x3a2)]['length']>0x0;},Game_Event[_0x494efb(0x319)]['isMoveOnlyRegionPassable']=function(_0x3530e5,_0x17051e,_0x5b94e0){const _0x3ad227=_0x494efb,_0x5c99b6=$gameMap[_0x3ad227(0x412)](_0x3530e5,_0x5b94e0),_0x2706aa=$gameMap['roundYWithDirection'](_0x17051e,_0x5b94e0),_0x74b517=$gameMap['regionId'](_0x5c99b6,_0x2706aa);return this[_0x3ad227(0x3a2)]['includes'](_0x74b517);},VisuMZ['EventsMoveCore']['Game_Event_findProperPageIndex']=Game_Event[_0x494efb(0x319)][_0x494efb(0x1d2)],Game_Event[_0x494efb(0x319)]['findProperPageIndex']=function(){const _0xbc698a=_0x494efb;if(this[_0xbc698a(0x115)]()&&!$gameTemp[_0xbc698a(0x1e5)]()){if(this[_0xbc698a(0x115)]()[_0xbc698a(0x3f7)][_0xbc698a(0x4f2)](/<(?:PLAYTEST|PLAY TEST)>/i))return-0x1;}return this['_advancedSwitchVariable']=![],this[_0xbc698a(0x1df)]=![],this[_0xbc698a(0x115)]()?VisuMZ[_0xbc698a(0x5f3)][_0xbc698a(0x5b2)]['call'](this):-0x1;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x5c9)]=Game_Event[_0x494efb(0x319)]['meetsConditions'],Game_Event['prototype'][_0x494efb(0x2e9)]=function(_0x346718){const _0x17e32f=_0x494efb;this[_0x17e32f(0x245)](_0x346718),$gameTemp[_0x17e32f(0x5fb)](this);const _0x3a62ae=VisuMZ[_0x17e32f(0x5f3)][_0x17e32f(0x5c9)][_0x17e32f(0x1dc)](this,_0x346718);return $gameTemp[_0x17e32f(0x250)](),_0x3a62ae;},Game_Event['prototype'][_0x494efb(0x16c)]=function(){return this['_advancedSwitchVariable'];},Game_Event[_0x494efb(0x319)]['checkAdvancedSwitchVariablePresent']=function(_0x405649){const _0x36d195=_0x494efb,_0x72e621=_0x405649[_0x36d195(0x21f)];if(_0x72e621[_0x36d195(0x4dc)]&&DataManager[_0x36d195(0x473)](_0x72e621[_0x36d195(0x14e)]))this[_0x36d195(0x535)]=!![];else{if(_0x72e621[_0x36d195(0x37f)]&&DataManager[_0x36d195(0x473)](_0x72e621[_0x36d195(0x113)]))this[_0x36d195(0x535)]=!![];else _0x72e621[_0x36d195(0x563)]&&DataManager[_0x36d195(0x3a7)](_0x72e621[_0x36d195(0x1f7)])&&(this[_0x36d195(0x535)]=!![]);}},Game_Event[_0x494efb(0x319)][_0x494efb(0x3a9)]=function(){const _0x35bfc8=_0x494efb;if(this[_0x35bfc8(0x51a)])return![];return this[_0x35bfc8(0x24b)];},Game_Event[_0x494efb(0x319)]['onClickTrigger']=function(){const _0x521fb8=_0x494efb;$gameTemp[_0x521fb8(0x1fa)](),this[_0x521fb8(0x389)]();},Game_Event[_0x494efb(0x319)]['pos']=function(_0x173b03,_0x1759ac){const _0x36e69d=_0x494efb;return this[_0x36e69d(0x1d7)]?this['posEventsMoveCore'](_0x173b03,_0x1759ac):Game_Character[_0x36e69d(0x319)][_0x36e69d(0x4b7)]['call'](this,_0x173b03,_0x1759ac);},Game_Event[_0x494efb(0x319)][_0x494efb(0x2c1)]=function(_0x3dfccf,_0x580e9f){const _0x3d1fdb=_0x494efb;var _0x34dbfd=this['x']-this[_0x3d1fdb(0x1d7)][_0x3d1fdb(0x258)],_0x3011c6=this['x']+this[_0x3d1fdb(0x1d7)][_0x3d1fdb(0x490)],_0x5cb6d4=this['y']-this[_0x3d1fdb(0x1d7)]['up'],_0xb2a739=this['y']+this[_0x3d1fdb(0x1d7)][_0x3d1fdb(0x4ed)];return _0x34dbfd<=_0x3dfccf&&_0x3dfccf<=_0x3011c6&&_0x5cb6d4<=_0x580e9f&&_0x580e9f<=_0xb2a739;},VisuMZ[_0x494efb(0x5f3)]['Game_Event_canPass']=Game_Event[_0x494efb(0x319)][_0x494efb(0x45c)],Game_Event[_0x494efb(0x319)][_0x494efb(0x45c)]=function(_0x4a015a,_0x561a29,_0xebcfd5){const _0x13c33c=_0x494efb;for(let _0x149b46=-this[_0x13c33c(0x1d7)][_0x13c33c(0x258)];_0x149b46<=this[_0x13c33c(0x1d7)][_0x13c33c(0x490)];_0x149b46++){for(let _0x2b026a=-this[_0x13c33c(0x1d7)]['up'];_0x2b026a<=this[_0x13c33c(0x1d7)][_0x13c33c(0x4ed)];_0x2b026a++){if(!Game_Character['prototype'][_0x13c33c(0x45c)][_0x13c33c(0x1dc)](this,_0x4a015a+_0x149b46,_0x561a29+_0x2b026a,_0xebcfd5))return![];}}return!![];},Game_Event[_0x494efb(0x319)]['isCollidedWithEvents']=function(_0x59a1,_0x1ac058){const _0x226808=_0x494efb;if(Imported['VisuMZ_0_CoreEngine']&&this['isSmartEventCollisionOn']())return this[_0x226808(0x53b)](_0x59a1,_0x1ac058);else{const _0xdaefdb=$gameMap['eventsXyNt'](_0x59a1,_0x1ac058)[_0x226808(0x415)](_0x4352b6=>_0x4352b6!==this);return _0xdaefdb[_0x226808(0x2df)]>0x0;}},Game_Event[_0x494efb(0x319)][_0x494efb(0x53b)]=function(_0x33499c,_0x28432d){const _0x437fbc=_0x494efb;if(!this[_0x437fbc(0x2fc)]())return![];else{const _0xf72b50=$gameMap[_0x437fbc(0x421)](_0x33499c,_0x28432d)[_0x437fbc(0x415)](_0x2105ec=>_0x2105ec!==this&&_0x2105ec['isNormalPriority']());return _0xf72b50[_0x437fbc(0x2df)]>0x0;}},Game_Event[_0x494efb(0x319)][_0x494efb(0x230)]=function(){const _0x22ae99=_0x494efb;if(!this[_0x22ae99(0x583)])return'none';return this[_0x22ae99(0x583)]['type']||_0x22ae99(0x2c7);},Game_Event[_0x494efb(0x319)]['activationProximityDistance']=function(){const _0x27e004=_0x494efb;if(!this[_0x27e004(0x583)])return 0x0;return this[_0x27e004(0x583)][_0x27e004(0x2e4)]||0x0;},Game_Event[_0x494efb(0x319)][_0x494efb(0x26a)]=function(){const _0xf9213b=_0x494efb;if(!this[_0xf9213b(0x583)])return[];return this[_0xf9213b(0x583)][_0xf9213b(0x4a0)]||[];},Game_Event[_0x494efb(0x319)][_0x494efb(0x152)]=function(){const _0x290033=_0x494efb;Game_Character[_0x290033(0x319)][_0x290033(0x152)][_0x290033(0x1dc)](this);if(['none','region'][_0x290033(0x568)](this[_0x290033(0x230)]()))return;$gamePlayer[_0x290033(0x5fa)]([0x2]);},Game_Event['prototype'][_0x494efb(0x5d3)]=function(){const _0x56788e=_0x494efb,_0x3d7897=Math[_0x56788e(0x433)]($gameMap[_0x56788e(0x1dd)]),_0xa212b9=_0x3d7897+Math[_0x56788e(0x2eb)]($gameMap[_0x56788e(0x5f4)]())-0x1,_0x49484b=Math[_0x56788e(0x433)]($gameMap['_displayY']),_0x4f42ce=_0x49484b+Math['ceil']($gameMap[_0x56788e(0x55c)]())-0x1;return this['x']>=_0x3d7897&&this['x']<=_0xa212b9&&this['y']>=_0x49484b&&this['y']<=_0x4f42ce;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x47e)]=Game_Event[_0x494efb(0x319)]['checkEventTriggerAuto'],Game_Event[_0x494efb(0x319)][_0x494efb(0x34c)]=function(){const _0x43d493=_0x494efb;if(this[_0x43d493(0x570)]||this[_0x43d493(0x12a)]){if(this[_0x43d493(0x5d3)]()){if(!this[_0x43d493(0x3ca)]){this[_0x43d493(0x3ca)]=!![];if(this[_0x43d493(0x570)])this[_0x43d493(0x389)]();else this[_0x43d493(0x12a)]&&(!this[_0x43d493(0x264)]&&(this[_0x43d493(0x264)]=new Game_Interpreter()),this['_interpreter'][_0x43d493(0x444)](this['list'](),this[_0x43d493(0x3ea)]));}return;}else{this['_screenActivated']=![];return;}}if(this[_0x43d493(0x5e4)]!==0x3)return;if(this[_0x43d493(0x5ba)])return;if(!this[_0x43d493(0x1af)](![]))return;if(!this[_0x43d493(0x2ad)](![]))return;VisuMZ[_0x43d493(0x5f3)][_0x43d493(0x47e)][_0x43d493(0x1dc)](this);},VisuMZ['EventsMoveCore'][_0x494efb(0x2bf)]=Game_Event[_0x494efb(0x319)][_0x494efb(0x133)],Game_Event[_0x494efb(0x319)][_0x494efb(0x133)]=function(){const _0x1e0eab=_0x494efb;if(!this[_0x1e0eab(0x264)])return;if(!this[_0x1e0eab(0x1af)](!![]))return;if(!this[_0x1e0eab(0x2ad)](!![]))return;if(this[_0x1e0eab(0x264)]&&!this['_interpreter'][_0x1e0eab(0x59f)]()&&this[_0x1e0eab(0x12a)]){!this[_0x1e0eab(0x269)]&&(this[_0x1e0eab(0x3ca)]=![]);return;}VisuMZ['EventsMoveCore'][_0x1e0eab(0x2bf)]['call'](this);},Game_Event[_0x494efb(0x319)]['checkRegionEventTrigger']=function(_0x1092e3){const _0x3542a1=_0x494efb;if(!_0x1092e3&&$gameMap[_0x3542a1(0x1a6)]())return![];if(!_0x1092e3&&$gameMap[_0x3542a1(0x3bf)]())return![];if(this['activationRegionList']()<=0x0)return!![];return $gamePlayer[_0x3542a1(0x25d)](this);},Game_Event[_0x494efb(0x319)][_0x494efb(0x2ad)]=function(_0x514416){const _0x524f65=_0x494efb;if(!_0x514416&&$gameMap[_0x524f65(0x1a6)]())return![];if(!_0x514416&&$gameMap[_0x524f65(0x3bf)]())return![];if([_0x524f65(0x2c7),_0x524f65(0x172)][_0x524f65(0x568)](this[_0x524f65(0x230)]()))return!![];return $gamePlayer[_0x524f65(0x562)](this);},Game_Event[_0x494efb(0x319)][_0x494efb(0x4b0)]=function(_0x2bde96){const _0x2be00f=_0x494efb,_0x2c0e53=_0x2bde96?this[_0x2be00f(0x5ac)]:this[_0x2be00f(0x5ca)];return _0x2c0e53?_0x2c0e53['type']:_0x2be00f(0x2c7);},Game_Event['prototype'][_0x494efb(0x4ca)]=function(_0x4bd216){const _0x33b6ed=_0x494efb,_0x3898b5=_0x4bd216?this[_0x33b6ed(0x5ac)]:this[_0x33b6ed(0x5ca)];return _0x3898b5?_0x3898b5[_0x33b6ed(0x2e4)]:0x0;},VisuMZ[_0x494efb(0x19f)]=function(_0x1622fb){const _0x5d6264=_0x494efb;for(const _0x25d80f of $gameMap[_0x5d6264(0x598)]()){if(!_0x25d80f)continue;_0x25d80f['moveSynchTarget']()===_0x1622fb&&_0x25d80f['updateMoveSynch']();}},VisuMZ[_0x494efb(0x397)]=function(_0x59c857){const _0xe5e6ef=_0x494efb;if(_0x59c857===0x0)return $gamePlayer;return $gameMap[_0xe5e6ef(0x115)](_0x59c857);},Game_CharacterBase['prototype']['updateMoveSynchDirection']=function(){},Game_Event[_0x494efb(0x319)][_0x494efb(0x566)]=function(){const _0x30d867=_0x494efb;VisuMZ[_0x30d867(0x126)](this[_0x30d867(0x3ea)]);},VisuMZ['FaceSynchAllSynchTargets']=function(_0xedeb93){const _0x552a0e=_0x494efb;for(const _0x289d5e of $gameMap[_0x552a0e(0x598)]()){if(!_0x289d5e)continue;_0x289d5e[_0x552a0e(0x51b)]()===_0xedeb93&&_0x289d5e[_0x552a0e(0x1c1)]();}},Game_Event[_0x494efb(0x319)]['moveSynchTarget']=function(){const _0x3f1cfa=_0x494efb;return this['_moveSynch'][_0x3f1cfa(0x5b4)];},Game_Event[_0x494efb(0x319)][_0x494efb(0x3e0)]=function(){const _0x3ba781=_0x494efb;return this['_moveSynch'][_0x3ba781(0x30e)];},Game_Event[_0x494efb(0x319)]['realMoveSpeed']=function(){const _0x29a89c=_0x494efb;if(this[_0x29a89c(0x51b)]()>=0x0){const _0x348bda=VisuMZ['GetMoveSynchTarget'](this['moveSynchTarget']());if(_0x348bda)return _0x348bda['realMoveSpeed']();}return Game_Character[_0x29a89c(0x319)][_0x29a89c(0x270)][_0x29a89c(0x1dc)](this);},Game_Event[_0x494efb(0x319)][_0x494efb(0x5c3)]=function(){const _0x415749=_0x494efb;this[_0x415749(0x3a0)][_0x415749(0x586)]=this[_0x415749(0x3a0)]['timer']||0x0,this['_moveSynch'][_0x415749(0x586)]--;if(this[_0x415749(0x3a0)][_0x415749(0x586)]>0x0)return;this[_0x415749(0x3a0)][_0x415749(0x586)]=this[_0x415749(0x3a0)][_0x415749(0x603)],this['processMoveSynch']();},Game_Event[_0x494efb(0x319)][_0x494efb(0x1d6)]=function(_0x18b33a){const _0x3e7801=_0x494efb;if(this[_0x3e7801(0x51b)]()>=0x0){const _0x24cab6=VisuMZ[_0x3e7801(0x397)](this[_0x3e7801(0x51b)]());if(_0x24cab6){const _0x39b358=$gameMap[_0x3e7801(0x2e4)](this[_0x3e7801(0x441)],this[_0x3e7801(0x384)],_0x24cab6['_realX'],_0x24cab6[_0x3e7801(0x384)])-0x1,_0x423399=Math[_0x3e7801(0x5f1)]($gameMap['tileWidth'](),$gameMap[_0x3e7801(0x5a9)]()),_0x2c8877=this[_0x3e7801(0x3a0)]['opacityDelta']||0x0;_0x18b33a-=Math[_0x3e7801(0x214)](0x0,_0x39b358)*_0x423399*_0x2c8877;}}return _0x18b33a;},Game_Event['prototype'][_0x494efb(0x16a)]=function(){const _0x523d0c=_0x494efb;switch(this[_0x523d0c(0x3e0)]()){case _0x523d0c(0x5be):this[_0x523d0c(0x248)]();break;case _0x523d0c(0x3a5):this['processMoveSynchApproach']();break;case _0x523d0c(0x49f):this[_0x523d0c(0x5c6)]();break;case _0x523d0c(0x56d):this['processMoveSynchCustom']();break;case _0x523d0c(0x508):case _0x523d0c(0x519):this['processMoveSynchMimic']();break;case'reverse\x20mimic':case _0x523d0c(0x432):this['processMoveSynchReverseMimic']();break;case _0x523d0c(0x487):case _0x523d0c(0x52c):case'mirror\x20horz':case'horz\x20mirror':this['processMoveSynchMirrorHorz']();break;case _0x523d0c(0x39a):case _0x523d0c(0x243):case _0x523d0c(0x3d5):case _0x523d0c(0x402):this[_0x523d0c(0x2be)]();break;default:this[_0x523d0c(0x248)]();break;}this['update']();},Game_Event[_0x494efb(0x319)]['processMoveSynchRandom']=function(){const _0x46d1da=_0x494efb,_0x537559=[0x2,0x4,0x6,0x8];$gameMap[_0x46d1da(0x151)]()&&_0x537559[_0x46d1da(0x436)](0x1,0x3,0x7,0x9);const _0x5b11ec=[];for(const _0x3c15b6 of _0x537559){if(this[_0x46d1da(0x45c)](this['x'],this['y'],_0x3c15b6))_0x5b11ec[_0x46d1da(0x436)](_0x3c15b6);}if(_0x5b11ec[_0x46d1da(0x2df)]>0x0){const _0x5b6406=_0x5b11ec[Math['randomInt'](_0x5b11ec[_0x46d1da(0x2df)])];this['executeMoveDir8'](_0x5b6406);}},Game_Event['prototype'][_0x494efb(0x1b2)]=function(){const _0x30952f=_0x494efb,_0x3b2a1c=VisuMZ['GetMoveSynchTarget'](this[_0x30952f(0x51b)]());this[_0x30952f(0x143)](_0x3b2a1c);},Game_Event[_0x494efb(0x319)]['processMoveSynchAway']=function(){const _0x34f460=_0x494efb,_0x22eeea=VisuMZ[_0x34f460(0x397)](this[_0x34f460(0x51b)]());this[_0x34f460(0x2f4)](_0x22eeea);},Game_Event[_0x494efb(0x319)][_0x494efb(0x13b)]=function(){const _0x44c821=_0x494efb;this[_0x44c821(0x44c)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x341)]=function(){const _0x3d3900=_0x494efb,_0x1ce472=VisuMZ[_0x3d3900(0x397)](this['moveSynchTarget']());this[_0x3d3900(0x3de)](_0x1ce472[_0x3d3900(0x212)]());},Game_Event[_0x494efb(0x319)]['processMoveSynchReverseMimic']=function(){const _0x2f55bb=_0x494efb,_0x4998f5=VisuMZ['GetMoveSynchTarget'](this[_0x2f55bb(0x51b)]());this[_0x2f55bb(0x3de)](this[_0x2f55bb(0x3ba)](_0x4998f5[_0x2f55bb(0x212)]()));},Game_Event[_0x494efb(0x319)][_0x494efb(0x34a)]=function(){const _0x2cfeb5=_0x494efb,_0x2b7619=VisuMZ[_0x2cfeb5(0x397)](this[_0x2cfeb5(0x51b)]()),_0xeaae50=[0x0,0x7,0x8,0x9,0x4,0x0,0x6,0x1,0x2,0x3][_0x2b7619[_0x2cfeb5(0x212)]()];this[_0x2cfeb5(0x3de)](_0xeaae50);},Game_Event['prototype'][_0x494efb(0x2be)]=function(){const _0x180db9=_0x494efb,_0x58bdb9=VisuMZ['GetMoveSynchTarget'](this[_0x180db9(0x51b)]()),_0x172f3d=[0x0,0x3,0x2,0x1,0x6,0x0,0x4,0x9,0x8,0x7][_0x58bdb9[_0x180db9(0x212)]()];this[_0x180db9(0x3de)](_0x172f3d);},Game_Event[_0x494efb(0x319)][_0x494efb(0x1c1)]=function(){const _0x27d2d7=_0x494efb,_0x890b1c=VisuMZ['GetMoveSynchTarget'](this['moveSynchTarget']()),_0x6e290a=_0x890b1c[_0x27d2d7(0x27b)]();switch(this[_0x27d2d7(0x3e0)]()){case _0x27d2d7(0x508):case _0x27d2d7(0x519):this['setDirection'](_0x6e290a);break;case _0x27d2d7(0x5e1):case _0x27d2d7(0x432):this[_0x27d2d7(0x1ca)](this[_0x27d2d7(0x3ba)](_0x6e290a));break;case _0x27d2d7(0x487):case _0x27d2d7(0x52c):case'mirror\x20horz':case _0x27d2d7(0x193):this[_0x27d2d7(0x1ca)]([0x0,0x7,0x8,0x9,0x4,0x0,0x6,0x1,0x2,0x3][_0x6e290a]);break;case _0x27d2d7(0x39a):case _0x27d2d7(0x243):case _0x27d2d7(0x3d5):case'vert\x20mirror':this[_0x27d2d7(0x1ca)]([0x0,0x3,0x2,0x1,0x6,0x0,0x4,0x9,0x8,0x7][_0x6e290a]);break;default:return;}this[_0x27d2d7(0x38c)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x2ac)]=function(){const _0x2672cf=_0x494efb,_0x343c3a=$gameSystem['getSavedEventLocation'](this);if(!_0x343c3a)return;this[_0x2672cf(0x548)](_0x343c3a['x'],_0x343c3a['y']),this[_0x2672cf(0x30f)](),this[_0x2672cf(0x1ca)](_0x343c3a[_0x2672cf(0x27b)]),this['_pageIndex']===_0x343c3a['pageIndex']&&(this[_0x2672cf(0x38d)]=_0x343c3a['moveRouteIndex']);},VisuMZ['EventsMoveCore'][_0x494efb(0x145)]=Game_Event[_0x494efb(0x319)][_0x494efb(0x38c)],Game_Event[_0x494efb(0x319)][_0x494efb(0x38c)]=function(){const _0x391791=_0x494efb;VisuMZ[_0x391791(0x5f3)][_0x391791(0x145)][_0x391791(0x1dc)](this),!Utils[_0x391791(0x581)]()&&this[_0x391791(0x240)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x1d1)]=function(){const _0x2f0413=_0x494efb;Game_Character[_0x2f0413(0x319)][_0x2f0413(0x1d1)][_0x2f0413(0x1dc)](this),this[_0x2f0413(0x25f)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x1c0)]=function(){const _0x3a0046=_0x494efb;if($gameMap[_0x3a0046(0x605)]())return!![];return this[_0x3a0046(0x373)];},Game_Event[_0x494efb(0x319)]['autosaveEventLocation']=function(){const _0xe37dc1=_0x494efb;if(!this['isSaveEventLocation']())return;this[_0xe37dc1(0x26e)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x26e)]=function(){const _0x1fc513=_0x494efb;this[_0x1fc513(0x3c1)]=!![];},Game_Event['prototype'][_0x494efb(0x240)]=function(){const _0x200113=_0x494efb;this[_0x200113(0x3c1)]&&this[_0x200113(0x4ac)]();},Game_Event[_0x494efb(0x319)][_0x494efb(0x4ac)]=function(){this['_requestSaveEventLocation']=![],$gameSystem['saveEventLocation'](this);},Game_Event[_0x494efb(0x319)]['deleteEventLocation']=function(){const _0x5e89c0=_0x494efb;$gameSystem[_0x5e89c0(0x403)](this);},Game_Event[_0x494efb(0x319)][_0x494efb(0x524)]=function(){const _0x203587=_0x494efb;return $gameSystem[_0x203587(0x524)](this)?Game_Character[_0x203587(0x319)]['getEventIconData'][_0x203587(0x1dc)](this):{'iconIndex':0x0,'bufferX':settings[_0x203587(0x1e0)]['BufferX'],'bufferY':settings[_0x203587(0x1e0)][_0x203587(0x5d7)],'blendMode':settings[_0x203587(0x1e0)][_0x203587(0x18a)]};},Game_Event[_0x494efb(0x319)][_0x494efb(0x48d)]=function(){const _0x114dc4=_0x494efb;return this[_0x114dc4(0x1df)];},VisuMZ['EventsMoveCore'][_0x494efb(0x302)]=Game_Event[_0x494efb(0x319)][_0x494efb(0x2e9)],Game_Event[_0x494efb(0x319)][_0x494efb(0x2e9)]=function(_0x568a13){const _0x22f066=_0x494efb,_0x591410=VisuMZ[_0x22f066(0x5f3)]['Game_Event_meetsConditionsCPC'][_0x22f066(0x1dc)](this,_0x568a13);if(!_0x591410)return![];return this['meetsCPC'](_0x568a13);},Game_Event[_0x494efb(0x319)][_0x494efb(0x2db)]=function(_0x308944){const _0x3605f1=_0x494efb;VisuMZ[_0x3605f1(0x5f3)][_0x3605f1(0x408)][_0x3605f1(0x363)](_0x308944),this['_CPCs']=_0x308944[_0x3605f1(0x471)][_0x3605f1(0x2df)]>0x0;_0x308944[_0x3605f1(0x471)]===undefined&&VisuMZ[_0x3605f1(0x5f3)][_0x3605f1(0x408)][_0x3605f1(0x363)](_0x308944);if(_0x308944['CPC'][_0x3605f1(0x2df)]>0x0)return $gameMap[_0x3605f1(0x115)](this['_eventId'])&&VisuMZ[_0x3605f1(0x5f3)][_0x3605f1(0x408)][_0x3605f1(0x5a8)](_0x308944[_0x3605f1(0x471)],this[_0x3605f1(0x3ea)]);return!![];},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x36f)]=Game_Troop[_0x494efb(0x319)][_0x494efb(0x2e9)],Game_Troop[_0x494efb(0x319)][_0x494efb(0x2e9)]=function(_0x15a2ce){const _0x52e643=_0x494efb;var _0xda17de=VisuMZ[_0x52e643(0x5f3)][_0x52e643(0x36f)][_0x52e643(0x1dc)](this,_0x15a2ce);return _0xda17de&&this[_0x52e643(0x4af)](_0x15a2ce);},Game_Troop[_0x494efb(0x319)][_0x494efb(0x4af)]=function(_0x743f91){const _0x4601c4=_0x494efb;_0x743f91['CPC']===undefined&&VisuMZ[_0x4601c4(0x5f3)][_0x4601c4(0x408)][_0x4601c4(0x363)](_0x743f91);if(_0x743f91[_0x4601c4(0x471)]['length']>0x0)return VisuMZ['EventsMoveCore'][_0x4601c4(0x408)][_0x4601c4(0x5a8)](_0x743f91[_0x4601c4(0x471)],0x0);return!![];},VisuMZ['EventsMoveCore'][_0x494efb(0x3f3)]=Game_Event[_0x494efb(0x319)][_0x494efb(0x2b0)],Game_Event['prototype'][_0x494efb(0x2b0)]=function(_0x184d76,_0x2fdd5f){const _0x2f3bfc=_0x494efb;if(this['_checkRelocateNotetag']){const _0x451106=this[_0x2f3bfc(0x115)]()[_0x2f3bfc(0x3f7)]||'';if(_0x451106[_0x2f3bfc(0x4f2)](/<(?:LOCATION|START|START LOCATION):[ ](.*?)>/i)){const _0x245530=String(RegExp['$1'])[_0x2f3bfc(0x608)](',')[_0x2f3bfc(0x4f7)](_0x2cc3cc=>Number(_0x2cc3cc));_0x184d76+=Number(_0x245530[0x0]||0x0)||0x0,_0x2fdd5f+=Number(_0x245530[0x1]||0x0)||0x0;}_0x451106['match'](/<(?:LOCATION|START|START LOCATION) X:[ ](.*?)>/i)&&(_0x184d76+=Number(RegExp['$1'])),_0x451106[_0x2f3bfc(0x4f2)](/<(?:LOCATION|START|START LOCATION) Y:[ ](.*?)>/i)&&(_0x2fdd5f+=Number(RegExp['$1']));}VisuMZ[_0x2f3bfc(0x5f3)][_0x2f3bfc(0x3f3)][_0x2f3bfc(0x1dc)](this,_0x184d76,_0x2fdd5f),this['_randomHomeX']=_0x184d76,this[_0x2f3bfc(0x5a3)]=_0x2fdd5f,this[_0x2f3bfc(0x25f)]();},VisuMZ[_0x494efb(0x5f3)]['Game_Event_moveTypeRandom']=Game_Event[_0x494efb(0x319)][_0x494efb(0x275)],Game_Event['prototype'][_0x494efb(0x275)]=function(){const _0x4f2e04=_0x494efb,_0x38aa90=$gameMap[_0x4f2e04(0x2e4)](this['x'],this['y'],this[_0x4f2e04(0x159)],this[_0x4f2e04(0x5a3)]),_0x560908=_0x38aa90*(this[_0x4f2e04(0x4ea)]||0x0);Math[_0x4f2e04(0x5be)]()>=_0x560908?VisuMZ[_0x4f2e04(0x5f3)][_0x4f2e04(0x33b)][_0x4f2e04(0x1dc)](this):this[_0x4f2e04(0x523)]();},Game_Event[_0x494efb(0x319)]['moveBackToRandomHome']=function(){const _0x121376=_0x494efb,_0x58caf1=this[_0x121376(0x1c9)](this[_0x121376(0x159)]),_0x369a42=this['deltaYFrom'](this[_0x121376(0x5a3)]);if(Math[_0x121376(0x43c)](_0x58caf1)>Math[_0x121376(0x43c)](_0x369a42))this['moveStraight'](_0x58caf1>0x0?0x4:0x6),!this[_0x121376(0x538)]()&&_0x369a42!==0x0&&this[_0x121376(0x225)](_0x369a42>0x0?0x8:0x2);else _0x369a42!==0x0&&(this[_0x121376(0x225)](_0x369a42>0x0?0x8:0x2),!this[_0x121376(0x538)]()&&_0x58caf1!==0x0&&this[_0x121376(0x225)](_0x58caf1>0x0?0x4:0x6));},Game_CharacterBase['prototype'][_0x494efb(0x385)]=function(){const _0x5eceb5=_0x494efb;this[_0x5eceb5(0x3c9)]={'filename':'','type':'picture','blendMode':0x0,'maxSize':0x0,'offsetX':0x0,'offsetY':0x0,'scale':0x1};},Game_CharacterBase['prototype'][_0x494efb(0x271)]=function(){const _0x31879e=_0x494efb;if(this[_0x31879e(0x3c9)]===undefined)this[_0x31879e(0x385)]();return this[_0x31879e(0x3c9)];},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x2e8)]=function(){const _0x88258a=_0x494efb;return this[_0x88258a(0x271)]()[_0x88258a(0x1b0)]??'';},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x54f)]=function(){const _0x45d03b=_0x494efb;return this[_0x45d03b(0x271)]()[_0x45d03b(0x51e)]??_0x45d03b(0x51e);},Game_CharacterBase['prototype'][_0x494efb(0x1b3)]=function(){const _0x5d88de=_0x494efb;return this[_0x5d88de(0x271)]()[_0x5d88de(0x343)]??0x0;},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x1de)]=function(){const _0x2d2589=_0x494efb;return this[_0x2d2589(0x271)]()[_0x2d2589(0x503)]??0x0;},Game_CharacterBase['prototype']['attachPictureOffsetX']=function(){const _0x377148=_0x494efb;return this[_0x377148(0x271)]()[_0x377148(0x254)]??0x0;},Game_CharacterBase['prototype'][_0x494efb(0x1a7)]=function(){const _0x1c6813=_0x494efb;return this[_0x1c6813(0x271)]()[_0x1c6813(0x207)]??0x0;},Game_CharacterBase[_0x494efb(0x319)][_0x494efb(0x37c)]=function(){const _0x1292f7=_0x494efb;return this[_0x1292f7(0x271)]()[_0x1292f7(0x53a)]??0x1;},VisuMZ['EventsMoveCore'][_0x494efb(0x34b)]=Game_Interpreter['prototype'][_0x494efb(0x49c)],Game_Interpreter[_0x494efb(0x319)][_0x494efb(0x49c)]=function(){const _0x35dac3=_0x494efb;if(this[_0x35dac3(0x3ff)]===_0x35dac3(0x2e7)){if(window[this[_0x35dac3(0x361)]])this['_waitMode']='',this['startCallEvent']();else return!![];}else return VisuMZ[_0x35dac3(0x5f3)][_0x35dac3(0x34b)][_0x35dac3(0x1dc)](this);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x11f)]=Game_Interpreter[_0x494efb(0x319)][_0x494efb(0x54c)],Game_Interpreter['prototype'][_0x494efb(0x54c)]=function(){const _0x10f189=_0x494efb,_0x3c83fd=$gameMap&&this['_eventId']?$gameMap[_0x10f189(0x115)](this[_0x10f189(0x3ea)]):null;$gameTemp['registerSelfTarget'](_0x3c83fd);const _0xdabe9f=VisuMZ[_0x10f189(0x5f3)]['Game_Interpreter_executeCommand'][_0x10f189(0x1dc)](this);return $gameTemp[_0x10f189(0x250)](),_0xdabe9f;},VisuMZ['EventsMoveCore'][_0x494efb(0x5f8)]=Game_Interpreter[_0x494efb(0x319)][_0x494efb(0x416)],Game_Interpreter[_0x494efb(0x319)][_0x494efb(0x416)]=function(_0x4d5ca9){const _0x5b9adc=_0x494efb;return $gameTemp['setLastPluginCommandInterpreter'](this),VisuMZ[_0x5b9adc(0x5f3)]['Game_Interpreter_PluginCommand'][_0x5b9adc(0x1dc)](this,_0x4d5ca9);},Game_Interpreter[_0x494efb(0x319)][_0x494efb(0x2f9)]=function(_0x33cdf4){const _0x31474d=_0x494efb;this['_callEventData']=_0x33cdf4;const _0xb23fc=_0x31474d(0x140)['format'](_0x33cdf4[_0x31474d(0x480)][_0x31474d(0x4a2)](0x3));this[_0x31474d(0x361)]=_0x31474d(0x599)+Graphics[_0x31474d(0x550)]+'_'+this[_0x31474d(0x1f9)](),DataManager[_0x31474d(0x506)](this[_0x31474d(0x361)],_0xb23fc),window[this[_0x31474d(0x361)]]?this[_0x31474d(0x23d)]():this[_0x31474d(0x3a4)](_0x31474d(0x2e7));},Game_Interpreter[_0x494efb(0x319)][_0x494efb(0x23d)]=function(){const _0x3c7144=_0x494efb,_0x3d9f2a=this[_0x3c7144(0x371)],_0x15d4fd=window[this[_0x3c7144(0x361)]],_0x3dd26b=_0x15d4fd[_0x3c7144(0x598)][_0x3d9f2a[_0x3c7144(0x1f9)]];if(_0x3dd26b&&_0x3dd26b['pages'][_0x3d9f2a[_0x3c7144(0x3ec)]-0x1]){const _0x38ed48=_0x3dd26b[_0x3c7144(0x4bc)][_0x3d9f2a['pageId']-0x1][_0x3c7144(0x3a8)];this['setupChild'](_0x38ed48,this['eventId']());}window[this[_0x3c7144(0x361)]]=undefined,this[_0x3c7144(0x361)]=undefined,this[_0x3c7144(0x371)]=undefined;};function Game_CPCInterpreter(){const _0x27f6d1=_0x494efb;this[_0x27f6d1(0x4b9)][_0x27f6d1(0x5e8)](this,arguments);};Game_CPCInterpreter[_0x494efb(0x319)]=Object[_0x494efb(0x427)](Game_Interpreter['prototype']),Game_CPCInterpreter[_0x494efb(0x319)]['constructor']=Game_CPCInterpreter,Game_CPCInterpreter['prototype'][_0x494efb(0x22c)]=function(){const _0x512d83=_0x494efb;Game_Interpreter[_0x512d83(0x319)][_0x512d83(0x22c)][_0x512d83(0x1dc)](this),this['_cpc']=![];},Game_CPCInterpreter['prototype'][_0x494efb(0x39c)]=function(){const _0x55ca9c=_0x494efb;while(this['isRunning']()){this[_0x55ca9c(0x54c)]();}},Game_CPCInterpreter[_0x494efb(0x319)][_0x494efb(0x49e)]=function(_0x35a34b){while(this['isRunning']()){this['executeCommandCommonEvent'](_0x35a34b);}},Game_CPCInterpreter[_0x494efb(0x319)][_0x494efb(0x169)]=function(_0x4aa676){const _0x2db895=_0x494efb,_0x3e2638=_0x4aa676;$gameTemp[_0x2db895(0x5fb)](_0x3e2638);const _0x195371=VisuMZ[_0x2db895(0x5f3)][_0x2db895(0x11f)][_0x2db895(0x1dc)](this);return $gameTemp[_0x2db895(0x250)](),_0x195371;},Game_CPCInterpreter[_0x494efb(0x319)][_0x494efb(0x42d)]=function(_0x453c81){const _0x14189c=_0x494efb;return Game_Interpreter[_0x14189c(0x319)]['command108'][_0x14189c(0x1dc)](this,_0x453c81),this[_0x14189c(0x2de)][_0x14189c(0x277)](_0x31a36d=>_0x31a36d[_0x14189c(0x4f2)](/<(?:CONDITION|CONDITIONS) MET>/i))&&(this['_cpc']=!![]),!![];},VisuMZ['EventsMoveCore'][_0x494efb(0x25a)]=Scene_Map[_0x494efb(0x319)][_0x494efb(0x462)],Scene_Map[_0x494efb(0x319)][_0x494efb(0x462)]=function(){const _0x9a6a54=_0x494efb;VisuMZ[_0x9a6a54(0x5f3)]['Scene_Map_startEncounterEffect'][_0x9a6a54(0x1dc)](this),this[_0x9a6a54(0x38e)][_0x9a6a54(0x5d6)]();},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x5ce)]=Scene_Load[_0x494efb(0x319)][_0x494efb(0x411)],Scene_Load['prototype'][_0x494efb(0x411)]=function(){const _0x4832ab=_0x494efb;if($gameMap)$gameMap[_0x4832ab(0x211)]();VisuMZ['EventsMoveCore'][_0x4832ab(0x5ce)][_0x4832ab(0x1dc)](this);},VisuMZ['EventsMoveCore'][_0x494efb(0x49a)]=Game_System['prototype']['onAfterLoad'],Game_System[_0x494efb(0x319)][_0x494efb(0x420)]=function(){const _0x161370=_0x494efb;VisuMZ['EventsMoveCore'][_0x161370(0x49a)]['call'](this);if($gameMap)$gameMap[_0x161370(0x211)]();},VisuMZ[_0x494efb(0x5f3)]['Sprite_Character_initMembers']=Sprite_Character[_0x494efb(0x319)][_0x494efb(0x24f)],Sprite_Character[_0x494efb(0x319)][_0x494efb(0x24f)]=function(){const _0x2d7729=_0x494efb;VisuMZ['EventsMoveCore'][_0x2d7729(0x2ae)]['call'](this),this[_0x2d7729(0x47f)](),this[_0x2d7729(0x428)](),this[_0x2d7729(0x376)]();},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x47f)]=function(){this['_shadowOpacity']=0xff,this['_isCharacterSpriteSheetInvisible']=![];},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x553)]=function(){return this['_characterName']&&this['_characterName']['match'](/\[VS8\]/i);},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x1e1)]=function(){const _0x332779=_0x494efb;return this[_0x332779(0x553)]()&&VisuMZ['EventsMoveCore']['Settings'][_0x332779(0x4cf)][_0x332779(0x3a6)];},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x428)]=function(){const _0x1de89c=_0x494efb;this[_0x1de89c(0x324)]=new Sprite(),this[_0x1de89c(0x324)][_0x1de89c(0x495)]['x']=0.5,this[_0x1de89c(0x324)][_0x1de89c(0x495)]['y']=0x1,this['addChild'](this[_0x1de89c(0x324)]),this['updateAttachPictureSprite']();},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x376)]=function(){const _0x2a6341=_0x494efb;this[_0x2a6341(0x36e)]=new Sprite(),this['_eventIconSprite'][_0x2a6341(0x1c6)]=ImageManager[_0x2a6341(0x320)](_0x2a6341(0x52b)),this[_0x2a6341(0x36e)][_0x2a6341(0x1c6)]['smooth']=![],this[_0x2a6341(0x36e)][_0x2a6341(0x439)](0x0,0x0,0x0,0x0),this['_eventIconSprite']['anchor']['x']=0.5,this['_eventIconSprite'][_0x2a6341(0x495)]['y']=0x1,this[_0x2a6341(0x498)](this['_eventIconSprite']);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x3d8)]=Sprite_Character['prototype'][_0x494efb(0x38c)],Sprite_Character['prototype']['update']=function(){const _0x593e3a=_0x494efb;VisuMZ[_0x593e3a(0x5f3)][_0x593e3a(0x3d8)]['call'](this),this['updateEventsAndMovementCore']();},Sprite_Character['prototype']['updateVisibility']=function(){const _0x14ebaa=_0x494efb;Sprite[_0x14ebaa(0x319)][_0x14ebaa(0x2c0)][_0x14ebaa(0x1dc)](this),this[_0x14ebaa(0x32d)]()&&(this[_0x14ebaa(0x4fd)]=![]);},Sprite_Character[_0x494efb(0x319)]['isEventsMoveCoreInvisible']=function(){const _0x53e677=_0x494efb;if(this[_0x53e677(0x5d8)]()>0x0)return![];if(this[_0x53e677(0x290)]){if(this[_0x53e677(0x290)]['attachPictureFilename']()!=='')return![];}return this[_0x53e677(0x5ea)]()||this['_character']&&this['_character'][_0x53e677(0x5bb)]();},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x502)]=function(){const _0x5ea5b0=_0x494efb;if(!this[_0x5ea5b0(0x1c6)])return;this[_0x5ea5b0(0x1c6)][_0x5ea5b0(0x173)]=!!VisuMZ[_0x5ea5b0(0x5f3)][_0x5ea5b0(0x18c)][_0x5ea5b0(0x53e)][_0x5ea5b0(0x496)];},Sprite_Character[_0x494efb(0x319)]['updateEventsAndMovementCore']=function(){const _0x34563a=_0x494efb;this[_0x34563a(0x3b4)](),this[_0x34563a(0x42c)](),this[_0x34563a(0x218)](),this['updateEventIconSprite'](),this[_0x34563a(0x156)](),this[_0x34563a(0x54a)](),this['updateAttachPictureSprite']();},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x3f8)]=Sprite_Character[_0x494efb(0x319)][_0x494efb(0x1ff)],Sprite_Character[_0x494efb(0x319)][_0x494efb(0x1ff)]=function(){const _0x1734fc=_0x494efb;VisuMZ[_0x1734fc(0x5f3)]['Sprite_Character_setTileBitmap'][_0x1734fc(0x1dc)](this),this['bitmap'][_0x1734fc(0x493)](this['updateBitmapSmoothing'][_0x1734fc(0x488)](this));},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x46a)]=function(){const _0x701446=_0x494efb,_0x1c2c73=this['_tileId'],_0x267cfc=this['patternWidth'](),_0x286438=this[_0x701446(0x4ae)](),_0x3f5430=(Math[_0x701446(0x3f1)](_0x1c2c73/0x80)%0x2*0x8+_0x1c2c73%0x8)*_0x267cfc,_0x506586=Math[_0x701446(0x3f1)](_0x1c2c73%0x100/0x8)%0x10*_0x286438,_0x147753=this[_0x701446(0x354)]();let _0xa6be85=_0x3f5430,_0x2aeb2a=_0x506586,_0x16d6f9=_0x267cfc,_0x443f0e=_0x286438;_0x147753['up']&&_0x147753['up']>0x0&&(_0x2aeb2a-=_0x286438*_0x147753['up'],_0x443f0e+=_0x286438*_0x147753['up']),_0x147753['down']&&_0x147753[_0x701446(0x4ed)]>0x0&&(_0x443f0e+=_0x286438*_0x147753['down']),_0x147753['left']&&_0x147753['left']>0x0&&(_0xa6be85-=_0x267cfc*_0x147753[_0x701446(0x258)],_0x16d6f9+=_0x267cfc*_0x147753[_0x701446(0x258)]),_0x147753[_0x701446(0x490)]&&_0x147753[_0x701446(0x490)]>0x0&&(_0x16d6f9+=_0x267cfc*_0x147753[_0x701446(0x490)]),this[_0x701446(0x439)](_0xa6be85,_0x2aeb2a,_0x16d6f9,_0x443f0e);},Sprite_Character[_0x494efb(0x319)]['getTileExpandData']=function(){const _0x13f300=_0x494efb;return this[_0x13f300(0x290)]?this[_0x13f300(0x290)][_0x13f300(0x199)]||{}:{};},VisuMZ['EventsMoveCore'][_0x494efb(0x37b)]=Sprite_Character['prototype'][_0x494efb(0x157)],Sprite_Character[_0x494efb(0x319)][_0x494efb(0x157)]=function(){const _0xa48766=_0x494efb;VisuMZ[_0xa48766(0x5f3)][_0xa48766(0x37b)][_0xa48766(0x1dc)](this),this['bitmap'][_0xa48766(0x493)](this[_0xa48766(0x502)][_0xa48766(0x488)](this)),this[_0xa48766(0x139)]=ImageManager['isInvisibleCharacter'](this[_0xa48766(0x26b)]),this['_isCharacterSpriteSheetInvisible']&&this[_0xa48766(0x1c6)][_0xa48766(0x493)](this['setCharacterSpriteSheetInvisible']['bind'](this));},Sprite_Character['prototype'][_0x494efb(0x129)]=function(){const _0x4a5800=_0x494efb;this[_0x4a5800(0x1c6)]=new Bitmap(this[_0x4a5800(0x1c6)][_0x4a5800(0x59a)],this[_0x4a5800(0x1c6)][_0x4a5800(0x278)]);},VisuMZ[_0x494efb(0x5f3)]['Sprite_Character_characterPatternY']=Sprite_Character[_0x494efb(0x319)][_0x494efb(0x36c)],Sprite_Character[_0x494efb(0x319)][_0x494efb(0x36c)]=function(){const _0x457022=_0x494efb;return this[_0x457022(0x553)]()?this[_0x457022(0x43a)]():this['characterPatternYBasic']();},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x43a)]=function(){const _0x29fcef=_0x494efb,_0x2c9577=this[_0x29fcef(0x290)]['direction']();let _0x395821=[0x2,0x2,0x2,0x4,0x4,0x2,0x6,0x6,0x8,0x8];return this[_0x29fcef(0x290)]['_mirrorSprite']&&(_0x395821=[0x2,0x4,0x2,0x2,0x6,0x2,0x4,0x8,0x8,0x6]),(_0x395821[_0x2c9577]-0x2)/0x2;},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x2e5)]=function(){const _0x5b23ad=_0x494efb;let _0x551638=this[_0x5b23ad(0x290)][_0x5b23ad(0x27b)]();if(this['_character'][_0x5b23ad(0x446)]){if(_0x551638===0x4)_0x551638=0x6;else _0x551638===0x6&&(_0x551638=0x4);}return(_0x551638-0x2)/0x2;},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x3b4)]=function(){const _0x470bed=_0x494efb;this[_0x470bed(0x53a)]['x']=this[_0x470bed(0x290)][_0x470bed(0x5b8)]??0x1,this[_0x470bed(0x53a)]['y']=this[_0x470bed(0x290)][_0x470bed(0x5b5)]??0x1;},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x42c)]=function(){const _0x488b20=_0x494efb;if(!VisuMZ[_0x488b20(0x5f3)]['Settings'][_0x488b20(0x53e)][_0x488b20(0x119)])return;this[_0x488b20(0x413)]=0x0;if(this[_0x488b20(0x289)]()){const _0x258db8=VisuMZ[_0x488b20(0x5f3)]['Settings'][_0x488b20(0x53e)],_0x3ac6e0=this[_0x488b20(0x290)]['direction']();let _0x3bc71c=0x0;if([0x1,0x4,0x7][_0x488b20(0x568)](_0x3ac6e0))_0x3bc71c=_0x258db8['TiltLeft'];if([0x3,0x6,0x9][_0x488b20(0x568)](_0x3ac6e0))_0x3bc71c=_0x258db8[_0x488b20(0x1ed)];[0x2,0x8][_0x488b20(0x568)](_0x3ac6e0)&&(_0x3bc71c=[-_0x258db8['TiltVert'],0x0,_0x258db8[_0x488b20(0x28e)]][this[_0x488b20(0x290)][_0x488b20(0x517)]()]);if(this[_0x488b20(0x4f5)])_0x3bc71c*=-0x1;this[_0x488b20(0x413)]=_0x3bc71c;}},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x289)]=function(){const _0x4bc40f=_0x494efb;if(this[_0x4bc40f(0x31c)])return![];return this['_character'][_0x4bc40f(0x231)]()&&!this[_0x4bc40f(0x290)][_0x4bc40f(0x2dd)]()&&!this['_character'][_0x4bc40f(0x237)]()&&this['getEventIconIndex']()===0x0;},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x218)]=function(){const _0x480ced=_0x494efb;if(!this['_shadowSprite'])return;this[_0x480ced(0x50a)]['x']=this[_0x480ced(0x290)][_0x480ced(0x41a)](),this[_0x480ced(0x50a)]['y']=this[_0x480ced(0x290)]['shadowY'](),this[_0x480ced(0x50a)][_0x480ced(0x2cf)]=this[_0x480ced(0x2cf)],this[_0x480ced(0x50a)][_0x480ced(0x4fd)]=this['_character'][_0x480ced(0x3b8)](),this[_0x480ced(0x50a)][_0x480ced(0x285)]=this[_0x480ced(0x285)];if(this[_0x480ced(0x290)]['isShadowShrink']())this['_shadowSprite'][_0x480ced(0x53a)]['x']=Math['max'](0x0,this[_0x480ced(0x50a)][_0x480ced(0x53a)]['x']-0.1),this[_0x480ced(0x50a)][_0x480ced(0x53a)]['y']=Math[_0x480ced(0x214)](0x0,this[_0x480ced(0x50a)][_0x480ced(0x53a)]['y']-0.1);else{if(this['_shadowSprite'][_0x480ced(0x53a)]['x']!==this[_0x480ced(0x53a)]['x']){if(this[_0x480ced(0x50a)][_0x480ced(0x53a)]['x']>this[_0x480ced(0x53a)]['x'])this[_0x480ced(0x50a)][_0x480ced(0x53a)]['x']=Math[_0x480ced(0x5f1)](this[_0x480ced(0x50a)][_0x480ced(0x53a)]['x']+0.1,this[_0x480ced(0x53a)]['x']);if(this[_0x480ced(0x50a)][_0x480ced(0x53a)]['x']<this[_0x480ced(0x53a)]['x'])this['_shadowSprite'][_0x480ced(0x53a)]['x']=Math[_0x480ced(0x214)](this['_shadowSprite']['scale']['x']-0.1,this[_0x480ced(0x53a)]['x']);}if(this[_0x480ced(0x50a)][_0x480ced(0x53a)]['y']!==this[_0x480ced(0x53a)]['y']){if(this[_0x480ced(0x50a)]['scale']['y']>this[_0x480ced(0x53a)]['y'])this['_shadowSprite'][_0x480ced(0x53a)]['y']=Math['min'](this[_0x480ced(0x50a)][_0x480ced(0x53a)]['y']+0.1,this['scale']['y']);if(this[_0x480ced(0x50a)][_0x480ced(0x53a)]['y']<this['scale']['y'])this['_shadowSprite'][_0x480ced(0x53a)]['y']=Math[_0x480ced(0x214)](this[_0x480ced(0x50a)]['scale']['y']-0.1,this[_0x480ced(0x53a)]['y']);}}},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x180)]=function(){const _0x19fe69=_0x494efb;if(!this[_0x19fe69(0x36e)])return;const _0xaca40f=this[_0x19fe69(0x36e)],_0x23a531=this[_0x19fe69(0x5d8)]();if(_0x23a531<=0x0)return _0xaca40f['setFrame'](0x0,0x0,0x0,0x0);else{const _0x3ee88d=ImageManager['iconWidth'],_0x253faf=ImageManager['iconHeight'],_0x246dbb=_0x23a531%0x10*_0x3ee88d,_0x4515e8=Math[_0x19fe69(0x3f1)](_0x23a531/0x10)*_0x253faf;_0xaca40f[_0x19fe69(0x439)](_0x246dbb,_0x4515e8,_0x3ee88d,_0x253faf),this[_0x19fe69(0x4fd)]=!![];}const _0x834b75=this['_character'][_0x19fe69(0x524)]();this[_0x19fe69(0x1e1)]()?this[_0x19fe69(0x40d)](_0xaca40f):(_0xaca40f['x']=_0x834b75?_0x834b75[_0x19fe69(0x3da)]:0x0,_0xaca40f['y']=_0x834b75?-this[_0x19fe69(0x278)]+_0x834b75['bufferY']:0x0),_0xaca40f[_0x19fe69(0x343)]=_0x834b75?_0x834b75[_0x19fe69(0x343)]:0x0,this[_0x19fe69(0x601)](_0xaca40f),this[_0x19fe69(0x498)](_0xaca40f),_0xaca40f['rotation']=-this[_0x19fe69(0x413)];},Sprite_Character[_0x494efb(0x319)]['autoEventIconBuffer']=function(_0x2eda1a){const _0x168489=_0x494efb;_0x2eda1a['x']=0x0,_0x2eda1a['y']=-this[_0x168489(0x278)]+this[_0x168489(0x278)]*0x2/0x5,this['_character']['pattern']()!==0x1&&(_0x2eda1a['y']+=0x1);},Sprite_Character[_0x494efb(0x319)]['getEventIconIndex']=function(){const _0x2cf53b=_0x494efb;if(!this[_0x2cf53b(0x290)])return 0x0;if(this[_0x2cf53b(0x290)][_0x2cf53b(0x51a)])return 0x0;const _0x2f5d48=this[_0x2cf53b(0x290)]['getEventIconData']();return _0x2f5d48?_0x2f5d48[_0x2cf53b(0x298)]||0x0:0x0;},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x156)]=function(){const _0x107abe=_0x494efb;if(!this[_0x107abe(0x290)])return;if(this['_character']['_customZ']===undefined)return;if(this[_0x107abe(0x290)][_0x107abe(0x2cc)]===![])return;this['z']=this['_character'][_0x107abe(0x2cc)],this['_shadowSprite']&&(this['z']<0x0?this[_0x107abe(0x50a)]['z']=this['z']-0x1:this[_0x107abe(0x50a)]['z']=0x0);},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x54a)]=function(){const _0x538f73=_0x494efb;if(!this[_0x538f73(0x290)])return;let _0x49c650=!!this['_character']['_mirrorSprite'];this['scale']['x']=Math['abs'](this[_0x538f73(0x53a)]['x'])*(_0x49c650?-0x1:0x1);},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x458)]=function(){const _0x35d0d1=_0x494efb;if(!this[_0x35d0d1(0x324)])return;if(!this[_0x35d0d1(0x290)])return;this['setupAttachPictureBitmap'](),this[_0x35d0d1(0x1f4)]();},Sprite_Character['prototype'][_0x494efb(0x40e)]=function(){const _0x508b41=_0x494efb;if(!this[_0x508b41(0x161)]())return;const _0x566c48=this[_0x508b41(0x290)][_0x508b41(0x271)]();this[_0x508b41(0x1a1)]=_0x566c48[_0x508b41(0x1b0)],this[_0x508b41(0x2b9)]=_0x566c48[_0x508b41(0x30e)],this[_0x508b41(0x530)]=_0x566c48[_0x508b41(0x503)],this[_0x508b41(0x255)]=_0x566c48[_0x508b41(0x53a)];if(_0x566c48[_0x508b41(0x1b0)]!==''){if(_0x566c48[_0x508b41(0x30e)]===_0x508b41(0x1b1)){const _0x1f8992=ImageManager[_0x508b41(0x167)](_0x566c48['filename']);_0x1f8992['addLoadListener'](this[_0x508b41(0x4e1)][_0x508b41(0x488)](this,_0x1f8992));}else{if(_0x566c48[_0x508b41(0x30e)]===_0x508b41(0x4b2)){const _0x30c408=ImageManager[_0x508b41(0x37a)](_0x566c48['filename']);_0x30c408[_0x508b41(0x493)](this[_0x508b41(0x4e1)][_0x508b41(0x488)](this,_0x30c408));}else{const _0x28f442=ImageManager[_0x508b41(0x334)](_0x566c48['filename']);_0x28f442['addLoadListener'](this['onLoadAttachPicture']['bind'](this,_0x28f442));}}}else this[_0x508b41(0x324)][_0x508b41(0x1c6)]=new Bitmap(0x1,0x1);},Sprite_Character['prototype']['updateAttachPictureBitmap']=function(){const _0x1b9a4c=_0x494efb,_0x7f14d5=this[_0x1b9a4c(0x324)];_0x7f14d5['x']=this[_0x1b9a4c(0x290)][_0x1b9a4c(0x5af)](),_0x7f14d5['y']=this[_0x1b9a4c(0x290)][_0x1b9a4c(0x1a7)](),_0x7f14d5['blendMode']=this[_0x1b9a4c(0x290)][_0x1b9a4c(0x1b3)]();},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x161)]=function(){const _0x8d4ded=_0x494efb,_0x18a0a0=this['_character'][_0x8d4ded(0x271)]();if(_0x18a0a0){if(this['_lastAttachPictureFilename']!==_0x18a0a0['filename'])return!![];if(this[_0x8d4ded(0x2b9)]!==_0x18a0a0['type'])return!![];if(this[_0x8d4ded(0x530)]!==_0x18a0a0[_0x8d4ded(0x503)])return!![];if(this['_lastAttachPictureScale']!==_0x18a0a0['scale'])return!![];}return![];},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x4e1)]=function(_0x35a5e7){const _0x4e2f33=_0x494efb,_0x3b0d64=this[_0x4e2f33(0x324)];_0x3b0d64[_0x4e2f33(0x1c6)]=_0x35a5e7;const _0x10f00d=this[_0x4e2f33(0x290)][_0x4e2f33(0x271)](),_0x26c6ce=_0x10f00d[_0x4e2f33(0x503)],_0x5c149a=_0x10f00d[_0x4e2f33(0x53a)];let _0x8ec002=0x1;if(_0x26c6ce>0x0){let _0x1c00f0=this['getAttachPictureBitmapWidth']()||0x1,_0x1028e3=this[_0x4e2f33(0x20a)]()||0x1;const _0x408903=Math[_0x4e2f33(0x214)](0x1,_0x1c00f0,_0x1028e3);_0x8ec002=_0x26c6ce/_0x408903;}_0x8ec002*=_0x5c149a,_0x8ec002!==0x1&&(this[_0x4e2f33(0x324)][_0x4e2f33(0x1c6)]['smooth']=!![]),_0x3b0d64['scale']['x']=_0x8ec002,_0x3b0d64[_0x4e2f33(0x53a)]['y']=_0x8ec002,this[_0x4e2f33(0x4fd)]=!![],this[_0x4e2f33(0x1f4)]();},Sprite_Character[_0x494efb(0x319)][_0x494efb(0x22e)]=function(){const _0x544953=_0x494efb,_0x43572a=this[_0x544953(0x324)];if(!_0x43572a)return 0x0;return _0x43572a['bitmap'][_0x544953(0x59a)];},Sprite_Character['prototype'][_0x494efb(0x20a)]=function(){const _0x5c894b=_0x494efb,_0xbf0a74=this[_0x5c894b(0x324)];if(!_0xbf0a74)return 0x0;return _0xbf0a74[_0x5c894b(0x1c6)][_0x5c894b(0x278)];},VisuMZ[_0x494efb(0x5f3)]['Sprite_Balloon_setup']=Sprite_Balloon['prototype'][_0x494efb(0x444)],Sprite_Balloon[_0x494efb(0x319)][_0x494efb(0x444)]=function(_0x1a2e4d,_0x2de2ff){const _0x2d4d31=_0x494efb;VisuMZ[_0x2d4d31(0x5f3)][_0x2d4d31(0x20e)][_0x2d4d31(0x1dc)](this,_0x1a2e4d,_0x2de2ff),VisuMZ[_0x2d4d31(0x5f3)][_0x2d4d31(0x18c)][_0x2d4d31(0x4cf)][_0x2d4d31(0x190)]&&this[_0x2d4d31(0x4c7)][_0x2d4d31(0x290)][_0x2d4d31(0x5cd)](_0x2de2ff,this[_0x2d4d31(0x299)]);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x3d7)]=Sprite_Balloon[_0x494efb(0x319)][_0x494efb(0x301)],Sprite_Balloon[_0x494efb(0x319)][_0x494efb(0x301)]=function(){const _0x16dc1b=_0x494efb;VisuMZ[_0x16dc1b(0x5f3)][_0x16dc1b(0x3d7)][_0x16dc1b(0x1dc)](this),this['updateVS8BalloonOffsets']();},Sprite_Balloon[_0x494efb(0x319)][_0x494efb(0x3f0)]=function(){const _0x5dbf78=_0x494efb;this[_0x5dbf78(0x4c7)][_0x5dbf78(0x290)][_0x5dbf78(0x553)]()&&(this['x']+=VisuMZ[_0x5dbf78(0x5f3)][_0x5dbf78(0x18c)]['VS8'][_0x5dbf78(0x3ce)],this['y']+=VisuMZ[_0x5dbf78(0x5f3)][_0x5dbf78(0x18c)]['VS8'][_0x5dbf78(0x34f)]);},Sprite_Timer[_0x494efb(0x319)][_0x494efb(0x4ad)]=function(){const _0x34b743=_0x494efb;this[_0x34b743(0x1c6)]=new Bitmap(Math[_0x34b743(0x433)](Graphics[_0x34b743(0x27e)]/0x2),0x30),this[_0x34b743(0x1c6)][_0x34b743(0x236)]=this[_0x34b743(0x236)](),this[_0x34b743(0x1c6)][_0x34b743(0x284)]=this[_0x34b743(0x284)](),this[_0x34b743(0x1c6)]['outlineColor']=ColorManager[_0x34b743(0x3d1)]();},Sprite_Timer[_0x494efb(0x319)][_0x494efb(0x50d)]=function(){const _0x5dca22=_0x494efb,_0x703a77=Math[_0x5dca22(0x3f1)](this[_0x5dca22(0x418)]/0x3c/0x3c),_0x45e978=Math['floor'](this[_0x5dca22(0x418)]/0x3c)%0x3c,_0x40daf1=this[_0x5dca22(0x418)]%0x3c;let _0x11842e=_0x45e978['padZero'](0x2)+':'+_0x40daf1['padZero'](0x2);if(_0x703a77>0x0)_0x11842e=_0x5dca22(0x1a2)[_0x5dca22(0x4d8)](_0x703a77,_0x11842e);return _0x11842e;};function Sprite_EventLabel(){const _0x34bb1e=_0x494efb;this[_0x34bb1e(0x4b9)](...arguments);}Sprite_EventLabel['prototype']=Object['create'](Sprite[_0x494efb(0x319)]),Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x4bd)]=Sprite_EventLabel,Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x4b9)]=function(_0x3c5fcd){const _0xc5f6c9=_0x494efb;this['_event']=_0x3c5fcd,Sprite['prototype']['initialize']['call'](this),this[_0xc5f6c9(0x24f)](),this['createProxyWindow']();},Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x24f)]=function(){this['anchor']['x']=0.5,this['anchor']['y']=0x1;},Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x2f6)]=function(){const _0x5b1ed0=_0x494efb,_0x26ade5=new Rectangle(0x0,0x0,0x1,0x1);this[_0x5b1ed0(0x4ba)]=new Window_Base(_0x26ade5),this[_0x5b1ed0(0x4ba)][_0x5b1ed0(0x48e)]=0x0,this[_0x5b1ed0(0x2cf)]=this['isLabelVisible']()?0xff:0x0;},Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x38c)]=function(){const _0x4abb32=_0x494efb;Sprite[_0x4abb32(0x319)][_0x4abb32(0x38c)]['call'](this),this[_0x4abb32(0x4df)](),this[_0x4abb32(0x333)](),this[_0x4abb32(0x301)](),this[_0x4abb32(0x582)](),this[_0x4abb32(0x2d8)]();},Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x4df)]=function(){const _0x339bb5=_0x494efb;this[_0x339bb5(0x464)][_0x339bb5(0x2af)]()!==this[_0x339bb5(0x177)]&&(this[_0x339bb5(0x177)]=this[_0x339bb5(0x464)]['labelWindowText'](),this['refresh']());},Sprite_EventLabel[_0x494efb(0x319)]['refresh']=function(){const _0x535e8e=_0x494efb;if(!this[_0x535e8e(0x4ba)])return;this['resizeWindow'](),this[_0x535e8e(0x15c)]();},Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x24c)]=function(){const _0x477b0a=_0x494efb,_0x28b9d5=this[_0x477b0a(0x4ba)][_0x477b0a(0x584)](this[_0x477b0a(0x177)]),_0x4f9158=this['_proxyWindow'][_0x477b0a(0x5c0)](),_0x4a3e84=_0x28b9d5[_0x477b0a(0x59a)]+_0x4f9158*0x2,_0x2dc8ef=_0x28b9d5[_0x477b0a(0x278)];this[_0x477b0a(0x4ba)][_0x477b0a(0x497)](0x0,0x0,_0x4a3e84,_0x2dc8ef),this['_proxyWindow'][_0x477b0a(0x3fb)](),this[_0x477b0a(0x1c6)]=this[_0x477b0a(0x4ba)]['contents'];},Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x15c)]=function(){const _0x5ea694=_0x494efb,_0x3f8802=this[_0x5ea694(0x4ba)][_0x5ea694(0x5c0)]();this[_0x5ea694(0x4ba)][_0x5ea694(0x364)](this[_0x5ea694(0x177)],_0x3f8802,0x0);},Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x333)]=function(){const _0xbe00d8=_0x494efb,_0x2250ec=VisuMZ['EventsMoveCore'][_0xbe00d8(0x18c)][_0xbe00d8(0x3ee)][_0xbe00d8(0x267)],_0x268b9f=$gameSystem[_0xbe00d8(0x580)]()||0x1;this[_0xbe00d8(0x53a)]['x']=this[_0xbe00d8(0x53a)]['y']=_0x2250ec/_0x268b9f;},Sprite_EventLabel[_0x494efb(0x319)]['updatePosition']=function(){const _0x1bbcfb=_0x494efb;if(!SceneManager['_scene'])return;if(!SceneManager[_0x1bbcfb(0x163)][_0x1bbcfb(0x38e)])return;const _0x121f5b=SceneManager[_0x1bbcfb(0x163)][_0x1bbcfb(0x38e)][_0x1bbcfb(0x4a9)](this[_0x1bbcfb(0x464)]);if(!_0x121f5b)return;this['x']=this['_event']['screenX'](),this['x']+=this['_event'][_0x1bbcfb(0x2c9)]['offsetX'];if(_0x121f5b[_0x1bbcfb(0x1a1)]){const _0xe2b77=_0x121f5b[_0x1bbcfb(0x324)];this['y']=this['_event']['screenY']()-_0xe2b77['height']*_0xe2b77['scale']['y'];}else this['y']=this[_0x1bbcfb(0x464)]['screenY']()-_0x121f5b[_0x1bbcfb(0x278)]*_0x121f5b[_0x1bbcfb(0x53a)]['y'];this['y']+=$gameSystem['windowPadding']()*-0.5,this['y']+=this[_0x1bbcfb(0x464)]['_labelWindow'][_0x1bbcfb(0x207)];},Sprite_EventLabel[_0x494efb(0x319)]['updateOpacity']=function(){const _0x18c30a=_0x494efb;if(this['isLabelVisible']())this[_0x18c30a(0x2cf)]+=this[_0x18c30a(0x49b)]();else SceneManager[_0x18c30a(0x163)][_0x18c30a(0x380)]>0x0?this[_0x18c30a(0x2cf)]=0x0:this['opacity']-=this[_0x18c30a(0x49b)]();},Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x2d8)]=function(){const _0x36c9bf=_0x494efb;if(this['isLabelVisible']()&&this['_event']&&this[_0x36c9bf(0x464)][_0x36c9bf(0x2c9)][_0x36c9bf(0x45a)]){const _0x2896d5=this[_0x36c9bf(0x4b8)]+(this[_0x36c9bf(0x464)][_0x36c9bf(0x2c9)][_0x36c9bf(0x45a)]||0x0);this[_0x36c9bf(0x20f)](_0x2896d5);}},Sprite_EventLabel[_0x494efb(0x319)][_0x494efb(0x525)]=function(){const _0x86ade8=_0x494efb;if(!$gameSystem[_0x86ade8(0x325)]())return![];if(this[_0x86ade8(0x464)]?.[_0x86ade8(0x51a)])return![];if(this['_event']&&this['_event']['_pageIndex']<0x0)return![];if(SceneManager[_0x86ade8(0x163)][_0x86ade8(0x380)]>0x0)return![];const _0x25b8e2=$gamePlayer['x'],_0x37d988=$gamePlayer['y'],_0x2dab6c=this[_0x86ade8(0x464)]['x'],_0x7cccfe=this[_0x86ade8(0x464)]['y'];if(this['_visiblePlayerX']===_0x25b8e2&&this[_0x86ade8(0x58e)]===_0x37d988&&this[_0x86ade8(0x1cd)]===_0x2dab6c&&this[_0x86ade8(0x4da)]===_0x7cccfe)return this['_cacheVisibility'];this[_0x86ade8(0x3c3)]=$gamePlayer['x'],this[_0x86ade8(0x58e)]=$gamePlayer['y'],this['_visibleEventX']=this[_0x86ade8(0x464)]['x'],this['_visibleEventY']=this[_0x86ade8(0x464)]['y'];if(!VisuMZ[_0x86ade8(0x5f3)]['isInsideLabelRange'](this[_0x86ade8(0x464)]))return this['_cacheVisibility']=![],![];return this['_cacheVisibility']=!![],!![];},Sprite_EventLabel[_0x494efb(0x319)]['opacitySpeed']=function(){const _0x3c4c53=_0x494efb;return VisuMZ[_0x3c4c53(0x5f3)]['Settings'][_0x3c4c53(0x3ee)][_0x3c4c53(0x5e3)];};function _0x14e5(_0x123d15,_0x40c1d6){const _0x283431=_0x2834();return _0x14e5=function(_0x14e5f7,_0x3d544a){_0x14e5f7=_0x14e5f7-0x113;let _0x25d959=_0x283431[_0x14e5f7];return _0x25d959;},_0x14e5(_0x123d15,_0x40c1d6);}function Sprite_VisuMz_MessagePopup(){const _0x3ca955=_0x494efb;this[_0x3ca955(0x4b9)](...arguments);}Sprite_VisuMz_MessagePopup[_0x494efb(0x319)]=Object[_0x494efb(0x427)](Sprite[_0x494efb(0x319)]),Sprite_VisuMz_MessagePopup[_0x494efb(0x319)][_0x494efb(0x4bd)]=Sprite_VisuMz_MessagePopup,Sprite_VisuMz_MessagePopup[_0x494efb(0x319)]['initialize']=function(_0xcd983e){const _0x5bc90d=_0x494efb;this['_settings']=_0xcd983e,Sprite['prototype'][_0x5bc90d(0x4b9)]['call'](this),this[_0x5bc90d(0x24f)](),this[_0x5bc90d(0x400)](),this['createTextSprite'](),this[_0x5bc90d(0x38c)]();},Sprite_VisuMz_MessagePopup[_0x494efb(0x319)][_0x494efb(0x24f)]=function(){const _0x19cdf4=_0x494efb;this[_0x19cdf4(0x299)]=this[_0x19cdf4(0x4cd)][_0x19cdf4(0x22d)],this[_0x19cdf4(0x150)]=this['_settings']['duration'],this['z']=0x6,this[_0x19cdf4(0x43d)]=this[_0x19cdf4(0x4cd)][_0x19cdf4(0x326)]['fadeIn'],this['_fadeInDuration']>0x0&&this['_fadeInDuration']>=Math[_0x19cdf4(0x3f1)](this['_duration']*0.48)&&(this[_0x19cdf4(0x43d)]=Math[_0x19cdf4(0x3f1)](this[_0x19cdf4(0x299)]*0.48)),this[_0x19cdf4(0x2cf)]=this['_fadeInDuration']>0x0?0x0:0xff,this[_0x19cdf4(0x19d)]=this[_0x19cdf4(0x4cd)][_0x19cdf4(0x326)][_0x19cdf4(0x13c)],this[_0x19cdf4(0x19d)]>0x0&&this[_0x19cdf4(0x19d)]>=Math['floor'](this[_0x19cdf4(0x299)]*0.48)&&(this[_0x19cdf4(0x19d)]=Math[_0x19cdf4(0x3f1)](this[_0x19cdf4(0x299)]*0.48)),this[_0x19cdf4(0x53c)]=this['_fadeOutDuration'],this[_0x19cdf4(0x3ef)]=this[_0x19cdf4(0x4cd)]['startOffset']['x'],this[_0x19cdf4(0x28a)]=this[_0x19cdf4(0x4cd)][_0x19cdf4(0x465)]['y'],this[_0x19cdf4(0x3e6)]=this['_settings'][_0x19cdf4(0x287)]['x'],this[_0x19cdf4(0x1e9)]=this[_0x19cdf4(0x4cd)][_0x19cdf4(0x287)]['y'],this[_0x19cdf4(0x474)]=this['_startX'],this[_0x19cdf4(0x132)]=this[_0x19cdf4(0x28a)],this[_0x19cdf4(0x56f)]=this[_0x19cdf4(0x4cd)][_0x19cdf4(0x57b)]['x'],this[_0x19cdf4(0x3c7)]=this['_settings'][_0x19cdf4(0x57b)]['y'],this[_0x19cdf4(0x3af)]=this['_settings'][_0x19cdf4(0x414)]['x'],this[_0x19cdf4(0x2ab)]=this[_0x19cdf4(0x4cd)][_0x19cdf4(0x414)]['y'],this['_startAngle']=-this['_settings'][_0x19cdf4(0x4e2)][_0x19cdf4(0x389)],this[_0x19cdf4(0x404)]=-this[_0x19cdf4(0x4cd)][_0x19cdf4(0x4e2)][_0x19cdf4(0x47c)],this[_0x19cdf4(0x17b)]=-this['_settings'][_0x19cdf4(0x455)][_0x19cdf4(0x482)],this[_0x19cdf4(0x36a)]=0x0;},Sprite_VisuMz_MessagePopup['prototype'][_0x494efb(0x400)]=function(){const _0x3ed937=_0x494efb,_0x1bec84=this[_0x3ed937(0x4cd)],_0x33b241=new Rectangle(0x0,0x0,Graphics[_0x3ed937(0x59a)],Graphics[_0x3ed937(0x278)]);this[_0x3ed937(0x1ec)]=new Window_Base(_0x33b241);const _0x235493=this[_0x3ed937(0x1ec)][_0x3ed937(0x584)](_0x1bec84[_0x3ed937(0x168)]),_0x1ccb0b=_0x235493['width'],_0x26c23d=_0x235493[_0x3ed937(0x278)],_0x3980d4=_0x1ccb0b+$gameSystem[_0x3ed937(0x188)]()*0x2,_0x4eb4c6=_0x26c23d+$gameSystem[_0x3ed937(0x188)]()*0x2;this['_dummyWindow'][_0x3ed937(0x497)](0x0,0x0,_0x3980d4,_0x4eb4c6),this[_0x3ed937(0x1ec)][_0x3ed937(0x3fb)](),this['_dummyWindow']['drawTextEx'](_0x1bec84[_0x3ed937(0x168)],0x0,0x0);},Sprite_VisuMz_MessagePopup[_0x494efb(0x319)][_0x494efb(0x1aa)]=function(){const _0x3f749c=_0x494efb;this['_textSprite']=new Sprite(),this[_0x3f749c(0x1c3)][_0x3f749c(0x1c6)]=this[_0x3f749c(0x1ec)][_0x3f749c(0x1f6)],this[_0x3f749c(0x1c3)][_0x3f749c(0x495)]['x']=0.5,this[_0x3f749c(0x1c3)][_0x3f749c(0x495)]['y']=0.5,this[_0x3f749c(0x1c3)]['x']=this[_0x3f749c(0x3ef)],this[_0x3f749c(0x1c3)]['y']=this['_startY'],this[_0x3f749c(0x1c3)]['scale']['x']=this[_0x3f749c(0x56f)],this[_0x3f749c(0x1c3)][_0x3f749c(0x53a)]['y']=this[_0x3f749c(0x3c7)],this[_0x3f749c(0x1c3)][_0x3f749c(0x4e2)]=this[_0x3f749c(0x50e)],this[_0x3f749c(0x498)](this[_0x3f749c(0x1c3)]);},Sprite_VisuMz_MessagePopup[_0x494efb(0x319)][_0x494efb(0x38c)]=function(){const _0x193c69=_0x494efb;Sprite['prototype'][_0x193c69(0x38c)][_0x193c69(0x1dc)](this);if(!this['canUpdate']())return;this['updateSpritePosition'](),this[_0x193c69(0x308)](),this['updateTextScale'](),this[_0x193c69(0x53f)](),this['updateOpacity'](),this[_0x193c69(0x489)]();},Sprite_VisuMz_MessagePopup['prototype'][_0x494efb(0x328)]=function(){const _0x499d6c=_0x494efb;return!!this[_0x499d6c(0x1c3)];},Sprite_VisuMz_MessagePopup[_0x494efb(0x319)][_0x494efb(0x27f)]=function(){const _0x41c493=_0x494efb,_0xebdc13=this[_0x41c493(0x4cd)];{const _0x2bc202=$gameMap['tileWidth'](),_0x37c077=_0xebdc13[_0x41c493(0x59d)]['x'],_0x7c79d7=$gameMap['adjustX'](_0x37c077);this['x']=Math[_0x41c493(0x3f1)](_0x7c79d7*_0x2bc202+_0x2bc202/0x2);}{const _0x2bf991=$gameMap[_0x41c493(0x5a9)](),_0x5d5b15=_0xebdc13[_0x41c493(0x59d)]['y'],_0x13c2f8=$gameMap[_0x41c493(0x16b)](_0x5d5b15);this['y']=Math['floor'](_0x13c2f8*_0x2bf991+_0x2bf991);}},Sprite_VisuMz_MessagePopup[_0x494efb(0x319)]['updateTextPosition']=function(){const _0xf024b0=_0x494efb;if(this[_0xf024b0(0x299)]<=0x0)return;const _0x3fd5fc=this[_0xf024b0(0x299)],_0x2ef495=this[_0xf024b0(0x150)];{this[_0xf024b0(0x474)]=(this[_0xf024b0(0x474)]*(_0x3fd5fc-0x1)+this[_0xf024b0(0x3e6)])/_0x3fd5fc,this['_offsetY']=(this[_0xf024b0(0x132)]*(_0x3fd5fc-0x1)+this[_0xf024b0(0x1e9)])/_0x3fd5fc;}{const _0xbed53c=_0x2ef495-_0x3fd5fc,_0x4c001f=_0x2ef495/0x2,_0x312e1b=this[_0xf024b0(0x17b)],_0xb796b7=-_0x312e1b/Math[_0xf024b0(0x318)](_0x4c001f,0x2);this[_0xf024b0(0x36a)]=_0xb796b7*Math[_0xf024b0(0x318)](_0xbed53c-_0x4c001f,0x2)+_0x312e1b;}this[_0xf024b0(0x1c3)]['x']=this['_offsetX'],this['_textSprite']['y']=this[_0xf024b0(0x132)]+this[_0xf024b0(0x36a)];},Sprite_VisuMz_MessagePopup['prototype']['updateTextScale']=function(){const _0x2423fd=_0x494efb;if(this['_duration']<=0x0)return;const _0x42e34c=this[_0x2423fd(0x299)];this[_0x2423fd(0x1c3)][_0x2423fd(0x53a)]['x']=(this[_0x2423fd(0x1c3)][_0x2423fd(0x53a)]['x']*(_0x42e34c-0x1)+this[_0x2423fd(0x3af)])/_0x42e34c,this[_0x2423fd(0x1c3)][_0x2423fd(0x53a)]['y']=(this[_0x2423fd(0x1c3)][_0x2423fd(0x53a)]['y']*(_0x42e34c-0x1)+this[_0x2423fd(0x2ab)])/_0x42e34c;},Sprite_VisuMz_MessagePopup['prototype'][_0x494efb(0x53f)]=function(){const _0x4ccffd=_0x494efb;if(this['_duration']<=0x0)return;const _0x3c38a4=this[_0x4ccffd(0x299)];this['_textSprite']['angle']=(this['_textSprite'][_0x4ccffd(0x4e2)]*(_0x3c38a4-0x1)+this[_0x4ccffd(0x404)])/_0x3c38a4;},Sprite_VisuMz_MessagePopup['prototype'][_0x494efb(0x582)]=function(){const _0x5e6493=_0x494efb;this['updateFadeIn'](),this[_0x5e6493(0x3eb)]();},Sprite_VisuMz_MessagePopup[_0x494efb(0x319)][_0x494efb(0x516)]=function(){const _0x5f509e=_0x494efb;if(this[_0x5f509e(0x43d)]<=0x0)return;const _0x2f8b39=this['_fadeInDuration'];this[_0x5f509e(0x2cf)]=(this[_0x5f509e(0x2cf)]*(_0x2f8b39-0x1)+0xff)/_0x2f8b39,this[_0x5f509e(0x43d)]--,this['_fadeInDuration']<=0x0&&(this[_0x5f509e(0x2cf)]=0xff);},Sprite_VisuMz_MessagePopup[_0x494efb(0x319)][_0x494efb(0x3eb)]=function(){const _0x34c1d2=_0x494efb;if(this[_0x34c1d2(0x19d)]<=0x0)return;if(this['_duration']>this[_0x34c1d2(0x53c)])return;const _0x1efe87=this[_0x34c1d2(0x19d)];this[_0x34c1d2(0x2cf)]=(this[_0x34c1d2(0x2cf)]*(_0x1efe87-0x1)+0x0)/_0x1efe87,this[_0x34c1d2(0x19d)]--,this['_fadeOutDuration']<=0x0&&(this['opacity']=0x0);},Sprite_VisuMz_MessagePopup[_0x494efb(0x319)][_0x494efb(0x489)]=function(){const _0x5f246a=_0x494efb;if(this[_0x5f246a(0x299)]<=0x0)return;this[_0x5f246a(0x299)]--;if(this[_0x5f246a(0x299)]<=0x0){if(this[_0x5f246a(0x312)])this[_0x5f246a(0x312)]['removeChild'](this);this[_0x5f246a(0x1c3)][_0x5f246a(0x1c6)]&&this['_textSprite']['bitmap'][_0x5f246a(0x3c2)]();}},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x3d9)]=Spriteset_Map['prototype'][_0x494efb(0x2ce)],Spriteset_Map['prototype'][_0x494efb(0x2ce)]=function(){const _0x19f7af=_0x494efb;VisuMZ[_0x19f7af(0x5f3)][_0x19f7af(0x3d9)][_0x19f7af(0x1dc)](this),this[_0x19f7af(0x12d)]();},VisuMZ['EventsMoveCore'][_0x494efb(0x23b)]=Spriteset_Map[_0x494efb(0x319)]['createShadow'],Spriteset_Map[_0x494efb(0x319)]['createShadow']=function(){const _0x444138=_0x494efb;VisuMZ['EventsMoveCore'][_0x444138(0x23b)][_0x444138(0x1dc)](this),this[_0x444138(0x293)]();},Spriteset_Map[_0x494efb(0x319)][_0x494efb(0x293)]=function(){const _0x189c31=_0x494efb;if(!VisuMZ[_0x189c31(0x5f3)][_0x189c31(0x18c)][_0x189c31(0x53e)]['ShowShadows'])return;for(const _0x385998 of this['_characterSprites']){this[_0x189c31(0x5df)](_0x385998);}},Spriteset_Map['prototype'][_0x494efb(0x5df)]=function(_0x49f6b8){const _0x5e52a1=_0x494efb;_0x49f6b8[_0x5e52a1(0x50a)]=new Sprite(),_0x49f6b8[_0x5e52a1(0x50a)][_0x5e52a1(0x31b)]=_0x49f6b8[_0x5e52a1(0x290)][_0x5e52a1(0x591)](),_0x49f6b8['_shadowSprite'][_0x5e52a1(0x1c6)]=ImageManager[_0x5e52a1(0x320)](_0x49f6b8[_0x5e52a1(0x50a)][_0x5e52a1(0x31b)]),_0x49f6b8['_shadowSprite'][_0x5e52a1(0x495)]['x']=0.5,_0x49f6b8[_0x5e52a1(0x50a)][_0x5e52a1(0x495)]['y']=0x1;const _0xcc26ab=VisuMZ[_0x5e52a1(0x5f3)][_0x5e52a1(0x18c)]['Movement'][_0x5e52a1(0x2e0)]??0.5;_0x49f6b8['_shadowSprite']['z']=_0xcc26ab,this['_tilemap']['addChild'](_0x49f6b8[_0x5e52a1(0x50a)]);},Spriteset_Map[_0x494efb(0x319)][_0x494efb(0x5d6)]=function(){const _0x5a18e8=_0x494efb;if(!VisuMZ[_0x5a18e8(0x5f3)]['Settings'][_0x5a18e8(0x53e)][_0x5a18e8(0x392)])return;for(const _0x4a3710 of this[_0x5a18e8(0x28d)]){this[_0x5a18e8(0x268)][_0x5a18e8(0x601)](_0x4a3710[_0x5a18e8(0x50a)]);}},Spriteset_Map[_0x494efb(0x319)][_0x494efb(0x12d)]=function(){const _0x2c2e36=_0x494efb;this[_0x2c2e36(0x12c)]=[];for(const _0x5a3936 of $gameMap[_0x2c2e36(0x598)]()){this[_0x2c2e36(0x4c2)](_0x5a3936);}},Spriteset_Map[_0x494efb(0x45b)]=VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x18c)][_0x494efb(0x3ee)][_0x494efb(0x2bb)]??!![],Spriteset_Map[_0x494efb(0x319)][_0x494efb(0x4c2)]=function(_0x152fd8){const _0x5d370e=_0x494efb;if(!this['isTargetEventValidForLabelWindow'](_0x152fd8))return;if(Utils[_0x5d370e(0x581)]()){if(!Spriteset_Map['MOBILE_EVENT_LABELS'])return;}let _0x172db3;const _0x11896d=VisuMZ['EventsMoveCore'][_0x5d370e(0x18c)][_0x5d370e(0x3ee)][_0x5d370e(0x2ee)]??!![];_0x172db3=_0x11896d?new Sprite_EventLabel(_0x152fd8):new Window_EventLabel(_0x152fd8),_0x172db3['z']=0x8,_0x172db3['spriteId']=Sprite['_counter']++,this[_0x5d370e(0x268)]['addChild'](_0x172db3),this[_0x5d370e(0x12c)][_0x5d370e(0x436)](_0x172db3);},Spriteset_Map[_0x494efb(0x319)][_0x494efb(0x259)]=function(_0x44c711){const _0x150792=_0x494efb,_0x39effa=_0x44c711[_0x150792(0x115)]();if(_0x39effa[_0x150792(0x3f7)]['match'](/<LABEL:[ ](.*?)>/i))return!![];if(_0x39effa['note']['match'](/<LABEL>\s*([\s\S]*)\s*<\/LABEL>/i))return!![];for(const _0x3b09b1 of _0x39effa[_0x150792(0x4bc)]){let _0xde44fa='';for(const _0x526167 of _0x3b09b1['list']){[0x6c,0x198][_0x150792(0x568)](_0x526167[_0x150792(0x4e0)])&&(_0xde44fa+=_0x526167['parameters'][0x0]);}if(_0xde44fa[_0x150792(0x4f2)](/<LABEL:[ ](.*?)>/i))return!![];if(_0xde44fa['match'](/<LABEL>\s*([\s\S]*)\s*<\/LABEL>/i))return!![];}return![];},Spriteset_Map['prototype'][_0x494efb(0x185)]=function(_0x1b87ec){const _0x40674e=_0x494efb;this['_characterSprites']=this[_0x40674e(0x28d)]||[];const _0x5cea44=new Sprite_Character(_0x1b87ec);this[_0x40674e(0x28d)][_0x40674e(0x436)](_0x5cea44),this[_0x40674e(0x268)]['addChild'](_0x5cea44),this[_0x40674e(0x5df)](_0x5cea44),this[_0x40674e(0x4c2)](_0x1b87ec),_0x5cea44['update'](),_0x1b87ec[_0x40674e(0x2d2)](),_0x5cea44[_0x40674e(0x280)]();},Spriteset_Map[_0x494efb(0x319)]['refreshEventLabels']=function(){const _0x19c59b=_0x494efb;if(!this[_0x19c59b(0x12c)])return;for(const _0x5472ea of this['_labelWindows']){_0x5472ea&&(_0x5472ea[_0x19c59b(0x3c3)]=undefined,_0x5472ea['refresh']());}},Spriteset_Map[_0x494efb(0x319)][_0x494efb(0x1e7)]=function(_0x4b5b19,_0x3adc5a){const _0x21eecc=_0x494efb;if(!_0x4b5b19)return;_0x3adc5a[_0x21eecc(0x59d)]={'x':_0x4b5b19['x'],'y':_0x4b5b19['y']},this['createEventsMoveCoreTileMessagePopup'](_0x3adc5a);},Spriteset_Map[_0x494efb(0x319)][_0x494efb(0x4a8)]=function(_0x14a0aa){const _0x45634d=_0x494efb;if(!this[_0x45634d(0x268)])return;const _0x4769c8=new Sprite_VisuMz_MessagePopup(_0x14a0aa);this[_0x45634d(0x268)][_0x45634d(0x498)](_0x4769c8);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x4b5)]=Game_Message[_0x494efb(0x319)]['setNumberInput'],Game_Message[_0x494efb(0x319)][_0x494efb(0x532)]=function(_0x36e9b3,_0x2aea2c){const _0x284d76=_0x494efb;this[_0x284d76(0x370)]=$gameTemp[_0x284d76(0x55d)](),VisuMZ[_0x284d76(0x5f3)][_0x284d76(0x4b5)][_0x284d76(0x1dc)](this,_0x36e9b3,_0x2aea2c);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x561)]=Window_NumberInput['prototype']['start'],Window_NumberInput['prototype'][_0x494efb(0x389)]=function(){const _0x1fdb30=_0x494efb;$gameTemp[_0x1fdb30(0x5fb)]($gameMessage['_selfTargetNumberInput']),VisuMZ[_0x1fdb30(0x5f3)]['Window_NumberInput_start']['call'](this),$gameTemp[_0x1fdb30(0x250)]();},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x11d)]=Window_NumberInput[_0x494efb(0x319)]['processOk'],Window_NumberInput[_0x494efb(0x319)][_0x494efb(0x4d1)]=function(){const _0x4556dc=_0x494efb;$gameTemp[_0x4556dc(0x5fb)]($gameMessage[_0x4556dc(0x370)]),VisuMZ['EventsMoveCore'][_0x4556dc(0x11d)][_0x4556dc(0x1dc)](this),$gameTemp[_0x4556dc(0x250)](),$gameMessage[_0x4556dc(0x370)]=undefined;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x52e)]=Game_Message[_0x494efb(0x319)]['setItemChoice'],Game_Message[_0x494efb(0x319)][_0x494efb(0x279)]=function(_0x102767,_0x49701c){const _0x183674=_0x494efb;this['_selfTargetItemChoice']=$gameTemp[_0x183674(0x55d)](),VisuMZ[_0x183674(0x5f3)]['Game_Message_setItemChoice'][_0x183674(0x1dc)](this,_0x102767,_0x49701c);},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x578)]=Window_EventItem[_0x494efb(0x319)][_0x494efb(0x4ee)],Window_EventItem[_0x494efb(0x319)][_0x494efb(0x4ee)]=function(){const _0x3517f2=_0x494efb;$gameTemp[_0x3517f2(0x5fb)]($gameMessage['_selfTargetItemChoice']),VisuMZ['EventsMoveCore'][_0x3517f2(0x578)]['call'](this),$gameTemp[_0x3517f2(0x250)](),$gameMessage[_0x3517f2(0x492)]=undefined;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x1fb)]=Window_EventItem[_0x494efb(0x319)][_0x494efb(0x232)],Window_EventItem[_0x494efb(0x319)][_0x494efb(0x232)]=function(){const _0x287019=_0x494efb;$gameTemp[_0x287019(0x5fb)]($gameMessage['_selfTargetItemChoice']),VisuMZ['EventsMoveCore'][_0x287019(0x1fb)][_0x287019(0x1dc)](this),$gameTemp[_0x287019(0x250)](),$gameMessage['_selfTargetItemChoice']=undefined;},VisuMZ[_0x494efb(0x5f3)][_0x494efb(0x4c5)]=Window_Message[_0x494efb(0x319)][_0x494efb(0x27c)],Window_Message[_0x494efb(0x319)][_0x494efb(0x27c)]=function(){const _0x79eb72=_0x494efb;$gameMessage[_0x79eb72(0x5e9)](),VisuMZ[_0x79eb72(0x5f3)][_0x79eb72(0x4c5)][_0x79eb72(0x1dc)](this),$gameTemp[_0x79eb72(0x250)]();},VisuMZ[_0x494efb(0x5f3)]['Window_ScrollText_startMessage']=Window_ScrollText[_0x494efb(0x319)][_0x494efb(0x27c)],Window_ScrollText[_0x494efb(0x319)][_0x494efb(0x27c)]=function(){const _0x43e297=_0x494efb;$gameMessage[_0x43e297(0x5e9)](),VisuMZ[_0x43e297(0x5f3)][_0x43e297(0x3b5)][_0x43e297(0x1dc)](this),$gameTemp[_0x43e297(0x250)]();};function Window_EventLabel(){this['initialize'](...arguments);}Window_EventLabel[_0x494efb(0x319)]=Object['create'](Window_Base['prototype']),Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x4bd)]=Window_EventLabel,Window_EventLabel['prototype']['initialize']=function(_0x548faf){const _0xcd1a4d=_0x494efb;this[_0xcd1a4d(0x464)]=_0x548faf;const _0x4101d0=new Rectangle(0x0,0x0,Graphics['boxWidth']/0x4,this[_0xcd1a4d(0x23e)](0x1));this['initMembers'](),Window_Base[_0xcd1a4d(0x319)][_0xcd1a4d(0x4b9)][_0xcd1a4d(0x1dc)](this,_0x4101d0),this[_0xcd1a4d(0x4c1)]=0x0,this[_0xcd1a4d(0x136)](0x2),this[_0xcd1a4d(0x177)]='';},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x24f)]=function(){const _0x4a1635=_0x494efb;this['_eventErased']=![],this[_0x4a1635(0x1bc)]=$gameScreen['zoomScale'](),this[_0x4a1635(0x3e5)]=this[_0x4a1635(0x464)]['screenX'](),this['_eventScreenY']=this[_0x4a1635(0x464)]['screenY'](),this[_0x4a1635(0x431)]=this['_event']['_labelWindow'][_0x4a1635(0x254)],this[_0x4a1635(0x32a)]=this[_0x4a1635(0x464)][_0x4a1635(0x2c9)]['offsetY'],this[_0x4a1635(0x4b6)]=this['_event']['_pageIndex'],this[_0x4a1635(0x4c0)]=this['isLabelVisible'](),this['_cacheSystemVisible']=$gameSystem['eventLabelsVisible'](),this['_visiblePlayerX']=$gamePlayer['x'],this[_0x4a1635(0x58e)]=$gamePlayer['y'],this[_0x4a1635(0x1cd)]=this['_event']['x'],this['_visibleEventY']=this[_0x4a1635(0x464)]['y'];},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x38c)]=function(){const _0x47fdf0=_0x494efb;Window_Base[_0x47fdf0(0x319)][_0x47fdf0(0x38c)][_0x47fdf0(0x1dc)](this);if(!this[_0x47fdf0(0x534)]())return;this[_0x47fdf0(0x4df)](),this[_0x47fdf0(0x333)](),this['updatePosition'](),this[_0x47fdf0(0x582)]();},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x534)]=function(){const _0x123ab6=_0x494efb;if(!this[_0x123ab6(0x464)])return![];if(!this[_0x123ab6(0x464)][_0x123ab6(0x2c9)])return![];if(this[_0x123ab6(0x4b6)]!==this[_0x123ab6(0x464)][_0x123ab6(0x144)])return!![];if(this[_0x123ab6(0x464)][_0x123ab6(0x51a)]&&!this['_eventErased'])return!![];if(this[_0x123ab6(0x464)]['_labelWindow'][_0x123ab6(0x168)]==='')return![];if(this[_0x123ab6(0x1bc)]!==$gameScreen[_0x123ab6(0x20d)]())return!![];if(this['_eventScreenX']!==this[_0x123ab6(0x464)][_0x123ab6(0x18d)]())return!![];if(this[_0x123ab6(0x577)]!==this[_0x123ab6(0x464)][_0x123ab6(0x2c4)]())return!![];if(this[_0x123ab6(0x431)]!==this[_0x123ab6(0x464)][_0x123ab6(0x2c9)][_0x123ab6(0x254)])return!![];if(this[_0x123ab6(0x32a)]!==this[_0x123ab6(0x464)]['_labelWindow'][_0x123ab6(0x207)])return!![];if(this[_0x123ab6(0x3c3)]!==$gamePlayer['x'])return!![];if(this[_0x123ab6(0x58e)]!==$gamePlayer['y'])return!![];if(this['_visibleEventX']!==this[_0x123ab6(0x464)]['x'])return!![];if(this[_0x123ab6(0x4da)]!==this[_0x123ab6(0x464)]['y'])return!![];if(this[_0x123ab6(0x165)]!==$gameSystem[_0x123ab6(0x325)]())return!![];if(this[_0x123ab6(0x4c0)]&&this[_0x123ab6(0x4c1)]<0xff)return!![];if(!this['_cacheVisibility']&&this['contentsOpacity']>0x0)return!![];if(SceneManager[_0x123ab6(0x163)][_0x123ab6(0x380)]>0x0)return!![];return![];},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x4df)]=function(){const _0x37fe77=_0x494efb;this[_0x37fe77(0x464)]['labelWindowText']()!==this[_0x37fe77(0x177)]&&(this[_0x37fe77(0x177)]=this[_0x37fe77(0x464)]['labelWindowText'](),this[_0x37fe77(0x116)]());},Window_EventLabel['prototype'][_0x494efb(0x333)]=function(){const _0x4c317a=_0x494efb;this['scale']['x']=0x1/$gameScreen[_0x4c317a(0x20d)](),this[_0x4c317a(0x53a)]['y']=0x1/$gameScreen[_0x4c317a(0x20d)](),this['_screenZoomScale']=$gameScreen[_0x4c317a(0x20d)]();},Window_EventLabel[_0x494efb(0x319)]['updatePosition']=function(){const _0x19070d=_0x494efb;if(!SceneManager[_0x19070d(0x163)])return;if(!SceneManager[_0x19070d(0x163)][_0x19070d(0x38e)])return;const _0x509802=SceneManager[_0x19070d(0x163)][_0x19070d(0x38e)][_0x19070d(0x4a9)](this[_0x19070d(0x464)]);if(!_0x509802)return;this['x']=Math[_0x19070d(0x433)](this[_0x19070d(0x464)][_0x19070d(0x18d)]()-Math['floor'](this[_0x19070d(0x59a)]*this[_0x19070d(0x53a)]['x']/0x2)),this['x']+=this['_event'][_0x19070d(0x2c9)][_0x19070d(0x254)],this['y']=this[_0x19070d(0x464)][_0x19070d(0x2c4)]()-_0x509802[_0x19070d(0x278)],this['y']+=Math[_0x19070d(0x433)]($gameSystem['windowPadding']()*0.5),this['y']-=Math[_0x19070d(0x433)](this[_0x19070d(0x278)]*this[_0x19070d(0x53a)]['y']),this['y']+=this[_0x19070d(0x464)][_0x19070d(0x2c9)][_0x19070d(0x207)],this[_0x19070d(0x398)]=this['_event'][_0x19070d(0x51a)],this['_eventScreenX']=this['_event'][_0x19070d(0x18d)](),this[_0x19070d(0x577)]=this[_0x19070d(0x464)]['screenY'](),this[_0x19070d(0x431)]=this[_0x19070d(0x464)][_0x19070d(0x2c9)][_0x19070d(0x254)],this[_0x19070d(0x32a)]=this[_0x19070d(0x464)]['_labelWindow']['offsetY'],this['_eventPageIndex']=this['_event']['_pageIndex'],this[_0x19070d(0x398)]&&(this[_0x19070d(0x4c1)]=0x0);},Window_EventLabel[_0x494efb(0x319)]['updateOpacity']=function(){const _0x147f64=_0x494efb;if(this[_0x147f64(0x525)]())this[_0x147f64(0x4c1)]+=this[_0x147f64(0x49b)]();else SceneManager[_0x147f64(0x163)][_0x147f64(0x380)]>0x0?this[_0x147f64(0x4c1)]=0x0:this['contentsOpacity']-=this['opacitySpeed']();},Window_EventLabel['prototype']['isLabelVisible']=function(){const _0x5d98d0=_0x494efb;if(!$gameSystem['eventLabelsVisible']())return![];if(this['_event']?.['_erased'])return![];if(SceneManager['_scene'][_0x5d98d0(0x380)]>0x0)return![];const _0x1228d7=$gamePlayer['x'],_0x446487=$gamePlayer['y'],_0x5452a0=this[_0x5d98d0(0x464)]['x'],_0x395e29=this['_event']['y'];if(this[_0x5d98d0(0x3c3)]===_0x1228d7&&this[_0x5d98d0(0x58e)]===_0x446487&&this[_0x5d98d0(0x1cd)]===_0x5452a0&&this[_0x5d98d0(0x4da)]===_0x395e29)return this[_0x5d98d0(0x4c0)];this['_visiblePlayerX']=$gamePlayer['x'],this[_0x5d98d0(0x58e)]=$gamePlayer['y'],this[_0x5d98d0(0x1cd)]=this[_0x5d98d0(0x464)]['x'],this[_0x5d98d0(0x4da)]=this[_0x5d98d0(0x464)]['y'];if(!VisuMZ[_0x5d98d0(0x5f3)]['isInsideLabelRange'](this[_0x5d98d0(0x464)]))return this[_0x5d98d0(0x4c0)]=![],![];return this[_0x5d98d0(0x4c0)]=!![],!![];},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x49b)]=function(){const _0x29008a=_0x494efb;return VisuMZ[_0x29008a(0x5f3)][_0x29008a(0x18c)][_0x29008a(0x3ee)][_0x29008a(0x5e3)];},Window_EventLabel[_0x494efb(0x319)]['resizeWindow']=function(){const _0x508ea6=_0x494efb,_0x262ba0=this[_0x508ea6(0x584)](this[_0x508ea6(0x177)]);this[_0x508ea6(0x59a)]=_0x262ba0[_0x508ea6(0x59a)]+($gameSystem[_0x508ea6(0x188)]()+this[_0x508ea6(0x5c0)]())*0x2,this[_0x508ea6(0x278)]=Math[_0x508ea6(0x214)](this[_0x508ea6(0x197)](),_0x262ba0['height'])+$gameSystem[_0x508ea6(0x188)]()*0x2,this['createContents']();},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x197)]=function(){const _0x419aee=_0x494efb;return VisuMZ[_0x419aee(0x5f3)]['Settings'][_0x419aee(0x3ee)]['LineHeight'];},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x5da)]=function(){const _0x5c5738=_0x494efb;Window_Base[_0x5c5738(0x319)][_0x5c5738(0x5da)][_0x5c5738(0x1dc)](this),this[_0x5c5738(0x1f6)]['fontSize']=this['defaultFontSize']();},Window_EventLabel['prototype'][_0x494efb(0x33a)]=function(){const _0x403384=_0x494efb;return VisuMZ[_0x403384(0x5f3)][_0x403384(0x18c)]['Label'][_0x403384(0x267)];},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x116)]=function(){const _0x3a2a24=_0x494efb;this[_0x3a2a24(0x24c)](),this[_0x3a2a24(0x1f6)][_0x3a2a24(0x22c)]();const _0x4806d7=this[_0x3a2a24(0x177)]['split'](/[\r\n]+/);let _0x24d17d=0x0;for(const _0x4f503e of _0x4806d7){const _0x2826d4=this[_0x3a2a24(0x584)](_0x4f503e),_0x5a1972=Math['floor']((this[_0x3a2a24(0x3f5)]-_0x2826d4[_0x3a2a24(0x59a)])/0x2);this['drawTextEx'](_0x4f503e,_0x5a1972,_0x24d17d),_0x24d17d+=_0x2826d4['height'];}},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x1ef)]=function(_0x430a27,_0x197c6d){const _0x5af43c=_0x494efb;_0x197c6d[_0x5af43c(0x5ff)]&&this[_0x5af43c(0x46f)](_0x430a27,_0x197c6d['x']+0x2,_0x197c6d['y']),_0x197c6d['x']+=Math[_0x5af43c(0x5f1)](this[_0x5af43c(0x19b)](),ImageManager[_0x5af43c(0x338)])+0x4;},Window_EventLabel['prototype']['drawIcon']=function(_0x9d12ed,_0x1b35e8,_0x431357){const _0x4b42e5=_0x494efb,_0x3fc153=ImageManager[_0x4b42e5(0x320)](_0x4b42e5(0x52b)),_0x2fbc81=ImageManager[_0x4b42e5(0x338)],_0x1f5077=ImageManager['iconHeight'],_0x21e946=_0x9d12ed%0x10*_0x2fbc81,_0x7511f3=Math[_0x4b42e5(0x3f1)](_0x9d12ed/0x10)*_0x1f5077,_0x49dd81=Math[_0x4b42e5(0x5f1)](this['iconSize']()),_0x3d180b=Math[_0x4b42e5(0x5f1)](this[_0x4b42e5(0x19b)]());this[_0x4b42e5(0x1f6)]['blt'](_0x3fc153,_0x21e946,_0x7511f3,_0x2fbc81,_0x1f5077,_0x1b35e8,_0x431357,_0x49dd81,_0x3d180b);},Window_EventLabel[_0x494efb(0x319)][_0x494efb(0x19b)]=function(){const _0x5c9f2f=_0x494efb;return VisuMZ[_0x5c9f2f(0x5f3)][_0x5c9f2f(0x18c)][_0x5c9f2f(0x3ee)]['IconSize'];};function _0x2834(){const _0x5237f0=['addChild','Game_Player_increaseSteps','Game_System_onAfterLoad','opacitySpeed','updateWaitMode','isNearTheScreen','executeCommonEvent','away','regionList','characterIndexVS8','padZero','setSelfValue','ShadowHideAllEvents','EventLocationDelete','ARRAYEVAL','%1Dock','createEventsMoveCoreTileMessagePopup','findTargetSprite','isJumping','_moveAllowPlayerCollision','processSaveEventLocation','createBitmap','patternHeight','CPCsMet','encounterProximityType','processMoveCommandEventsMoveCore','sv\x20enemy','Enable','_scaleBaseY','Game_Message_setNumberInput','_eventPageIndex','pos','_hue','initialize','_proxyWindow','_needsPeriodicRefresh','pages','constructor','isMapVariable','posNt','_cacheVisibility','contentsOpacity','createLabelWindowForTarget','_vehicleType','switches','Window_Message_startMessage','setDiagonalDirection','_target','hasStepAnime','FUNC','encounterProximityDistance','updatePose','VehicleAllow','_settings','moveByInput','VS8','PosY','processOk','MsgPopupTargetTile','ZZZ','4395249VbFpBH','NORMAL','Game_Troop_meetsConditions','randomInt','format','IconBlendMode','_visibleEventY','_type','switch1Valid','Letter','startOffsetX','updateText','code','onLoadAttachPicture','angle','player','Ship','Region%1','StrictCollision','NUM','Game_Temp_setDestination','_eventSpawnData','_randomMoveWeight','hasDragonbones','Plugin\x20Parameters\x20>\x20Event\x20Template\x20Settings\x20>\x0a','down','onOk','_forceCarrying','Stop','Game_System_initialize','match','despawnEverything','setMovementSuccess','_reflection','EventTimerResume','map','setCommonEvent','Game_CommonEvent_isActive','ARRAYJSON','hasEncounterHalf','FollowerReset','visible','_forceShowPlayer','setMoveRoute','EventTimerSpeed','moveForward','updateBitmapSmoothing','maxSize','requestBalloon','getMapSpawnedEventData','loadDataFile','ARRAYSTR','mimic','delta','_shadowSprite','setupSpawn','isTransferring','timerText','_startAngle','return\x20%1','morphIntoTemplate','TRUE','13832650noFeZx','VehicleDock','terrainTag','processMoveRouteBalloon','updateFadeIn','pattern','_lastMovedDirection','copy','_erased','moveSynchTarget','ApplyPopupExtraSettings','isAllowEventAutoMovement','picture','NOTE','createSpawnedEventWithData','checkValidEventerMap','SpawnEventAtTerrainTag','moveBackToRandomHome','getEventIconData','isLabelVisible','resetSelfSwitchesForEvent','1352fjSdMB','isDashDisabled','getInputDir8','roundX','IconSet','horizontal\x20mirror','resume','Game_Message_setItemChoice','Map\x20%1\x20Variable\x20%2','_lastAttachPictureMaxSize','VisuMZ_1_MessageCore\x20is\x20required\x20to\x20run\x20','setNumberInput','isSelfVariable','needsUpdate','_advancedSwitchVariable','processMoveRouteTeleportToCharacter','despawnTerrainTags','isMovementSucceeded','isPlayerWithinEncounterHalfEvents','scale','checkSmartEventCollision','_fadeOutStart','_PreservedEventMorphData','Movement','updateTextAngle','Game_Event_updateSelfMovement','EventIconDelete','PlayerAllow','FRUSTRATION','jumpAll','processMoveRouteStepFrom','$preloadedMap_%1','_selfEvent','setPosition','ANNOYED','updateEventMirrorSprite','_eventMorphData','executeCommand','processEraseEncounterEvents','setupSpawnTest','attachPictureType','frameCount','circle','Player','isSpriteVS8dir','setupEventsMoveCoreEffects','resetSelfSwitchesForMap','PreloadedMaps','getPose','onClickTrigger','_pattern','determineEventOverload','onExpire','screenTileY','getSelfTarget','EventLabelRefresh','RIGHT\x20TO\x20LEFT','isInsideLabelRange','Window_NumberInput_start','meetActivationProximityConditions','variableValid','template','COBWEB','updateMoveSynchDirection','List','includes','Game_CharacterBase_update','Hours','Arc','TurnInPlaceDelay','custom','initFollowerController','_startScaleX','_screenActivation','Game_Event_setupPageSettings','_eventCache','remove','MapID','isShip','checkExistingEntitiesAt','_eventScreenY','Window_EventItem_onOk','_forceHidePlayer','getPreservedMorphEventData','startScale','despawnRegions','follower','shadowY','MULTIPLY','mainFontSize','isMobileDevice','updateOpacity','_activationProximity','textSizeEx','FollowerSetControl','timer','labelWindowRangeType','Seconds','_forceShowFollower','isTriggerIn','originalText','isShadowShrink','MsgPopupFollower','_visiblePlayerY','unlock','pause','shadowFilename','Game_CharacterBase_pattern','%1\x20is\x20missing\x20a\x20required\x20plugin.\x0aPlease\x20install\x20%2\x20into\x20the\x20Plugin\x20Manager.','concat','AllForbid','hasMoveOnlyRegions','requestAnimation','events','$callEventMap','width','_stopCount','PlayerIconChange','tileCoordinates','KNEEL','isRunning','boat','parallelCommonEvents','SPIN\x20CW','_randomHomeY','OffsetY','PreloadMaps','MessageText','isDashingEnabled','metCPC','tileHeight','despawnAtXY','SCREEN','_encounterHalfProximity','Game_Event_initialize','initEventsMoveCore','attachPictureOffsetX','PlayerIconDelete','SpawnEventAtRegion','Game_Event_findProperPageIndex','ShadowHidePlayer','target','_scaleY','isObjectCharacter','isDashing','_scaleX','Game_Timer_onExpire','_activationProximityAutoTriggerBypass','isTransparent','turnTowardPoint','DIAGONAL_PATHFINDING_EVENT_LIMIT','random','clearPose','itemPadding','setLastPluginCommandInterpreter','Game_SelfSwitches_value','updateMoveSynch','Step2Preserve','isMoving','processMoveSynchAway','setupSaveEventLocations','RIGHT','Game_Event_meetsConditions','_encounterNoneProximity','PostCopyJS','_data','setBalloonPose','Scene_Load_onLoadSuccess','process_VisuMZ_EventsMoveCore_Switches_Variables','Game_Map_events','USER-DEFINED\x202','Game_Character_processMoveCommand','isOnScreen','forceCarrying','isOnRope','hideShadows','BufferY','getEventIconIndex','clearPageSettings','resetFontSettings','findPageName','_isObjectCharacter','isBattleTest','requestMapLoadCustomJS','createCharacterShadow','Game_CharacterBase_screenY','reverse\x20mimic','isBusy','OpacitySpeed','_trigger','VisuMZ_1_MessageCore','ARRAYSTRUCT','deltaYFrom','apply','registerSelfEvent','isEmptyCharacter','dir8','checkCollisionKeywords','FavorHorz','getDiagonalDestination','RangeType','PreMorphJS','min','ShadowShowPlayer','EventsMoveCore','screenTileX','deleteIconsOnEventsDataKey','erase','checkEventProximity','Game_Interpreter_PluginCommand','processMoveRouteSelfVariable','checkEventTriggerEventsMoveCore','registerSelfTarget','clearDashing','changeSpeed','moveAwayFromPoint','drawing','opacityDelta','removeChild','Game_Player_isDashing','delay','_lastPluginCommandInterpreter','isSaveEventLocations','ShipSpeed','processMoveRouteAnimation','split','isInstanceOfSceneMap','UPPER\x20RIGHT','_spriteOffsetX','_paused','switch2Id','%1,%2,','event','refresh','Dock','SpawnEventDespawnRegions','EnableDashTilt','LIGHT-BULB','OffsetX','_direction','Window_NumberInput_processOk','%1%2','Game_Interpreter_executeCommand','_patternLocked','requestRefresh','PageId','Game_Map_parallelCommonEvents','EventTimerFramesSet','_eventCopyData','FaceSynchAllSynchTargets','Game_Followers_isVisible','isAirshipPassable','setCharacterSpriteSheetInvisible','_screenParallel','registerCommand','_labelWindows','createLabelWindows','USER-DEFINED\x205','Game_Player_getInputDirection','<JS\x20ON\x20MAP\x20LOAD>\x20code\x20error','AllAllow','_offsetY','updateParallel','switchId','MsgDuration','setBackgroundType','_noMovementShadow','MapSwitches','_isCharacterSpriteSheetInvisible','OFF','processMoveSynchCustom','fadeOut','MUSIC','FastForwardKey','RegionTouch','Map%1.json','removeMorph','IconBufferX','moveTowardCharacter','_pageIndex','Game_Event_update','Self\x20Variable\x20%1','firstSpawnedEvent','useCarryPoseForIcons','HURT','Vehicle','EventIconChange','getPosingCharacterDirection','MessageCore','switch1Id','deleteIconsOnEventsData','_wholeDuration','isSupportDiagonalMovement','increaseSteps','isActive','updateEventsMoveCoreTagChanges','jump','updateEventCustomZ','setCharacterBitmap','Step1MapId','_randomHomeX','backX','SpawnEventDespawnTerrainTags','drawText','Game_CharacterBase_opacity','_followerControlID','_MapSpawnedEventData','EventTimerExpireEvent','needsAttachPictureUpdate','EventTimerExpireClear','_scene','destinationX','_cacheSystemVisible','Game_CharacterBase_direction','loadEnemy','text','executeCommandCommonEvent','processMoveSynch','adjustY','hasAdvancedSwitchVariable','stop','clearCarrying','ADDITIVE','removeTemporaryMapSpawnedEvents','EventLocationSave','region','smooth','unlockEvent','keys','EnableTurnInPlace','_text','IconBufferY','ERROR:\x20Map\x20%1\x20has\x20not\x20been\x20preloaded\x20for\x20remove\x20usage.','_eventIcon','_arcPeak','getInputDirection','startScaleY','_mapId','RegionOk','updateEventIconSprite','WalkForbid','_spawnData','SpawnEventDespawnEverything','followers','createSpawnedEvent','Game_CharacterBase_increaseSteps','Game_Player_checkEventTriggerHere','windowPadding','ROUTE_SCRIPT','BlendMode','add','Settings','screenX','USER-DEFINED\x201','despawnEventId','AutoBalloon','EVAL','reserveCommonEvent','horz\x20mirror','rangeType','isTurnInPlace','shift','lineHeight','forceMoveRoute','_tileExpand','_saveEventLocations','iconSize','Disable','_fadeOutDuration','_regionRules','MoveAllSynchTargets','moveDiagonally','_lastAttachPictureFilename','%1:%2','restoreIconsOnEventsDataKey','prepareSpawnedEventAtRegion','Preloaded\x20Maps\x20and\x20add\x20in\x20Map\x20%1','isEventRunning','attachPictureOffsetY','string','processMoveRouteSetIndex','createTextSprite','processMoveRouteJumpTo','WalkAllow','updateEventLabelText','isVisible','checkRegionEventTrigger','filename','enemy','processMoveSynchApproach','attachPictureBlendMode','Passability','isCollidedWithPlayerCharacters','resetIconsOnEventsDataKey','processMoveRouteStepTo','OperateValues','_shadowGraphic','EnableDir8','requestMapExitCustomJS','_screenZoomScale','frontY','setValue','isWorking','isSaveEventLocation','processMoveSynchDirection','eventsXy','_textSprite','AdvancedSwitches','getDirectionToPoint','bitmap','EventIconRestore','setupPageSettings','deltaXFrom','setDirection','isLandOk','clearStepPattern','_visibleEventX','PostMorphJS','DashEnableToggle','_PlayerDiagonalSetting','updateMove','findProperPageIndex','turnRight90','isPassable','PathfindMobileEnabled','adjustMoveSynchOpacityDelta','_addedHitbox','prepareSpawnedEventAtTerrainTag','processMoveRoutePatternLock','replace','_bypassClickStop','call','_displayX','attachPictureMaxSize','_CPCs','Icon','isAutoBufferIcon','setEventLabelsVisible','isDiagonalDirection','Game_Event_checkEventTriggerTouch','isPlaytest','_speed','createEventsMoveCoreMessagePopup','PreSpawnJS','_targetY','MUSICNOTE','EventIconChangeForced','_dummyWindow','TiltRight','ALLOW_LADDER_DASH','processDrawIcon','shiftY','Game_Player_isMapPassable','referEvent','exit','updateAttachPictureBitmap','canMove','contents','variableId','_commonEventId','eventId','clearDestination','Window_EventItem_onCancel','checkNeedForPeriodicRefresh','_alwaysUpdateMove','MapVariables','setTileBitmap','selfValue','SwitchGetSelfSwitchID','isStopFollowerChasing','eraseEvent','airship','setupFollowerVisibilityOverrides','Step2MapId','offsetY','setFrames','Scene_Map_onMapLoadedEncErase','getAttachPictureBitmapHeight','COLLAPSE','SILENCE','zoomScale','Sprite_Balloon_setup','setHue','firstSpawnedEventID','clearEventCache','lastMovedDirection','STRUCT','max','_eventOverload','processMoveRouteFadeOut','processMoveRouteJumpForward','updateShadow','ShadowShowAllEvents','deletePreservedMorphEventDataKey','_actuallyMoving','ANGER','ShiftY','ShadowHideFollowers','conditions','Game_Event_start','Boat','Game_Follower_chaseCharacter','isTile','Game_Enemy_meetsSwitchCondition','moveStraight','inBattle','BoatSpeed','setPlayerControlDisable','findDirectionTo','isCollidedWithEvents','_EventIcons','clear','duration','getAttachPictureBitmapWidth','Game_CharacterBase_realMoveSpeed','activationProximityType','isDashingAndMoving','onCancel','EventID','endScaleX','executeMove','fontFace','isPosing','processMoveCommand','setAllowEventAutoMovement','setDestination','Spriteset_Map_createShadow','RefSwitches','startCallEvent','fittingHeight','scrolledY','updateSaveEventLocation','Visible','FollowerID','vertical\x20mirror','Game_Follower_initialize','checkAdvancedSwitchVariablePresent','_inputTime','FollowerIndex','processMoveSynchRandom','parse','MUSIC-NOTE','_clickTrigger','resizeWindow','_diagonalSupport','isRegionAllowPass','initMembers','clearSelfTarget','_noFollowerMovementShadow','makeDeepCopy','SpawnEventAtXY','offsetX','_lastAttachPictureScale','CarryPose','Game_Switches_setValue','left','isTargetEventValidForLabelWindow','Scene_Map_startEncounterEffect','labelWindowRange','RemovePreserve','meetActivationRegionConditions','isRegionForbidPass','autosaveEventLocation','isEventClickTriggered','row','Game_CharacterBase_updatePattern','mapValue','_interpreter','MUSIC\x20NOTE','ConvertParams','FontSize','_tilemap','_screenParallelOnce','activationRegionList','_characterName','getControlledFollowerID','findDiagonalDirectionTo','saveEventLocation','variables','realMoveSpeed','attachPictureSettings','TerrainTag','Game_Message_add','clearSpriteOffsets','moveTypeRandom','getLastPluginCommandInterpreter','some','height','setItemChoice','_frames','direction','startMessage','_noEventMovementShadow','boxWidth','updateSpritePosition','updateFrame','UNTITLED','requestMapLoadCommonEvents','_scaleBaseX','fontSize','_hidden','of\x20Preloaded\x20Maps.\x0a\x0a','endOffset','Map%1-Event%2','isAllowCharacterTilt','_startY','correctFacingDirection','ccwY','_characterSprites','TiltVert','_starting','_character','SelfVariableID','Game_CharacterBase_initMembers','createShadows','page','isPlayerForceShown','hasEncounterNone','square','iconIndex','_duration','savePreservedMorphEventDataKey','TemplateName','Game_Vehicle_initMoveSpeed','fadeOutDuration','LOVE','SPIN\x20COUNTERCLOCKWISE','isAirship','Preserve','VICTORY','SelfSwitches','_lastSesetExitSelfSwitchesMapId','setupCopyEvent','DashOnLadder','USER-DEFINED\x204','_forceDashing','EventId','disable','_targetScaleY','restoreSavedEventPosition','checkActivationProximity','Sprite_Character_initMembers','labelWindowText','locate','Game_Followers_jumpAll','setupEventsMoveCoreCommentTags','processEraseEncounterSpawn','endAngle','hasEventIcon','SelfDataResetAll','Map\x20%1\x20Switch\x20%2','Game_Event_isCollidedWithPlayerCharacters','_lastAttachPictureType','processMoveRouteMoveTo','MobileEnabled','JSON','EventAutoMovement','processMoveSynchMirrorVert','Game_Event_updateParallel','updateVisibility','posEventsMoveCore','gainFrames','AdvancedVariables','screenY','RandomMoveWeight','2kZfDaN','none','processMoveRouteSelfSwitch','_labelWindow','_expireCommonEvent','_spawnedEvents','_customZ','setStopFollowerChasing','createLowerLayer','opacity','Game_Variables_value','description','resetPattern','Game_CharacterBase_isTransparent','_SavedEventLocations','SelfSwitchID','StopAutoMoveMessages','checkEventsMoveCoreStringTags','updateHueShift','bushDepth','setControlledFollowerID','meetsCPC','setupSpawnedEvents','isOnLadder','_comments','length','ShadowLayer','Game_CharacterBase_isDashing','setMoveSpeed','Game_Timer_initialize','distance','characterPatternYBasic','meetsSwitchCondition','CallEvent','attachPictureFilename','meetsConditions','setupEventsMoveCoreNotetags','ceil','isMapPassable','73675pSEaaJ','SpriteBased','Name','%1DockRegionOnly','processMoveRouteFadeIn','advancedFunc','Visibility','moveAwayFromCharacter','TerrainTags','createProxyWindow','updatePattern','setEventIconData','pluginCommandCallEvent','startMapCommonEventOnOKTarget','_pose','isNormalPriority','STR','_opacity','_followerChaseOff','_active','updatePosition','Game_Event_meetsConditionsCPC','moveTowardPoint','Game_Map_setupEvents','turnAwayFromPoint','startOffsetY','getPosingCharacterIndex','updateTextPosition','onMapLoaded','SPIN\x20CCW','DashModifier','toUpperCase','initEventsMoveCoreSettings','type','refreshBushDepth','Game_Variables_setValue','processMoveRouteJumpToCharacter','parent','isEventTest','Game_Event_clearPageSettings','ccwX','PostSpawnJS','MOBILE_DIAGONAL_PATHFINDING','pow','prototype','lastSpawnedEvent','_filename','_dragonbones','TargetVariableId','PlayerForbid','Game_Party_hasEncounterNone','loadSystem','getSavedEventLocation','DashingEnable','isSelfSwitch','_attachPictureSprite','eventLabelsVisible','fadeDuration','Scene_Boot_onDatabaseLoaded','canUpdate','isPressed','_eventLabelOffsetY','PopupExtra','...','isEventsMoveCoreInvisible','Game_Switches_value','Airship','SelfVariables','visibleRange','_EventsMoveCoreSettings','updateScale','loadPicture','FollowerSetTargetChase','checkEventTriggerHere','setOpacity','iconWidth','processMoveRouteTeleportTo','defaultFontSize','Game_Event_moveTypeRandom','_moveSpeed','Collision','Self\x20Switch\x20%1','regionId','setImage','processMoveSynchMimic','Frames','blendMode','setupRegionRestrictions','updatePeriodicRefresh','EventAllow','isValid','bufferY','TileX','processMoveSynchMirrorHorz','Game_Interpreter_updateWaitMode','checkEventTriggerAuto','Game_CharacterBase_bushDepth','_characterIndex','BalloonOffsetY','turnLeft90','fadeInDuration','Game_Vehicle_isMapPassable','log','getTileExpandData','Template','Setting','All','vehicle','_selfTarget','isBigCharacter','LEFT\x20TO\x20RIGHT','enable','MapId','_working','setPlayerDiagonalSetting','areFollowersForceHidden','_callEventMap','isEventClickStopValid','loadCPC','drawTextEx','isPlayerForceHidden','Game_Player_checkEventTriggerThere','Game_Party_hasEncounterHalf','turnTowardCharacter','setupPlayerVisibilityOverrides','_currentArc','_moveRoute','characterPatternY','isInvisibleCharacter','_eventIconSprite','Game_Troop_meetsConditionsCPC','_selfTargetNumberInput','_callEventData','Game_Event_event','_saveEventLocation','value','Value','createIconSprite','cwX','startAngle','setPose','loadSvEnemy','Sprite_Character_setCharacterBitmap','attachPictureScale','36379yKsfzt','startsWith','switch2Valid','_encounterEffectDuration','_commonEvents','getPlayerDiagonalSetting','DefaultShadow','_realY','clearAttachPictureSettings','ITEM','processMoveRouteStepToCharacter','isSceneMap','start','_spawnPreserved','ship','update','_moveRouteIndex','_spriteset','%1Allow','spawnPreserved','processMoveRouteHugWall','ShowShadows','_spriteOffsetY','Game_CharacterBase_characterIndex','isRegionDockable','CallEventSamePageNumber','GetMoveSynchTarget','_eventErased','Scene_Map_createOnMapExit','mirror\x20vertical','Game_CharacterBase_setDirection','execute','LIGHTBULB','deltaY','Region','_moveSynch','EventLocationCreate','_moveOnlyRegions','Game_Map_isDashDisabled','setWaitMode','approach','AutoBuffer','isAdvancedVariable','list','hasClickTrigger','3602694ILNkNe','version','SelfSwitchABCD','Game_Character_setMoveRoute','isPlayerControlDisabled','_targetScaleX','morphInto','LIGHT','getDirectionFromPoint','696243rdLfcQ','updateScaleBase','Window_ScrollText_startMessage','Set\x20this\x20up\x20in\x20Events\x20&\x20Movement\x20Core\x27s\x0a','PageName','isShadowVisible','name','reverseDir','Toggle','updateSelfMovement','Game_CharacterBase_canPass','_forceHideFollower','isAnyEventStarting','_checkEncounterRaw','_requestSaveEventLocation','destroy','_visiblePlayerX','trim','_eventOverloadThreshold','FollowerSetGlobalChase','_startScaleY','isSpawnHitboxCollisionOk','_attachPicture','_screenActivated','Scene_Map_createDisplayObjects','processMoveRouteMoveUntilStop','setChaseOff','BalloonOffsetX','Game_Vehicle_isLandOk','You\x20do\x20not\x20have\x20Map\x20%1\x20added\x20to\x20the\x20list\x0a','outlineColor','roundYWithDirection','parameters','ShadowShowFollowers','mirror\x20vert','BULB','Sprite_Balloon_updatePosition','Sprite_Character_update','Spriteset_Map_createLowerLayer','bufferX','initEventsMoveCoreEffects','HEART','checkEventTriggerThere','executeMoveDir8','EXCLAMATION','moveSynchType','setupDiagonalSupport','TargetSwitchId','\x22Event\x20Popup:\x20Player\x22\x20plugin\x20command!','_periodicRefreshTimer','_eventScreenX','_targetX','setupMorphEvent','Step2EventId','Game_CharacterBase_hasStepAnime','_eventId','updateFadeOut','pageId','isPassableByAnyDirection','Label','_startX','updateVS8BalloonOffsets','floor','%1\x20is\x20incorrectly\x20placed\x20on\x20the\x20plugin\x20list.\x0aIt\x20is\x20a\x20Tier\x20%2\x20plugin\x20placed\x20over\x20other\x20Tier\x20%3\x20plugins.\x0aPlease\x20reorder\x20the\x20plugin\x20list\x20from\x20smallest\x20to\x20largest\x20tier\x20numbers.','Game_Event_locate','startMapCommonEventOnOK','innerWidth','EventTemplates','note','Sprite_Character_setTileBitmap','Game_Map_setup','turnAwayFromCharacter','createContents','Allow','advancedValue','MsgPopupEvent','_waitMode','createDummyWindow','default','vert\x20mirror','deleteSavedEventLocation','_targetAngle','VisuMZ_Setup_Preload_Map','QUESTION','Game_CharacterBase_screenX','CustomPageConditions','radius','PosX','HMPH','LIGHT\x20BULB','autoEventIconBuffer','setupAttachPictureBitmap','Game_Map_unlockEvent','General','onLoadSuccess','roundXWithDirection','rotation','endScale','filter','command357','updateStop','_seconds','convertVariableValuesInScriptCall','shadowX','standing','Minutes','processMoveRouteMoveToCharacter','setDashingEnabled','SPIN\x20ANTICLOCKWISE','onAfterLoad','eventsXyNt','VisibleRange','SpawnEventDespawnEventID','Game_CharacterBase_moveDiagonally','_checkRelocateNotetag','slice','create','createAttachPictureSprite','PreCopyJS','isDestinationValid','areFollowersForceShown','updateTilt','command108','dashSpeedModifier','adjustDir8MovementSpeed','indexOf','_eventLabelOffsetX','reverse\x20copy','round','absDistance','SWEAT','push','clamp','Game_Map_refresh','setFrame','characterPatternYVS8','Chase','abs','_fadeInDuration','roundY','setEventIconDataKey','IconIndex','_realX','SpawnEventDespawnAtXY','_chaseOff','setup','clone','_mirrorSprite','chaseCharacter','forceDashing','processMoveRouteMoveRepeat','forced','Game_Map_update','updateRoutineMove','Game_CharacterBase_moveStraight','ARRAYFUNC','resetIconsOnEventsData','Step1EventId','frontX','checkEventTriggerTouch','characterIndex','SuccessSwitchId','misc','Game_SelfSwitches_setValue','SLEEP','updateAttachPictureSprite','isMapSwitch','hueShift','MOBILE_EVENT_LABELS','canPass','character','CallEventSamePageName','12hepkGJ','UPPER\x20LEFT','canStartLocalEvents','startEncounterEffect','endScaleY','_event','startOffset','updatePatternEventsMoveCore','Game_Timer_start','AirshipSpeed','865482fcruUS','updateTileFrame','_poseDuration','_DisablePlayerControl','Game_Player_executeMove','isSpawnedEvent','drawIcon','Game_Interpreter_character','CPC','DEFAULT_SHIFT_Y','isAdvancedSwitch','_offsetX','setupEvents','USER-DEFINED\x203','VariableGetSelfVariableID','MoveRouteIndex','onDatabaseLoaded','startMapCommonEventOnTouch','startScaleX','end','setPattern','Game_Event_checkEventTriggerAuto','initMembersEventsMoveCore','mapId','charAt','arc','SPIN\x20CLOCKWISE','RefVariables','BufferX','setMapValue','mirror\x20horizontal','bind','updateDuration','toLowerCase','VisibleEventLabels','endOffsetY','hasCPCs','padding','_stepPattern','right','lastSpawnedEventID','_selfTargetItemChoice','addLoadListener','isMoveOnlyRegionPassable','anchor','BitmapSmoothing','move'];_0x2834=function(){return _0x5237f0;};return _0x2834();}