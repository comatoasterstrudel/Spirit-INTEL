package;

class Constants 
{
	//
	// BATTLE STUff !!!!!!11
	//
	// LEVELING !!!
	// AT THE TOP FOR EASY ACCESS
	public static final maxLevel:Int = 50;
	public static final baseLvlPerExp:Int = 50; 
	public static final levelExpScaling:Float = 10;
	public static final statsIncreaseFromLeveling:Float = 5; // all stats will be multiplied by 5 when leveled to full
	public static final spPerLevel:Int = 8;
	// COLOR
	public static final color_hp:FlxColor = 0xFFA3E352;
	public static final color_hpLoss:FlxColor = color_hp.getDarkened(0.8);
	public static final color_mp:FlxColor = 0xFF525CE3;
	public static final color_mpLoss:FlxColor = color_mp.getDarkened(0.8);
	public static final color_sp:FlxColor = 0xFFCB52E3;
	public static final color_spLoss:FlxColor = color_sp.getDarkened(0.6);
	public static var color_ally(get, never):FlxColor;
	public static function get_color_ally():FlxColor
	{
		var color:FlxColor = FlxColor.LIME;

		switch(Config.checkStringOption("colorblind")){
			case "Blue/Orange": color = FlxColor.BLUE;
			default: color = FlxColor.LIME;
		}

		return color;
	}
	public static var color_enemy(get, never):FlxColor;
	public static function get_color_enemy():FlxColor
	{
		var color:FlxColor = FlxColor.RED;

		switch(Config.checkStringOption("colorblind")){
			case "Blue/Orange": color = FlxColor.ORANGE;
			default: color = FlxColor.RED;
		}

		return color;
	}
	public static final color_item_basic:FlxColor = 0xFF52E3B5;
	public static final color_item_key:FlxColor = 0xFF5252E3;
	// SOUND
	public static final sfxPath:String = "assets/sounds/sfx_";
	public static final sfx_ui_volUp:String = sfxPath + "ui_volUp";
	public static final sfx_ui_volDown:String = sfxPath + "ui_volDown";
	public static final sfx_ui_select:String = sfxPath + "ui_select.ogg";
	public static final sfx_ui_back:String = sfxPath + "ui_back.ogg";
	public static final sfx_ui_scroll:String = sfxPath + "ui_scroll.ogg";
	public static final sfx_ui_openMenu:String = sfxPath + "ui_openMenu.ogg";
	public static final sfx_ui_gridSelect:String = sfxPath + "ui_gridSelect.ogg";
	public static final sfx_ui_gridScroll:String = sfxPath + "ui_gridScroll.ogg";
	public static final sfx_gridPlace:String = sfxPath + "gridplace.ogg";
	public static final sfx_encounter:String = sfxPath + "encounter.ogg";
	public static final sfx_encounterdone:String = sfxPath + "encounterover.ogg";
	public static final sfx_vic_crash:String = sfxPath + "vic_crash.ogg";
	public static final sfx_resultphone:String = sfxPath + "resultphone.ogg";
	public static final sfx_levelup:String = sfxPath + "levelup.ogg";
	public static final sfx_bat_damage:String = sfxPath + "bat_damage.ogg";
	public static final sfx_bat_heal:String = sfxPath + "bat_heal.ogg";
	public static final sfx_statusPath:String = sfxPath + "bat_status_";
	public static final sfx_bat_death:String = sfxPath + "bat_death.ogg";
	public static final sfx_bat_placeunit:String = sfxPath + "bat_placeunit.ogg";
	public static final sfx_saveSoundPath:String = sfxPath + "phone_";
	public static final sfx_bossflare:String = sfxPath + "bossflare.ogg";
	public static final sfx_tutorialappear:String = sfxPath + "tutorialappear.ogg";
	public static final sfx_itemget:String = sfxPath + "itemget.ogg";
	//MUSIC
	public static final musicPath:String = "assets/music/mus_";
	public static final mus_title:String = musicPath + "title.ogg";
	public static final mus_victory:String = musicPath + "victory.ogg";
	// Battle
	public static final battleDataFolder:String = "assets/data/battles/";
	public static final battleDataPrefix:String = "battle_";
	public static final battleDataPath:String = Constants.battleDataFolder + Constants.battleDataPrefix;
	public static final battleDataMusicPath:String = musicPath + "battle_";
	// Grid
    public static final gridSize:Int = 80;
	public static final unitGridGraphicPath:String = "assets/images/units/unit_";
	public static final gridBackgroundSpriteNum:Int = 15;
	public static final gridHighlightVal:Float = .65;
	// Units
	public static final unitDataFolder:String = "assets/data/units/";
	public static final unitDataPrefix:String = "unit_";
	public static final unitDataPath:String = unitDataFolder + unitDataPrefix;
	// Boss Effect
	public static final bossEffectTime:Float = .6;
	public static final bossEffectDelay:Float = .3;
	// Skills
	public static final skillDataFolder:String = "assets/data/skills/";
	public static final skillDataPrefix:String = "skill_";
	public static final skillDataPath:String = skillDataFolder + skillDataPrefix;
	public static final unitMaxSkills:Int = 5;
	// Status Effects
	public static final statusEffectDataFolder:String = "assets/data/status/";
	public static final statusEffectDataPrefix:String = "status_";
	public static final statusEffectDataPath:String = statusEffectDataFolder + statusEffectDataPrefix;
	public static final statusEffectAnimTime:Float = 1;
	// UI
	public static final uiYOffset:Float = 0;
	// StatusEffectBar
	public static final statusEffectIconPath:String = "assets/images/statusicons/icon_";
	// MiniHealthBar
	public static final miniHealthBarOutlineColor:FlxColor = FlxColor.BLACK;
	public static final miniHealthBarOutlineWidth:Int = 2;
	public static final miniHealthBarWidth:Int = 45;
	public static final miniHealthBarHeight:Int = 12;
	public static final miniHealthBarYSpacing:Int = -7;
	// TurnOrderDisplay
	public static final turnOrderDisplayUpperBarGraphicPath:String = "assets/images/turnorder/upperBar.png";
	public static final turnOrderDisplayUpperBarDarkGraphicPath:String = "assets/images/turnorder/upperBarDark.png";
	public static final turnOrderDisplayUpperBarOverlayGraphicPath:String = "assets/images/turnorder/upperBarOverlay.png";
	public static final turnOrderDisplayStartingX:Float = 400;
	// Top Bar
	public static final topBarTalkerAnimPath:String = "assets/images/turnorder/top/top_talkeranim";
	public static final topBarStatDisplayLeft:String = "assets/images/turnorder/top/top_barleft.png";
	public static final topBarStatDisplayMid:String = "assets/images/turnorder/top/top_barmid.png";
	public static final topBarStatDisplayRight:String = "assets/images/turnorder/top/top_barright.png";
	public static final topBarStatDisplayMinWidth:Int = 150;
	public static final topBarStatDisplayMaxWidth:Int = Std.int(turnOrderDisplayStartingX - 50);
	// TurnOrderIcon
	public static final turnOrderCircle:String = "assets/images/turnorder/turnOrderCircle.png";
	public static final turnOrderPointer:String = "assets/images/turnorder/pointer.png";
	// BottomBar
	public static final bottomBarGraphicPath:String = "assets/images/bottombar/bar/bottombar_";
	public static final unitUiGraphicPath:String = "assets/images/unitportraits/portrait_";
	public static final skillOutlineGraphicPath:String = "assets/images/bottombar/box/box_outline.png";
	public static final skillBackgroundGraphicPath:String = "assets/images/bottombar/box/box_bg.png";
	public static final smallBoxOutlineGraphicPath:String = "assets/images/bottombar/box/smallbox_outline.png";
	public static final smallBoxBgGraphicPath:String = "assets/images/bottombar/box/smallbox_bg.png";
	public static final smallBoxImgGraphicPath:String = "assets/images/bottombar/smallbox/smallbox_";
	public static final skillIconGraphicPath:String = "assets/images/skills/icon_";
	public static final inspectButtonGraphicPath:String = "assets/images/bottombar/inspect.png";
	public static final inspect2ButtonGraphicPath:String = "assets/images/bottombar/inspect2.png";
	public static final endTurnButtonGraphicPath:String = "assets/images/bottombar/endturn.png";
	public static final statusButtonGraphicPath:String = "assets/images/bottombar/status.png";
	public static final bottomBarTextMiddle:String = "assets/images/bottombar/desctext_bgMiddle.png";
	public static final bottomBarTextEdge:String = "assets/images/bottombar/desctext_bgEdge.png";
	public static final inspectPositionX:Float = 1040;
	public static final endTurnPositionX:Float = 1150;
	public static final statusPositionX:Float = 1075;
	// Cursors
	public static final cursorArrowGraphic:String = "assets/images/cursors/cursor_arrow.png";
	// LevelSelectorState
	public static final levelSelectTextXPos:Int = 120;
	public static final levelSelectTextYPos:Int = 30;
	public static final levelSelectTextYSpacing:Int = 80;
	public static final levelSelectTextSize:Int = 30;
	public static final levelSelectNoLevelMessage:String = "There are no battles available!\nAdd some battle files to "
		+ Constants.battleDataFolder
		+ "\nand then press R to reload this menu!";
	// Exit
	public static final exitTime:Float = 1;
	//Tutorial
	public static final tutorialZoomerPath:String = "assets/images/tutorial/tut_round.png";
	// Death Effect
	public static final deathEffectTime:Float = 1;
	// Result State
	public static final resultTextWin:String = "WIN";
	public static final resultTextLose:String = "LOSS";
	public static final resultTextTie:String = "TIE";
	public static final resultTextPlaceholder:String = "???";
	public static final resultBgOpacity:Float = .9;
	public static final resultBigTextSize:Int = 80;
	public static final resultBigTextY:Int = 50;
	public static final resultTextSize:Int = 50;
	public static final resultTextX:Int = 300;
	public static final resultTextY:Int = 300;
	public static final resultTextSpacing:Int = 130;
	public static final resultAnimTiming:Float = .65;
	public static final resultAnimShakeTime:Float = 0.08;
	public static final resultAnimShakeIntensity:Float = 0.08;
	// Victory Screen
	public static final vsTopTextPath:String = "assets/images/victoryscreen/vs_text.png";
	public static final vsUnitLevelUiCellWidth:Float = 220;
	public static final vsUnitLevelUiCellHeight:Float = 150;
	public static final vsUnitLevelUiBgCornerPath:String = "assets/images/victoryscreen/vs_boxcorner.png";
	public static final vsPhonePath:String = "assets/images/victoryscreen/vs_phone";
	public static final vsPhoneBlankPath:String = "assets/images/victoryscreen/vs_phoneblank.png";
	public static final vsPhoneBlackPath:String = "assets/images/victoryscreen/vs_phoneblack.png";
	public static final vsPhoneBaseX:Int = -30;
	public static final vsPhoneBaseY:Int = 300;
	public static final vsPhoneBgColor:FlxColor = FlxColor.PURPLE;
	public static final vsPhoneBgPath:String = "assets/images/victoryscreen/vs_phonebg.png";
	public static final vsFloatingTextMiddlePath:String = "assets/images/victoryscreen/vs_textBoxMiddle.png";
	public static final vsFloatingTextEdgePath:String = "assets/images/victoryscreen/vs_textBoxEdge.png";
	public static final vsRobinPath:String = "assets/images/victoryscreen/vs_robin.png";
	public static final vsRobinBlankPath:String = "assets/images/victoryscreen/vs_robinblank.png";
	public static final vsBarPath:String = "assets/images/victoryscreen/vs_bar.png";
	public static final vsSparklesPath:String = "assets/images/victoryscreen/vs_sparkle";
	public static final vsBoxDoodlesPath:String = "assets/images/victoryscreen/vs_doodle_";
	public static final vsSpiritUnlocked:String = "assets/images/victoryscreen/vs_spiritunlocked.png";
	// TurnAttentionAnim
	public static final turnAttentionAnimTime:Float = .6;
	public static final turnAttentionAnimTimeSplit:Float = .7;
	public static final turnAttentionAnimScale:Float = .14;
	public static final turnAttentionAnimAlpha:Float = .7;
	public static final turnAttentionAnimScaler:Float = 1.5;
	// Camera
	public static final battleCameraMovementX:Float = 0.1;
	public static final battleCameraMovementY:Float = 0.05;
	public static final battleCameraMovementSpeed:Float = 3;
	// Battle Background
	public static final battleBackgroundDataFolder:String = "assets/data/battlebackgrounds/";
	public static final battleBackgroundDataPrefix:String = "battlebg_";
	public static final battleBackgroundDataPath:String = battleBackgroundDataFolder + battleBackgroundDataPrefix;
	public static final battleBackgroundGraphicPath:String = "assets/images/battlebackgrounds/battlebg_";
	// Scripts
	public static final battleScriptPath:String = "assets/data/battlescripts/battlescript_";
	// GridUnitPlacer
	public static final gridUnitPlacerUnitIconSize:Int = 80;
	public static final gridUnitPlacerUnitIconSpacing:Int = 20;
	public static final gridUnitPlacerUnitsPerRow:Int = 3;
	public static final gridUnitPlacerBgWidth:Float = (gridUnitPlacerUnitIconSize * gridUnitPlacerUnitsPerRow) + (gridUnitPlacerUnitIconSpacing * (gridUnitPlacerUnitsPerRow + 1));
	public static final gridUnitPlacerButtonPath:String = "assets/images/gridunitplacer/button_";
	public static final gridUnitPlacerRobinPath:String = "assets/images/gridunitplacer/robin/";
	public static final gridUnitPlacerUiBgSpriteNum:Int = 15;
	public static final gridUnitPlacerBubble:String = "assets/images/gridunitplacer/gridplacer_bubble";
	public static final gridUnitPlacerLeftEdge:String = "assets/images/gridunitplacer/gridplacer_leftedge.png";
	public static final gridUnitPlacerUnitBg:String = "assets/images/gridunitplacer/gridplacer_unitbg.png";
	public static final gridUnitPlacerBarEdge:String = "assets/images/gridunitplacer/gridplacer_baredge.png";
	public static final gridUnitPlacerFade:String = "assets/images/gridunitplacer/gridplacer_fade.png";
	public static final spBarBaseHeight:Int = 140;
	public static final spBarMaxHeight:Int = 540;
	public static final spBarTopPath:String = "assets/images/gridunitplacer/gridUnitPlacer_spTop";
	public static final spBarMidPath:String = "assets/images/gridunitplacer/gridUnitPlacer_spMid.png";
	public static final spBarBottomPath:String = "assets/images/gridunitplacer/gridUnitPlacer_spBottom.png";
	public static final spBarTopPathBlank:String = "assets/images/gridunitplacer/gridUnitPlacer_spTop_blank";
	public static final spBarMidPathBlank:String = "assets/images/gridunitplacer/gridUnitPlacer_spMid_blank.png";
	public static final spBarBottomPathBlank:String = "assets/images/gridunitplacer/gridUnitPlacer_spBottom_blank.png";
	public static final spBarBadPath:String = "assets/images/gridunitplacer/gridUnitPlacer_spBad.png";
	// Items
	public static final itemDataFolder:String = "assets/data/items/";
	public static final itemDataPrefix:String = "item_";
	public static final itemDataPath:String = itemDataFolder + itemDataPrefix;
	public static final itemSmallIconPath:String = "assets/images/item/itemsmall/itemsmall_";
	public static final itemBigIconPath:String = "assets/images/item/itembig/itembig_";
	public static final itemCategories:Array<String> = [
		"HP",
		"MP",
		"Status Effect",
		"Key"
	];
	public static final itemMenuBgPath:String = "assets/images/item/bg.png";
	public static final itemMenuTopRightPath:String = "assets/images/item/topright.png";
	public static final itemMenuArrowPath:String = "assets/images/item/arrow.png";

	// battle misc
	public static final battleMiscGraphicPath:String = "assets/images/battlemisc/battlemisc_";
	//
	// OVERWORLD STUFF !!
	//
	// Pixel Sizing
	public static final overworldPixelScale:Float = 3;
	// Characters
	public static final playerCharacterName:String = "robin";
	public static final characterDataFolder:String = "assets/data/characters/";
	public static final characterDataPrefix:String = "character_";
	public static final characterDataPath:String = characterDataFolder + characterDataPrefix;
	public static final characterGraphicPath:String = "assets/images/characters/character_";
	public static final characterSpeed:Float = 300;
	public static final characterSpeedDiagonal:Float = characterSpeed * .707;
	public static final characterWalkFps:Int = 5;
	// Rooms
	public static final roomDataFolder:String = "assets/data/rooms/";
	public static final roomDataPrefix:String = "room_";
	public static final roomDataPath:String = roomDataFolder + roomDataPrefix;
	public static final roomMusicPath:String = musicPath + "area_";
	// Tilemaps
	public static final ogmoFilePath:String = "assets/data/tilemaps/Spirit-INTEL.ogmo";
	public static final tilemapsDataPath:String = "assets/data/tilemaps/tilemap_";
	// Tilesets
	public static final tilesetDataFolder:String = "assets/data/tilesets/";
	public static final tilesetDataPrefix:String = "tileset_";
	public static final tilesetDataPath:String = tilesetDataFolder + tilesetDataPrefix;
	public static final tilesetGraphicPath:String = "assets/images/tileset/tileset_";
	// Encounters
	public static final encounterCooldown:Float = 3.5;
	// Doors
	public static final doorGraphicPath:String = "assets/images/doors/door_";
	public static final doorDataFolder:String = "assets/data/doors/";
	public static final doorDataPrefix:String = "door_";
	public static final doorDataPath:String = doorDataFolder + doorDataPrefix;
	public static final doorOpenUpSoundPath:String = Constants.sfxPath + "dooropenup_";
	public static final doorOpenDownSoundPath:String = Constants.sfxPath + "dooropendown_";
	public static final doorLockSoundPath:String = Constants.sfxPath + "doorlock_";
	// Chests
	public static final chestGraphicPath:String = "assets/images/chest/chest_";
	public static final chestDataFolder:String = "assets/data/chest/";
	public static final chestDataPrefix:String = "chest_";
	public static final chestDataPath:String = doorDataFolder + doorDataPrefix;
	public static final chestOpenSoundPath:String = Constants.sfxPath + "chest_";
	// Props
	public static final propDataFolder:String = "assets/data/props/";
	public static final propDataPrefix:String = "prop_";
	public static final propDataPath:String = propDataFolder + propDataPrefix;
	public static final propImagePath:String = "assets/images/props/prop_";
	// Scrolling Props
	public static final scrollingPropDataFolder:String = "assets/data/scrollingprops/";
	public static final scrollingPropDataPrefix:String = "scrollingprop_";
	public static final scrollingPropDataPath:String = scrollingPropDataFolder + scrollingPropDataPrefix;
	public static final scrollingPropImagePath:String = "assets/images/scrollingprops/scrollingprop_";
	// Scripts
	public static final roomScriptPath:String = "assets/data/roomscripts/roomscript_";
	// Lighting
	public static final lightSourceGraphicPath:String = "assets/images/lightsources/lightsource_";
	public static final lightSourceDataFolder:String = "assets/data/lightsources/";
	public static final lightSourceDataPrefix:String = "lightsource_";
	public static final lightSourceDataPath:String = lightSourceDataFolder + lightSourceDataPrefix;
	// Overworld Misc
	public static final overworldMiscGraphicPath:String = "assets/images/overworldmisc/overworldmisc_";
	// Cutscenes
	public static final overworldCutsceneGraphicPath:String = "assets/images/cutscene/cutscene_";
	// Chapter intro
	public static final chapterIntroGraphicPath:String = "assets/images/chapterintro/chapterintro_";
	// Chapter end
	public static final chapterEndGraphicPath:String = "assets/images/chapterend/chapterend_";
	// Footsteps
	public static final footstepDataFolder = "assets/data/footstep/";
	public static final footstepDataPrefix = "footstep_";
	public static final footstepDataPath = footstepDataFolder + footstepDataPrefix;
	public static final footstepGraphicPath:String = "assets/images/footstep/footstep_";
	// Save spots
	public static final saveSpotGraphicPath:String = "assets/images/savespots/savespot_";
	public static final saveSpotDataFolder:String = "assets/data/savespots/";
	public static final saveSpotDataPrefix:String = "savespot_";
	public static final saveSpotDataPath:String = saveSpotDataFolder + saveSpotDataPrefix;
	// Player Menu
	public static final playerMenuBgLeftUp:String = "assets/images/playermenu/bg/bg_leftUp.png";
	public static final playerMenuBgLeft:String = "assets/images/playermenu/bg/bg_left.png";
	public static final playerMenuBgLeftDown:String = "assets/images/playermenu/bg/bg_leftDown.png";
	public static final playerMenuBgRightUp:String = "assets/images/playermenu/bg/bg_rightUp.png";
	public static final playerMenuBgRight:String = "assets/images/playermenu/bg/bg_right.png";
	public static final playerMenuBgRightDown:String = "assets/images/playermenu/bg/bg_rightDown.png";
	public static final playerMenuBgTop:String = "assets/images/playermenu/bg/bg_top.png";
	public static final playerMenuBgBottom:String = "assets/images/playermenu/bg/bg_bottom.png";
	public static final playerMenuStatusNamePlatePath:String = "assets/images/playermenu/status/status_nameplate.png";
	public static final playerMenuStatusRobinAuraPath:String = "assets/images/playermenu/status/status_robinaura.png";
	public static final playerMenuPolaroidBorderPath:String = "assets/images/playermenu/polaroid/polaroid_border.png";
	public static final playerMenuPolaroidBorderShadowPath:String = "assets/images/playermenu/polaroid/polaroid_borderShadow.png";
	public static final playerMenuPolaroidBgPath:String = "assets/images/playermenu/polaroid/bg/polaroidbg_";
	public static final playerMenuPolaroidScriptPath:String = "assets/data/playermenu/polaroid.hxc";
	public static final playerMenuPolaroidImgPath:String = "assets/images/playermenu/polaroid/img/polaroidimg_";
	public static final playerMenuUnitSelectorWidth:Int = 420;
	public static final playerMenuUnitSelectorHeight:Int = 100;
	public static final playerMenuUnitSelectorBarOverlayPath:String = "assets/images/playermenu/unitselector/unitselector_baroverlay.png";
	// Money
	public static final moneyBoxBg:String = "assets/images/money/moneybox.png";
	// CHARACTER FOLLOWING
	public static final followingFrameDelay:Int = 7;
	public static final followingDistanceToCatchUp:Float = 40;
	public static final followingCatchUpSpeed:Float = 7;
	//
	// DIALOGUE STUFF !!
	//
	public static final dialogueBoxGraphicPath:String = "box";
	public static final dialogueNameBoxGraphicPath:String = "nameBox";
	public static final dialogueNameBoxLeftEndGraphicPath:String = "nameBoxLeft";
	public static final dialogueNameBoxRightEndGraphicPath:String = "nameBoxRight";
	public static final dialogueGraphicsPath:String = "assets/images/dialogue/";
	public static final dialogueSoundPath:String = "assets/sounds/dialogue/";
	//
	// MAIN MENU
	//
	public static final mainMenuStartingY:Float = #if debug 300 #else 350 #end;
	public static final mainMenuLogoPath:String = "assets/images/mainmenu/gameLogo.png";
	public static final mainMainBgPath:String = "assets/images/mainmenu/bg.png";
	public static final mainMenuIntroTime:Float = .5;
	// Config
	public static final configMenuArrowPath:String = "assets/images/config/configarrow.png";
	public static final configMenuMiddlePos:Float = 750;
	//
	// SAVE !!! STUFF !!!
	//
	// story flags
	public static final storyFlagsDataFolder:String = "assets/data/storyflags/";
	public static final storyFlagsDataPath:String = storyFlagsDataFolder + "storyflag_";
	// saveloadmenu
	public static final saveLoadMenuSaveWindowGraphicPath:String = "assets/images/saveloadmenu/saveWindow.png";
	public static final saveLoadMenuSaveWindowArrowGraphicPath:String = "assets/images/saveloadmenu/saveWindowArrow.png";
	public static final saveLoadMenuCallIconGraphicPath:String = "assets/images/saveloadmenu/saveWindowPhone.png";
	public static final saveLoadMenuCallIconNotStartedGraphicPath:String = "assets/images/saveloadmenu/saveWindowPhoneNotStarted.png";
	public static final saveLoadMenuDividerGraphicPath:String = "assets/images/saveloadmenu/saveWindowDivider.png";
	public static final saveLoadMenuBgGraphicPath:String = "assets/images/saveloadmenu/bg/savebg_";
	// time
	public static final timeTrackerStates:Array<Dynamic> = [OverworldState, PlayState];
	public static final timeTrackerExcludedSubStates:Array<Dynamic> = [SaveLoadMenu];
	//
	// BASE STUFF ??
	//
	public static final startingRoom:String = "factory_intro";
	public static final fontName:String = "assets/fonts/BestFontEver-Regular.ttf";
	//
	// SAVE STUFF
	//
	public static final saveFileName:String = "s";
	public static final maxSaveFiles:Int = 2;
	public static final configFileName:String = "c";
	//
	// PRELOAD SHIT
	//
	public static var baseCachableAudios(get, never):Array<String>;
	public static function get_baseCachableAudios():Array<String>
	{
		var audios:Array<String> = [];

		// ui sfx
		audios.push(sfx_ui_select);
		audios.push(sfx_ui_back);
		audios.push(sfx_ui_scroll);

		// dialogue. should be cached always since dialogue is pretty much everywhere
		for(sfx in CtUtil.findFilesInPath(Constants.dialogueSoundPath, [".ogg"], true, true)){
			audios.push(sfx);
		}

		return audios;
	}
}