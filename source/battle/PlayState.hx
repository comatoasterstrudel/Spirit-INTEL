package battle;

import battle.ui.turnorder.TurnOrderInfo;

class PlayState extends FlxState
{
	public static var eventManager:CtEventManager;
	
	public static var battleName:String = "test";
	public static var battleData:BattleData;
	public static var battleType:BattleType;

	// CAMERAS
	var camGame:CtCamera;
	var camUI:FlxCamera;
	var camDialogue:FlxCamera;
	var cameraTrackerType:BattleCameraTrackingType = CENTERED;	

	// BG STUFF
	var bg:BattleBackground;
	var bgLine:CtSprite;

	// GRID STUFF
	var gridSize:FlxPoint = FlxPoint.get();

	var allyGrid:Grid;
	var enemyGrid:Grid;

	var allyGridBg:GridBackground;
	var enemyGridBg:GridBackground;

	var grids:Array<Grid> = [];
	
	var gridSelectorOptions:Array<Array<CtMenuOption>> = [];
	var gridSelectorSpaces:Array<GridSpace> = [];

	var currentSelectedGridSpace:FlxSprite;

	var gridUnitPlacer:GridUnitPlacer;
	
	// UI STUFF
	var statusEffectBars:StatusEffectBars;

	var miniHealthBars:MiniHealthBars;

	var turnAttentionAnim:TurnAttentionAnim;
 
	var turnOrderDisplay:TurnOrderDisplay;
	
	var bottomBar:BottomBar;
	
	var damageTexts:FlxTypedGroup<DamageText>;

	public var damageTextSignal = new FlxTypedSignal<Unit->String->FlxColor->Void>();
	
	var roundAnim:RoundAnim;
	
	var inspectingSpr:CtSprite;

	var dialogueBox:CtDialogueBox;
	var dialogueBg:CtSprite;
	var onDialogueComplete:Void->Void;

	var statusEffectInfoBox:StatusEffectInfoBox;

	// MENU MANAGERS
	var menuManagerPlayerUI:CtMenuManager;
	var menuManagerGridSelector:CtMenuManager;
	var menuManagerUnitInspector:CtMenuManager;
	var menuManagerStatusInspector:CtMenuManager;
	var menus:Array<CtMenuManager> = [];
	
	// GAME STUFF

	var units:Array<Unit> = [];
	var allyUnitGroup:FlxTypedGroup<Unit>;
	var enemyUnitGroup:FlxTypedGroup<Unit>;
	var allyBossEffectGroup:FlxTypedGroup<UnitBossEffect>;
	var enemyBossEffectGroup:FlxTypedGroup<UnitBossEffect>;

	var roundNum:Int = 0;
	var turnNum:Int = 0;
	var turnOrder:Array<Unit> = [];
	var turnOrderInfo:Array<TurnOrderInfo> = [];

	var currentTurnUnit:Unit;

	var uiStatus:UIStatus = INACTIVE;
	
	var disableInspectButton:Bool = false;
	var disableEndTurnButton:Bool = false;

	var selectedSkill:SkillData;

	// EXIT
	var exitProgress:Float = 0;
	
	// DEATH EFFECT
	var deathEffects:Array<DeathEffect> = [];
	
	// SCRIPTS
	var scripts:Array<CtScript> = [];
	
	// EXP
	var expReward:Int = 0;
	var moneyReward:Float = 0;

	public static var battleFrozen:Bool = false;
	public static var preventBattleEnding:Bool = false;

	// STATUS INSPECTOR
	var currentStatusInspectorUnit:Unit;

	// groverhaus
	var loadBearingUnitKilled:Bool = false;

	//ITEMS

	/**
	 * Is the item button active at all?
	**/
	var itemsAllowed:Bool = Save.allowItems;
 
	/**
	 *  should items be allowed this turn?
	**/
	var itemsActive:Bool = false;

	var itemsMenu:PlayerMenuPageItems;
	var itemsMenuBg:CtSprite;
	var currentItem:String = "";

	// MOVEMENT
	public static var movedThisTurn:Bool = false;

	override public function create()
	{
		persistentUpdate = true;
		
		eventManager = new CtEventManager();
		eventManager.reset();
		
		battleFrozen = false;
		preventBattleEnding = false;
		
		loadBattle();

		setupCameras();
		setUpBg();
		setUpGrids();
		setUpUI();
		setUpMenus();
		addInitialUnits();
		
		setUpScripts();

		cacheAudio();

		if(FlxG.sound.music == null && battleData.music != "") setUpMusic(battleData);

		doIntroAnim();
		
		#if debug
		addDebugFunctions();
		#end
		
		super.create();
	}

	override public function update(elapsed:Float)
	{
		super.update(elapsed);
		removeUnusedDamageTexts();
		updateDeathEffects(elapsed);
		for (menu in menus)
		{
			menu.update();
		}
		if (CtControls.checkInput("exit", PRESSED))
		{
			exitProgress += elapsed;

			if (exitProgress >= Constants.exitTime)
			{	
				FlxG.switchState(LevelSelectorState.new);
			}
		}
		else
		{
			exitProgress = 0;
		}
		eventManager.update();
		handleCamera(elapsed);

		if(uiStatus == GRID_INSPECT || uiStatus == GRID_PLACER_INSPECT){
			inspectingSpr.lerpManager.targetAlpha = .3;
		} else {
			inspectingSpr.lerpManager.targetAlpha = 0;
		}

		executeScriptFunction("update", [elapsed]);
	}
	
	/**
	 * Call this to initialize this battles JSON file
	 */
	function loadBattle():Void
	{
		battleData = Registry.get(BattleData, battleName);

		bgColor = FlxColor.GRAY;

		gridSize.set(battleData.gridSizeX, battleData.gridSizeY);
	}

	/**
	 * call this to add the flxcameras that the game uses hehehe
	 */
	function setupCameras():Void
	{
		camGame = new CtCamera();
		camGame.bgColor.alpha = 0;
		camGame.lerpManager.lerpX = true;
		camGame.lerpManager.lerpY = true;
		camGame.lerpManager.lerpSpeed = Constants.battleCameraMovementSpeed;
		FlxG.cameras.add(camGame, true);

		camUI = new FlxCamera();
		camUI.bgColor.alpha = 0;
		FlxG.cameras.add(camUI, false);

		camDialogue = new FlxCamera();
		camDialogue.bgColor.alpha = 0;
		FlxG.cameras.add(camDialogue, false);
	}
	
	function handleCamera(elapsed:Float):Void
	{
		var scrollPoint = FlxPoint.get();

		switch (cameraTrackerType)
		{
			case CENTERED:
				scrollPoint.set(0, 0);
			case UNIT | GRID:
				var trackableSpr:FlxSprite = new FlxSprite();

				if (cameraTrackerType == UNIT)
				{
					trackableSpr = currentTurnUnit;
				}
				else if (cameraTrackerType == GRID)
				{
					trackableSpr = currentSelectedGridSpace;
				}

				scrollPoint.set(-(((FlxG.width / 2) - (trackableSpr.x + trackableSpr.width / 2)) * Constants.battleCameraMovementX),
					-(((FlxG.height / 2) - (trackableSpr.y + trackableSpr.height / 2))) * Constants.battleCameraMovementY);
		}

		camGame.lerpManager.targetPosition.set(scrollPoint.x, scrollPoint.y);
	}
	
	/**
	 * Call this to add the background sprites
	 */
	function setUpBg():Void
	{
		bg = new BattleBackground(battleData);
		bg.camera = camGame;
		add(bg);
		
		var sizing = Grid.calculateGridSize(gridSize);

		bgLine = new CtSprite().createColorBlock(FlxG.width * 2, Std.int(sizing.y + Constants.gridSize), FlxColor.WHITE);
		bgLine.alpha = (.5 * bg.data.gridBgAlpha);
		bgLine.screenCenter(X);
		bgLine.y = (FlxG.height / 2 - bgLine.height / 2) + Constants.uiYOffset;
		bgLine.camera = camGame;
		add(bgLine);
	}

	/**
	 * Call this to initialize the grids
	 */
	function setUpGrids():Void
	{
		var sizing = Grid.calculateGridSize(gridSize);
		var midPointX = FlxG.width / 2 - (sizing.x / 2);
		var midPointY = (bgLine.y + bgLine.height / 2) - (sizing.y / 2);
		var spacing:Float = sizing.x + 15;

		allyGrid = new Grid(gridSize, FlxPoint.get(midPointX - (spacing), midPointY));
		allyGrid.camera = camGame;

		enemyGrid = new Grid(gridSize, FlxPoint.get(midPointX + (spacing), midPointY));
		enemyGrid.camera = camGame;

		enemyGridBg = new GridBackground(enemyGrid);
		enemyGridBg.camera = camGame;
		add(enemyGridBg);

		add(enemyGrid);

		enemyBossEffectGroup = new FlxTypedGroup<UnitBossEffect>();
		enemyBossEffectGroup.camera = camGame;
		add(enemyBossEffectGroup);

		enemyUnitGroup = new FlxTypedGroup<Unit>();
		enemyUnitGroup.camera = camGame;
		add(enemyUnitGroup);

		if (!battleData.disableUnitPlacer)
		{
			gridUnitPlacer = new GridUnitPlacer(allyGrid, enemyGrid);
			gridUnitPlacer.camera = camGame;
			add(gridUnitPlacer);	
		}

		allyGridBg = new GridBackground(allyGrid);
		allyGridBg.camera = camGame;
		add(allyGridBg);

		add(allyGrid);

		allyBossEffectGroup = new FlxTypedGroup<UnitBossEffect>();
		allyBossEffectGroup.camera = camGame;
		add(allyBossEffectGroup);

		allyUnitGroup = new FlxTypedGroup<Unit>();
		allyUnitGroup.camera = camGame;
		add(allyUnitGroup);

		grids = [allyGrid, enemyGrid];
		updateGridSelectorOptions();
	}

	/**
	 * Call this to set up the UI needed for the game
	 */
	function setUpUI():Void
	{
		statusEffectBars = new StatusEffectBars();
		statusEffectBars.camera = camGame;
		add(statusEffectBars);

		miniHealthBars = new MiniHealthBars();
		miniHealthBars.camera = camGame;
		add(miniHealthBars);

		turnAttentionAnim = new TurnAttentionAnim();
		turnAttentionAnim.camera = camGame;
		add(turnAttentionAnim);

		bottomBar = new BottomBar(bg.data.uiStyle);
		bottomBar.camera = camUI;
		add(bottomBar);
		
		inspectingSpr = new CtSprite().createFromImage(Constants.inspect2ButtonGraphicPath);
		inspectingSpr.alpha = 0;
		inspectingSpr.setPosition(bottomBar.inspect.x, bottomBar.inspect.y);
		inspectingSpr.lerpManager.targetAlpha = 0;
		inspectingSpr.lerpManager.lerpSpeed = 15;
		inspectingSpr.lerpManager.lerpAlpha = true;
		inspectingSpr.camera = camUI;
		add(inspectingSpr);

		damageTexts = new FlxTypedGroup<DamageText>();
		damageTexts.camera = camGame;
		add(damageTexts);
		
		damageTextSignal.add(function(unit:Unit, text:String, color:FlxColor)
		{
			damageTexts.add(new DamageText(unit, text, color));
		});

		roundAnim = new RoundAnim();
		add(roundAnim);

		turnOrderDisplay = new TurnOrderDisplay(gridSize);
		turnOrderDisplay.camera = camGame;
		turnOrderDisplay.scrollFactor.set(0, 0);
		add(turnOrderDisplay);

		dialogueBg = new CtSprite().createColorBlock(FlxG.width, FlxG.height, FlxColor.BLACK);
		dialogueBg.alpha = .6;
		dialogueBg.kill();
		dialogueBg.camera = camUI;
		add(dialogueBg);

		dialogueBox = new CtDialogueBox();
		dialogueBox.camera = camDialogue;
		add(dialogueBox);
		dialogueBox.onComplete.add(endDialogues);

		statusEffectInfoBox = new StatusEffectInfoBox();
		statusEffectInfoBox.camera = camGame;
		statusEffectInfoBox.kill();

		itemsMenuBg = new CtSprite().createColorBlock(FlxG.width, FlxG.height, FlxColor.WHITE);
		itemsMenuBg.alpha = .75;
		itemsMenuBg.camera = camUI;
		itemsMenuBg.kill();
		add(itemsMenuBg);

		itemsMenu = new PlayerMenuPageItems(null, true);
		if(Save.allowItems && checkItemValidity()){
			itemsMenu.setActivePage();
			itemsMenu.removeActivePage();
		}
        itemsMenu.camera = camUI;
        itemsMenu.kill();
		add(itemsMenu);

		itemsMenu.exitSignal.add(function():Void{
			closeItemsMenu();
		});

		itemsMenu.clickSignal.add(function(item:String):Void{
			startUsingItem(item);
		});
	}

	/**
	 * Call this to set up the different menus used for the games ui
	 */
	function setUpMenus():Void
	{
		// init menuManagerPlayerUI
		menuManagerPlayerUI = new CtMenuManager();
		add(menuManagerPlayerUI.addCursor(menuMakeCursor(), 20, false));
		// init menuManagerGridSelector
		menuManagerGridSelector = new CtMenuManager();
		var gridSelectorCursor = menuMakeCursor();
		gridSelectorCursor.camera = camGame;
		add(menuManagerGridSelector.addCursor(gridSelectorCursor, 20, false));
		menuManagerGridSelector.selectSoundPath = Constants.sfx_ui_gridSelect;
		menuManagerGridSelector.scrollRackSoundPath = Constants.sfx_ui_gridScroll;
		menuManagerGridSelector.scrollSelectedSoundPath = Constants.sfx_ui_gridScroll;
		// init menuManagerUnitInspector
		menuManagerUnitInspector = new CtMenuManager();
		add(menuManagerUnitInspector.addCursor(menuMakeCursor(), 20, false));
		// init menuManagerStatusInspector
		var statusInspectorCursor = menuMakeCursor();
		statusInspectorCursor.camera = camGame;
		menuManagerStatusInspector = new CtMenuManager();
		add(menuManagerStatusInspector.addCursor(statusInspectorCursor, 10, false));

		statusEffectInfoBox.cursor = statusInspectorCursor;
		add(statusEffectInfoBox);

		menus = [menuManagerPlayerUI, menuManagerGridSelector, menuManagerUnitInspector, menuManagerStatusInspector];
	}

	function menuMakeCursor():Cursor
	{
		var cursor = new Cursor(Constants.cursorArrowGraphic);
		cursor.camera = camUI;
		return cursor;
	}
	
	/**
	 * Call this to add the units listed in this battles JSON file to the field
	 */
	function addInitialUnits():Void
	{
		for (unit in battleData.allyUnits)
		{
			placeUnit({
				unitID: unit.id, 
				grid: allyGrid, 
				position: unit.position, 
				controllable: true, 
				level: unit.level, 
				doAnim: false, 
				placedByPlayer: false, 
				tag: unit.tag
			});
		}
		for (unit in battleData.enemyUnits)
		{
			placeUnit({
				unitID: unit.id, 
				grid: enemyGrid, 
				position: unit.position, 
				controllable: false, 
				level: unit.level, 
				doAnim: false, 
				placedByPlayer: false, 
				tag: unit.tag
			});
		}
	}
	
	function placeUnit(placement:UnitPlacementInfo):Void
	{
		if(placement.doAnim == null) placement.doAnim = true;
		if(placement.placedByPlayer == null) placement.placedByPlayer = false;
		if(placement.tag == null) placement.tag = "";

		if (placement.position.x >= gridSize.x || placement.position.y >= gridSize.y)
		{
			FlxG.log.error("Can't place unit \"" + placement.unitID + "\" at " + placement.position.x + ", " + placement.position.y + ". Out of bounds!");
			return;
		}
		
		if (Grid.getGridSpaceFromGrid(placement.grid, placement.position).unit != null)
		{
			FlxG.log.error("Can't place unit \"" + placement.unitID + "\" at " + placement.position.x + ", " + placement.position.y + ". Occupied!");
			return;
		}
		
		var unit = new Unit(placement.unitID, placement.grid, placement.position, placement.controllable, placement.level, placement.placedByPlayer, placement.tag);
		unit.camera = camGame;

		var bossEffect:UnitBossEffect = null;

		if(unit.data.isBoss){
			bossEffect = new UnitBossEffect(unit, placement.controllable ? allyBossEffectGroup : enemyBossEffectGroup);
		}

		unit.onDeath.add(function():Void{
			if(battleData.loadBearingUnit != "" && unit.tag == battleData.loadBearingUnit) {
				loadBearingUnitKilled = true;
			}
		});

		if (placement.controllable)
		{
			if(bossEffect != null) allyBossEffectGroup.add(bossEffect);
			allyUnitGroup.add(unit);
		}
		else
		{
			expReward += Std.int(unit.data.expReward * (unit.level / 1.5));

			moneyReward += Std.int(unit.data.moneyReward * (unit.level / 3));

			if(bossEffect != null) enemyBossEffectGroup.add(bossEffect);
			enemyUnitGroup.add(unit);
		}

		placement.grid.placeUnit(unit);

		if (placement.doAnim)
			unit.doEntranceAnimation();

		units.push(unit);
		statusEffectBars.addNewBar(unit);
		miniHealthBars.addNewBar(unit);
	}

	function placeUnitChain(placements:Array<UnitPlacementInfo>, ?onComplete:Void->Void, ?onPlace:Int->Void):Void{
		for(i in 0...placements.length){
			var placement = placements[i];
			
			new FlxTimer().start(0.22 * i, function(f):Void{
				placeUnit(placement);
				if(onPlace != null) onPlace(i);
				
				if(i == placements.length - 1 && onComplete != null){
					new FlxTimer().start(1, function(f):Void{
						onComplete();
					});
				}
			});
		}
	}

	function moveUnit(unit:Unit, grid:Grid, position:FlxPoint):Void{
		unit.grid.removeUnit(unit);

		unit.position = position;

		grid.placeUnit(unit);

		unit.doEntranceAnimation();
	}

	/**
	 * Call this to remove a unit!!! this will delete its hp bar, its slot in the turn order and remove it from its grid
	 * @param unit the unit to remove from tjhe game
	 */
	function removeUnit(unit:Unit):Void
	{
		statusEffectBars.removeBarByUnit(unit);
		miniHealthBars.removeBarByUnit(unit);

		var offset:Int = 0;

		for (i in 0...turnOrder.length)
		{
			if (turnOrder[i] == unit)
			{
				if (i <= turnNum)
				{
					offset--;
				}
			}
		}
	
		var unitsToRemove:Array<Unit> = [];

		for(unitss in turnOrder){
			if(unitss.uniqueUnitID == unit.uniqueUnitID) unitsToRemove.push(unitss);
		}
		
		for(newUnit in unitsToRemove){
			turnOrder.remove(newUnit);
		}
		
		var unitsToRemove2:Array<TurnOrderInfo> = [];

		for(info in turnOrderInfo){
			if(info.unit.uniqueUnitID == unit.uniqueUnitID){
				unitsToRemove2.push(info);
			}
		}

		for(newInfo in unitsToRemove2){
			turnOrderInfo.remove(newInfo);
		}
		
		turnNum += offset;
		turnOrderDisplay.updateTurnOrderDisplay(turnOrder);
		
		for (grid in grids)
		{
			for (space in grid.spaces)
			{
				if (space.unit != null && space.unit.uniqueUnitID == unit.uniqueUnitID)
				{
					space.unit = null;
					break;
				}
			}
		}

		var effectGroup = (unit.controllable ? allyBossEffectGroup : enemyBossEffectGroup);
		for(bossEffect in effectGroup.members){
			if(bossEffect.unit != null && bossEffect.unit.uniqueUnitID == unit.uniqueUnitID){
				effectGroup.remove(bossEffect, true);
				bossEffect.destroy();
				bossEffect = null;
				break;
			}
		}

		unit.grid.removeUnit(unit);
		if(unit.controllable) allyUnitGroup.remove(unit, true); else enemyUnitGroup.remove(unit, true);
		units.remove(unit);
		unit.destroy();
		unit = null;
	}
	
	function getUnitByTag(tag:String):Unit
	{
		for(unit in units){
			if(unit.tag == tag) return unit;
		}

		return null;
	}

	public static function setUpMusic(battleData:BattleData):Void
	{
		var path = Constants.battleDataMusicPath + battleData.music + ".ogg";

		if (battleData.music != "" && Assets.exists(path))
		{
			CtSound.playMusic(path);
			FlxG.sound.music.fadeIn(1, 0, FlxG.sound.music.volume);
		}
	}
	
	/**
	 * Call this to advance the battle turn
	 * @param amount How many turns to advance by. Defaults to 1
	 */
	function advanceTurn(amount:Int = 1):Void
	{
		eventManager.addEvent(function()
		{			
			doDeathCheck();

			eventManager.addEvent(function():Void
			{
				executeScriptFunction("onAdvanceTurn", []);

				if(battleFrozen){
					return;
				}

				turnNum += amount;

				if (turnNum >= turnOrder.length)
				{
					advanceRound();
					return;
				}

				updateTurn();

				executeScriptFunction("postAdvanceTurn", []);

				if(battleFrozen){
					return;
				}

				itemsActive = checkItemValidity();
				
				if (currentTurnUnit.controllable){
					bottomBar.addMenu();
					killDisabledButtons();
					movedThisTurn = false;
					bottomBar.move.updateBox();
				}

				turnAttentionAnim.doAnim(currentTurnUnit);

				allyGrid.updateHighlightedSpace(Constants.color_ally.getLightened(Constants.gridHighlightVal), currentTurnUnit);
				enemyGrid.updateHighlightedSpace(Constants.color_enemy.getLightened(Constants.gridHighlightVal), currentTurnUnit);
				
				cameraTrackerType = UNIT;
				
				new FlxTimer().start(Constants.turnAttentionAnimTime, function(f):Void
				{
					applySingleUnitStatusEffects(currentTurnUnit, "startOfTurn");

					eventManager.addEvent(function():Void
					{
						doDeathCheck();

						if (!currentTurnUnit.dead)
						{
							eventManager.addEvent(function():Void
							{
								if (currentTurnUnit.controllable)
								{
									startAllyTurn();
								}
								else
								{
									startEnemyTurn();
								}
							});	
						}
						else
						{
							advanceTurn();
						}
					});
				});
			});
		});
	}

	function updateTurn():Void{
		currentTurnUnit = turnOrder[turnNum];
		turnOrderDisplay.updateCurrentTurnWithID(turnNum);
		bottomBar.updateCurrentUnit(currentTurnUnit);
		turnOrderDisplay.topBar.updateCurrentUnit(currentTurnUnit);
	}

	/**
	 * Call this to advance the battle round.
	 */
	function advanceRound(?enableUI:Bool = false):Void
	{
		roundNum+= 1;

		calculateTurnOrder();

		turnNum = 0;

		cameraTrackerType = CENTERED;

		allyGrid.updateHighlightedSpace(Constants.color_ally.getLightened(Constants.gridHighlightVal), null);
		enemyGrid.updateHighlightedSpace(Constants.color_enemy.getLightened(Constants.gridHighlightVal), null);
				
		bottomBar.updateCurrentUnit(null);
		turnOrderDisplay.topBar.updateCurrentUnit(null);
		turnOrderDisplay.updateCurrentTurn(null);

		roundAnim.doAnim("Round " + roundNum, function():Void
		{
			if (enableUI)
			{
				new FlxTimer().start(0.1, function(f):Void
				{
					bottomBar.visible = true;
					turnOrderDisplay.visible = true;
					miniHealthBars.visible = true;
					statusEffectBars.visible = true;

					bottomBar.updateCurrentUnit(null);
					turnOrderDisplay.topBar.updateCurrentUnit(null);
					turnOrderDisplay.updateCurrentTurn(null);

					for (ui in [bottomBar, turnOrderDisplay])
					{
						ui.alpha = 0;
						FlxTween.tween(ui, {alpha: 1}, Constants.turnAttentionAnimTime / 1.5);
					}
					advanceTurn(0);
				});
			}
			else
			{
				advanceTurn(0);
			}
		});
	}

	/**
	 * Call this to start an ally units turn
	 */
	function startAllyTurn():Void
	{
		movedThisTurn = false;

		uiStatus = SELECTING_SKILLS;
		
		setAllyMenuOptions();

		menuManagerPlayerUI.enable(true);
		
		menuManagerPlayerUI.playScrollSelectedSound = false;
		menuManagerPlayerUI.changeSelection(Save.allowMovement ? 1 : 0);
		menuManagerPlayerUI.playScrollSelectedSound = true;

		cameraTrackerType = UNIT;

		executeScriptFunction("onStartPlayerTurn", []);
	}

	function setAllyMenuOptions():Void{
		var menuOptions:Array<Array<CtMenuOption>> = [[]];

		// movement

		bottomBar.move.updateBox();

		if(Save.allowMovement && !movedThisTurn){
			menuOptions[0].push({
				sprite: bottomBar.move.outlineSprite,
				cursorDirection: UP,
				clickFunction: function(spr:FlxSprite):Void{
					updateGridSelectorOptions("adjacent", true);
					
					if(gridSelectorOptions.length > 0){
						uiStatus = GRID_MOVING;
						menuManagerPlayerUI.disable(false);

						new FlxTimer().start(0.001, function(f):Void{
							addGridSelector();
						});
					} else {
						bottomBar.updateText("No available spaces!");
						bottomBar.shakeText();
					}
				}, 
				hoverFunction: function(f):Void{
					bottomBar.updateText("Move to an adjacent tile");
				}
			});
		}

		// skills

		for(i in getSkillIconMenuOptions()){
			menuOptions[0].push(i);
		}

		// items

		if(itemsAllowed && itemsActive){
			menuOptions[0].push({
				sprite: bottomBar.item.outlineSprite,
				cursorDirection: UP,
				clickFunction: function(spr:FlxSprite):Void{
					openItemsMenu();
				},
				hoverFunction: function(f):Void{
					bottomBar.updateText("Use an item");
				}
			});
		}

		// inspect

		if(!disableInspectButton){
			menuOptions[0].push({
				sprite: bottomBar.inspect,
				cursorDirection: UP,
				clickFunction: function(spr:FlxSprite):Void
				{
					menuManagerPlayerUI.disable(false);
					uiStatus = GRID_INSPECT;
					bottomBar.removeMenu();
					new FlxTimer().start(0.01, function(f):Void{
						addGridSelector();
					});
				},
				hoverFunction: function(spr:FlxSprite):Void
				{
					for (grid in grids)
					{
						grid.updateFlashingSprites([]);
					}
					updateGridSelectorOptions();
					bottomBar.updateText("View the board");
				}
			});
		}

		// end turn 

		if(!disableEndTurnButton){
			menuOptions[0].push({
				sprite: bottomBar.endTurn,
				cursorDirection: UP,
				clickFunction: function(spr:FlxSprite):Void
				{
					cameraTrackerType = CENTERED;
					endPlayerTurn();
				},
				hoverFunction: function(spr:FlxSprite):Void
				{
					for (grid in grids)
					{
						grid.updateFlashingSprites([]);
					}
					updateGridSelectorOptions();
					bottomBar.updateText("End your turn");
				}
			});
		}

		menuManagerPlayerUI.setMenuOptions(menuOptions);
	}

	/**
	 * Call this when to end a player units turn
	 */
	function endPlayerTurn():Void
	{
		menuManagerPlayerUI.disable();
		uiStatus = INACTIVE;
		doDeathCheck();

		eventManager.addEvent(function():Void
		{
			applySingleUnitStatusEffects(currentTurnUnit, "endOfTurn");
			applySingleUnitStatusEffects(currentTurnUnit, "passive");
		});

		eventManager.addEvent(function():Void
		{
			if (turnOrder[turnNum + 1] == null || !turnOrder[turnNum + 1].controllable)
				bottomBar.removeMenu();

			advanceTurn();
		});
	}

	/**
	 * Call this to start an enemy units turn
	 */
	function startEnemyTurn():Void
	{
		cameraTrackerType = UNIT;

		var aiDecision = new UnitAi(currentTurnUnit, enemyGrid, allyGrid).getSkill();

		if(aiDecision.skillData == null){ //skip
			cameraTrackerType = CENTERED;
			endEnemyTurn();

			return;
		}

		useSkill(aiDecision.skillData, aiDecision.unit, aiDecision.grid, aiDecision.position, function():Void{
			cameraTrackerType = CENTERED;

			endEnemyTurn();
		});
	}

	/**
	 * Call this when to end an enemy units turn
	 */
	function endEnemyTurn():Void
	{
		doDeathCheck();

		eventManager.addEvent(function():Void
		{
			applySingleUnitStatusEffects(currentTurnUnit, "endOfTurn");
			applySingleUnitStatusEffects(currentTurnUnit, "passive");
		});
		eventManager.addEvent(function():Void
		{
			advanceTurn();
		});
	}
	
	function getSkillIconMenuOptions():Array<CtMenuOption>
	{
		var menuOptions:Array<CtMenuOption> = [];

		for (i in bottomBar.skillIcons)
		{
			if (i.enabled)
				menuOptions.push({
					sprite: i.outlineSprite,
					cursorDirection: UP,
					clickFunction: function(spr:FlxSprite):Void
					{
						if(uiStatus == SELECTING_SKILLS){
							if(i.allowed){
								menuManagerPlayerUI.disable(false);
								new FlxTimer().start(0.01, function(f):Void // jank
								{
									uiStatus = GRID_SKILL;
									addGridSelector();		
								});
							} else {
								bottomBar.updateText("[[DARKBLUE]](NOT ENOUGH MP!)[[DARKBLUE]]");
								bottomBar.shakeText();
								i.shakeBox();
							}
						}
					},
					hoverFunction: function(spr:FlxSprite):Void
					{
						selectedSkill = i.currentSkill;

						if(uiStatus == SELECTING_SKILLS){
							for (grid in grids)
							{
								grid.updateFlashingSprites([]);
							}
							updateGridSelectorOptions(i.currentSkill.selectType);
						}
						var mpCost:Int = i.currentSkill.mpCost;
						bottomBar.updateText("[[GRAY]]" + i.currentSkill.name + "[[GRAY]]   " + i.currentSkill.description + "   [[BLUE]]MP: " + mpCost + "[[BLUE]]");
					},
					cancelFunction: function(spr:FlxSprite):Void
					{
						if(uiStatus == GRID_INSPECT || uiStatus == GRID_PLACER_INSPECT){
							menuManagerUnitInspector.disable(true);
							menuManagerGridSelector.enable();

							bottomBar.descriptionText.visible = false;
							bottomBar.descriptionText.kill();

							for(otherUnit in units){
								otherUnit.alpha = 1;
							}
						}
					}
				});
		}

		return menuOptions;
	}

	/**
	 * Call this to chekc for and remove dead units
	 */
	function doDeathCheck():Void
	{		
		for (unit in units)
		{
			if (unit.dead)
			{				
				eventManager.addEvent(function():Void
				{
					var transactionName = unit.uniqueUnitID + "_" + "deathAnim";

					eventManager.startTransaction(transactionName);

					addDeathEffect(unit);

					new FlxTimer().start(Constants.deathEffectTime, function(f):Void
					{
						removeUnit(unit);
						eventManager.finishTransaction(transactionName);
					});
				});
			}
		}

		if(!preventBattleEnding) isGameOver();
	}
	function isGameOver():Void
	{
		var alliedUnits:Int = 0;
		var enemyUnits:Int = 0;

		for (unit in units)
		{
			if (unit.dead == false)
			{
				if (unit.controllable)
					alliedUnits += 1;
				else
					enemyUnits += 1;
			}
		}

		if (alliedUnits == 0 || enemyUnits == 0 || loadBearingUnitKilled){ // game is over
			eventManager.addEvent(function():Void
			{
				eventManager.startTransaction("GAMEOVER"); // never finish this

				bottomBar.updateCurrentUnit(null);
				bottomBar.removeMenu();
				
				turnOrderDisplay.topBar.updateCurrentUnit(null);
				turnOrderDisplay.updateTurnOrderDisplay([]);

				var type:ResultType = TIE;
				
				if (loadBearingUnitKilled || alliedUnits > enemyUnits)
					type = WIN;
				else if (enemyUnits > alliedUnits)
					type = LOSS;
				else if (alliedUnits == enemyUnits)
					type = TIE;

				switch(type){
					case WIN:
						var unitsToAdd:Array<String> = [];

						for(unit in units){
							if(unit.placedByPlayer && !unitsToAdd.contains(unit.data.id)){
								unitsToAdd.push(unit.data.id);
							}
						}

						var trueExp = Std.int(FlxMath.bound((expReward + battleData.additionalExp) * battleData.expMult, 1));
						var trueMoney = FlxMath.bound((moneyReward + battleData.additionalMoney) * battleData.moneyMult, FlxG.random.float(.5, 1));

						openSubState(new VictoryScreen(unitsToAdd, trueExp, trueMoney, function():Void{
							goBackToOverworld();
						}));
					case LOSS | TIE:
						if (FlxG.sound.music != null){
							FlxG.sound.music.fadeOut(Constants.resultAnimTiming, 0, function onComplete(f):Void{
								FlxG.sound.music.destroy();
								FlxG.sound.music = null;
							});
						}

						openSubState(new ResultState(type));
				}
			});
		}
	}

	function goBackToOverworld():Void{
		FlxG.switchState(OverworldState.new);
	}
	
	function addDeathEffect(spr:FlxSprite):Void
	{
		var shader = new DeathEffect(spr);

		spr.shader = shader;

		deathEffects.push(shader);
		shader.finished.add(function():Void
		{
			deathEffects.remove(shader);
		});

		CtSound.play(Constants.sfx_bat_death);
	}

	function updateDeathEffects(elapsed:Float):Void
	{
		for (i in deathEffects)
		{
			i.update(elapsed);
		}
	}
	
	/**
	 * Call this to calculate and start the turn order for the next round
	 */
	function calculateTurnOrder(keepCurrentUnit:Bool = false):Void
	{
		var previousInfo = turnOrderInfo[turnNum];

		turnOrder = [];
		turnOrderInfo = [];

		var curTurnOrder:Array<TurnOrderInfo> = [];

		for (unit in units)
		{
			for(i in 0...unit.data.turns){
				curTurnOrder.push({unit: unit, speed: unit.data.turnSpeed[i] ?? (unit.speed.value / (i + 1)), turn: i});
			}
		}

		ArraySort.sort(curTurnOrder, function(a, b)
		{
			if (a.speed < b.speed)
				return 1;
			if (a.speed > b.speed)
				return -1;
			return 0;
		});

		for(turn in curTurnOrder){
			turnOrder.push(turn.unit);
			turnOrderInfo.push(turn);
		}

		turnOrderDisplay.updateTurnOrderDisplay(turnOrder);

		if(keepCurrentUnit && previousInfo != null){
			for(i in 0...turnOrderInfo.length){
				var turn = turnOrderInfo[i];

				if(turn.unit.uniqueUnitID == previousInfo.unit.uniqueUnitID && turn.turn == previousInfo.turn){
					turnNum = i;
					updateTurn();
					break;
				}
			}
		}
	}

	/**
	 * call this to use a skill!!!!
	 * @param skillData which skill to use
	 * @param unit which unit is using the skill
	 * @param grid which grid
	 * @param position where on the grid its being used
	 */
	function useSkill(?skillData:SkillData, ?effects:SkillEffects, ?range:SkillRange, unit:Unit, grid:Grid, position:FlxPoint, ?onFinish:Void->Void):Void
	{
		var trueRange:SkillRange = null;
		var trueEffects:SkillEffects;
		var mpCost:Int = 0;

		if(skillData != null){
			trueRange = skillData.range;
			trueEffects = skillData.effects;
			mpCost = skillData.mpCost;
		} else {
			trueRange = range;
			trueEffects = effects;
		}

		unit.mp.changeValue(-mpCost);

		var affectedSpaces = getAffectedSpacesForSkill(trueRange, unit, grid, position);
		
		eventManager.addEvent(function():Void
		{
			for (space in affectedSpaces)
			{
				if (space.unit != null)
				{ // this has a unit on it !!!
					applySkillEffects(space.unit, unit, trueEffects, skillData);
				}
			}
		});
		if (onFinish != null)
		{
			new FlxTimer().start(.01, function(f):Void
			{
				eventManager.addEvent(function():Void
				{
					onFinish();
				});	
			});
		}
	}
	
	function applySkillEffects(unit:Unit, applyingUnit:Unit, effects:SkillEffects, ?skill:SkillData = null):Void
	{
		if (effects.eff_damage > 0)
		{
			eventManager.addEvent(function():Void
			{
				if (unit != null){

					var damage:Int = 1;

					if(skill == null){
						damage = effects.eff_damage;
					} else {
						damage = calculateSkillDamage(skill, unit, applyingUnit);
					}

					unit.takeDamage(damage);	

					if(effects.eff_hpleech > 0){
						if(applyingUnit != null){
							applyingUnit.heal(Std.int(damage * effects.eff_hpleech));
						}
					}
				}			
			});
		}
		if(effects.eff_exactdamage > 0){
			eventManager.addEvent(function():Void
			{
				if (unit != null){
					unit.takeDamage(effects.eff_exactdamage);	
				}			
			});
		}
		if (effects.eff_heal > 0)
		{
			eventManager.addEvent(function():Void
			{
				if (unit != null)
					unit.heal(effects.eff_heal);
			});
		}
		if (effects.eff_mpheal > 0)
		{
			eventManager.addEvent(function():Void
			{
				if (unit != null)
					unit.healMp(effects.eff_mpheal);
			});
		}
		if (effects.eff_statuses.length > 0)
		{
			for (effect in effects.eff_statuses)
			{
				eventManager.addEvent(function():Void
				{
					if (unit != null)
						unit.applyStatusEffect(effect.id, effect.turns);
				});
			}
		}
	}

	public static function calculateSkillDamage(skill:SkillData, affectedUnit:Unit, attackingUnit:Unit):Int{
		var attackingStat:Int = 0;

		if(skill.damageType == "physical"){
			attackingStat = attackingUnit.attack.value;
		} else if(skill.damageType == "spiritual"){
			attackingStat = attackingUnit.sattack.value;
		}
		
		var passiveDamageMult:Float = 1;

		for(passive in attackingUnit.getPassiveEffects()){
			passiveDamageMult += passive.eff_damageDealt;
		}

		for(passive in affectedUnit.getPassiveEffects()){
			passiveDamageMult += passive.eff_damageTaken;
		}

		passiveDamageMult = FlxMath.bound(passiveDamageMult, 0);
		
		return(Std.int((skill.effects.eff_damage * (attackingStat / 100)) * passiveDamageMult));
	}

	public static function getAffectedSpacesForSkill(range:SkillRange, unit:Unit, grid:Grid, position:FlxPoint)
	{
		var affectedSpaces:Array<GridSpace> = [];
		if (range.rangeX >= 1 && range.rangeY >= 1)
		{
			affectedSpaces.push(Grid.getGridSpaceFromGrid(grid, position));

			for (i in 0...range.rangeX)
			{
				var gridSpaceXNeg = Grid.getGridSpaceFromGrid(grid, FlxPoint.get(affectedSpaces[0].position.x - i, affectedSpaces[0].position.y));

				if (gridSpaceXNeg != null)
				{
					if (!affectedSpaces.contains(gridSpaceXNeg))
						affectedSpaces.push(gridSpaceXNeg);
				}

				var gridSpaceXPos = Grid.getGridSpaceFromGrid(grid, FlxPoint.get(affectedSpaces[0].position.x + i, affectedSpaces[0].position.y));
				if (gridSpaceXPos != null)
				{
					if (!affectedSpaces.contains(gridSpaceXPos))
						affectedSpaces.push(gridSpaceXPos);
				}
			}

			for (i in 0...range.rangeY)
			{
				var gridSpaceYNeg = Grid.getGridSpaceFromGrid(grid, FlxPoint.get(affectedSpaces[0].position.x, affectedSpaces[0].position.y - i));

				if (gridSpaceYNeg != null)
				{
					if (!affectedSpaces.contains(gridSpaceYNeg))
						affectedSpaces.push(gridSpaceYNeg);
				}

				var gridSpaceYPos = Grid.getGridSpaceFromGrid(grid, FlxPoint.get(affectedSpaces[0].position.x, affectedSpaces[0].position.y + i));
				if (gridSpaceYPos != null)
				{
					if (!affectedSpaces.contains(gridSpaceYPos))
						affectedSpaces.push(gridSpaceYPos);
				}
			}
		}
		return affectedSpaces;
	}

	public static function getAvailableSpacesForSkillType(type:String, unit:Unit, theGrids:Array<Grid>):Array<GridSpace>
	{
		var spaces = [];

		for (grid in theGrids)
		{
			for (space in grid.spaces)
			{
				if (switch (type)
					{
						case "self": (space.unit != null && space.unit.uniqueUnitID == unit.uniqueUnitID); // the space this unit is on
						case "ally_sameRow": (unit.grid == grid
								&& space.position.y == unit.position.y); // all allies in the same row as the current unit
						case "enemy_sameRow": (unit.grid != grid
								&& space.position.y == unit.position.y); // all enemies in the same row as the current unit
						case "ally_sameColumn": (unit.grid == grid
								&& space.position.x == unit.position.x); // all allies in the same column as the current unit
						case "enemy_sameColumn": (unit.grid != grid
								&& space.position.x == unit.position.x); // all enemies in the same commumn as the current unit
						case "enemy_center": (unit.grid != grid && space.position.x == 1 && space.position.y == 1); // center enemy
						case "ally_center": (unit.grid == grid && space.position.x == 1 && space.position.y == 1); // center enemy
						case "ally_all": (unit.grid == grid); // all allies
						case "enemy_all": (unit.grid != grid); // all enemies
						case "adjacent": (unit.grid == grid && (
							space.position.x == unit.position.x && (space.position.y == unit.position.y - 1 || space.position.y == unit.position.y + 1) ||
							space.position.y == unit.position.y && (space.position.x == unit.position.x - 1 || space.position.x == unit.position.x + 1)
							));
						default: (true); // by default, add all spaces
					})
					spaces.push(space);
			}
		}

		return spaces;
	}
	
	function applySingleUnitStatusEffects(unit:Unit, triggerType:String):Void
	{
		if (unit == null)
			return;
		
		for (status in unit.statuses)
		{
			if (status.data.triggerType == triggerType)
			{
				eventManager.addEvent(function():Void
				{
					unit.doStatusEffectAnim(status.id, false);
				});
				applySkillEffects(unit, unit, status.data.effects);
				eventManager.addEvent(function():Void
				{
					status.changeTurns(-1);
				});
			}
		}
	}

	function applyGlobalStatusEffects(triggerType:String):Void
	{
		for (unit in units)
		{
			applySingleUnitStatusEffects(unit, triggerType);
		}
	}
	
	/**
	 * Call this to add the grid selector UI
	 */
	function addGridSelector():Void
	{
		menuManagerGridSelector.setMenuOptions(gridSelectorOptions);
		menuManagerGridSelector.enable();

		for (grid in grids)
		{
			for (space in grid.spaces)
			{
				if (gridSelectorSpaces.contains(space))
				{
					space.baseSprite.alpha = 1;
				}
				else
				{
					space.baseSprite.alpha = .2;
				}
			}
		}
		cameraTrackerType = GRID;

		executeScriptFunction("onAddGridSelector", []);
	}

	/**
	 * Call this to remove the grid selector UI
	 */
	function removeGridSelector():Void
	{
		for (grid in grids)
		{
			grid.updateFlashingSprites([]);
		}
		
		menuManagerGridSelector.disable();
		if (uiStatus == GRID_INSPECT || uiStatus == GRID_SKILL)
		{
			bottomBar.status.kill();

			if (uiStatus == GRID_INSPECT)
			{
				bottomBar.updateCurrentUnit(currentTurnUnit);
				turnOrderDisplay.topBar.updateCurrentUnit(currentTurnUnit);
				turnOrderDisplay.updateCurrentTurnWithID(turnNum);
				bottomBar.addMenu();
				killDisabledButtons();
			}
			
			uiStatus = SELECTING_SKILLS;
			cameraTrackerType = UNIT;
			menuManagerPlayerUI.enable(false);
		}
		else if (uiStatus == GRID_PLACER_INSPECT)
		{
			bottomBar.updateCurrentUnit(null);

			cameraTrackerType = CENTERED;
			uiStatus = INACTIVE;

			turnOrderDisplay.visible = false;
			
			FlxTween.tween(bottomBar, {alpha: 0}, .6, {
				onComplete: function(f):Void
				{
					bottomBar.visible = false;

					gridUnitPlacer.activate();
				}
			});
		} else if(uiStatus == GRID_ITEM)
		{
			uiStatus = SELECTING_SKILLS;
			new FlxTimer().start(0.001, function(f):Void{
				openItemsMenu();
			});
		} else if(uiStatus == GRID_MOVING){
			uiStatus = SELECTING_SKILLS;
			cameraTrackerType = UNIT;
			menuManagerPlayerUI.enable(false);
		}

		for (grid in grids)
		{
			for (space in grid.spaces)
			{
				space.toggleFlashSprite(false);
				space.baseSprite.alpha = 1;
			}
		}
	}

	/**
	 * Call this to adjust what grid spaces will be in the grid selector
	 * @param type 
	 */
	function updateGridSelectorOptions(type:String = "", ?unoccupied:Bool = false):Void
	{
		gridSelectorSpaces = getAvailableSpacesForSkillType(type, currentTurnUnit, grids);

		if(unoccupied){
			var ogSpaces = [];

			for(space in gridSelectorSpaces){
				if(space.unit == null) ogSpaces.push(space);
			}

			gridSelectorSpaces = ogSpaces;
		}


		gridSelectorOptions = [];

		for (i in 0...Std.int(gridSize.y))
		{
			gridSelectorOptions.push([]);
		}

		for (space in gridSelectorSpaces)
		{
			gridSelectorOptions[Std.int(space.position.y)].push({
				sprite: space.baseSprite,
				cursorDirection: UP,
				clickFunction: function(sprite):Void
				{
					if (uiStatus == GRID_SKILL || uiStatus == GRID_ITEM)
					{
						var skill:SkillData = null;
						var range:SkillRange = null;
						var effects:SkillEffects = null;
						var allowEmptySpaces:Bool = false;

						if(uiStatus == GRID_SKILL){
							skill = selectedSkill;

							range = skill.range;
							effects = skill.effects;
							allowEmptySpaces = skill.allowEmptySpaces;
						} else if(uiStatus == GRID_ITEM){
							var item:ItemData = cast Registry.get(ItemData, currentItem);

							range = item.range;
							effects = item.effects;

							Items.removeItem(currentItem);
						}

						var affectedSpaces = getAffectedSpacesForSkill(range, currentTurnUnit,space.grid, space.position);

						var affectedUnits:Int = 0;

						for(space in affectedSpaces){
							if(space.unit != null) affectedUnits += 1;
						}

						if(affectedUnits > 0 || allowEmptySpaces){
							uiStatus = INACTIVE;
							cameraTrackerType = CENTERED;

							removeGridSelector();

							useSkill(skill, effects, range, currentTurnUnit, space.grid, space.position, function():Void
							{
								endPlayerTurn();
							});
						}
					} else if(uiStatus == GRID_INSPECT || uiStatus == GRID_PLACER_INSPECT){
						if(space.unit != null){
							menuManagerGridSelector.disable();

							var options:Array<CtMenuOption> = getSkillIconMenuOptions();

							if(space.unit.statuses.length > 0){
								options.push({sprite: bottomBar.status, cursorDirection: UP, 
									cancelFunction: options[0].cancelFunction, // work pls
									hoverFunction: function(f):Void{
										bottomBar.updateText("View this Units Status Effects");
									},
									clickFunction: function(f):Void{
										menuManagerUnitInspector.disable();
										openStatusInspector(space.unit);
									}
								});
							}

							menuManagerUnitInspector.setMenuOptions([options]);
							menuManagerUnitInspector.enable();

							bottomBar.descriptionText.visible = true;
							bottomBar.descriptionText.revive();

							for(otherUnit in units){
								if(otherUnit.uniqueUnitID != space.unit.uniqueUnitID){
									otherUnit.alpha = .2;
								}
							}
						}
					} else if(uiStatus == GRID_MOVING){
						moveUnit(currentTurnUnit, currentTurnUnit.grid, space.position);

						allyGrid.updateHighlightedSpace(Constants.color_ally.getLightened(Constants.gridHighlightVal), currentTurnUnit);

						movedThisTurn = true;

						cameraTrackerType = CENTERED;

						uiStatus = INACTIVE;
						
						removeGridSelector();
							
						new FlxTimer().start(1, function(f):Void{
							endPlayerTurn();
						});
					}
				},
				cancelFunction: function(sprite):Void
				{
					bottomBar.status.kill();
					removeGridSelector();
				},
				hoverFunction: function(sprite):Void
				{
					currentSelectedGridSpace = sprite;
					
					if (uiStatus == GRID_SKILL)
					{
						space.grid.updateFlashingSprites(getAffectedSpacesForSkill(selectedSkill.range,
							currentTurnUnit, space.grid, FlxPoint.get(space.position.x, space.position.y)));
					}
					else if(uiStatus == GRID_ITEM)
					{
						var item:ItemData = cast Registry.get(ItemData, currentItem);

						space.grid.updateFlashingSprites(getAffectedSpacesForSkill(item.range, currentTurnUnit, space.grid, FlxPoint.get(space.position.x, space.position.y)));
					}
					else if (uiStatus == GRID_INSPECT || uiStatus == GRID_PLACER_INSPECT)
					{
						if(uiStatus == GRID_PLACER_INSPECT)
						{
							if(space.unit == null){
								turnOrderDisplay.visible = false;
							} else {
								turnOrderDisplay.visible = true;
							}
						}

						bottomBar.updateCurrentUnit(space.unit);
						turnOrderDisplay.topBar.updateCurrentUnit(space.unit);
						turnOrderDisplay.updateCurrentTurn(space.unit);
						space.toggleFlashSprite(true);

						if(space.unit != null && space.unit.statuses.length > 0){
							bottomBar.status.revive();
						} else {
							bottomBar.status.kill();
						}
					} else if(uiStatus == GRID_MOVING){
						space.toggleFlashSprite(true);
					}
				},
				nonHoverFunction: function(sprite):Void
				{
					if (uiStatus == GRID_INSPECT || uiStatus == GRID_PLACER_INSPECT || uiStatus == GRID_MOVING)
					{
						space.toggleFlashSprite(false);
					}
				}
			});
		}
		var i = gridSelectorOptions.length;

		while (i-- > 0)
		{
			if (gridSelectorOptions[i].length <= 0)
			{
				gridSelectorOptions.splice(i, 1);
			}
		}
	}

	function openStatusInspector(unit:Unit):Void{
		currentStatusInspectorUnit = unit;

		statusEffectInfoBox.revive();

		var options:Array<CtMenuOption> = [];
		
		for(status in currentStatusInspectorUnit.statuses){
			var icon = statusEffectBars.getBarByUnit(currentStatusInspectorUnit).getIconByStatus(status);
			options.push({
				sprite: icon.baseSprite, 
				cursorDirection: UP,
				cancelFunction: function(f):Void{
					closeStatusInspector();
				},
				hoverFunction: function(f):Void{
					statusEffectInfoBox.updateStatus(status);
				}
			});
		}

		menuManagerStatusInspector.setMenuOptions([options]);
		menuManagerStatusInspector.enable();
	}

	function closeStatusInspector():Void{
		menuManagerStatusInspector.disable();
		menuManagerUnitInspector.enable();

		statusEffectInfoBox.kill();
	}

	/**
	 * Call this to clear up damage texts that are off screen
	 */
	function removeUnusedDamageTexts():Void
	{
		var removeThese:Array<DamageText> = [];

		for (text in damageTexts.members)
		{
			if (text.y > FlxG.height)
			{
				removeThese.push(text);
			}
		}

		for (text in removeThese)
		{
			damageTexts.remove(text, true);
			text.destroy();
		}
	}

	/**
	 * Call this to start a dialogue box cutscene!!
	 * @param dialogues 
	 */
	function startDialogue(dialogues:Array<String>, ?onComplete:Void->Void):Void
	{
		dialogueBox.loadDialogueFiles(dialogues);
		dialogueBox.openBox();
		dialogueBox.playDialogue();
		onDialogueComplete = onComplete;
		dialogueBg.revive();
	}

	/**
	 * Call this when a dialogue is finished
	 */
	function endDialogues():Void
	{
		new FlxTimer().start(0.1, function(f):Void
		{
			dialogueBg.kill();
			if (onDialogueComplete != null)
				onDialogueComplete();
		});
	}
	
	function killDisabledButtons():Void{
		if(disableEndTurnButton){
			bottomBar.endTurn.kill();
		}
		if(disableInspectButton){
			bottomBar.inspect.kill();
		}
	}

	function setUpScripts():Void
	{
		for (script in battleData.script)
		{
			addScript(Constants.battleScriptPath + script + ".hxc");
		}
	}

	function addScript(path:String):CtScript
	{
		var script = new CtScript(path);

		if (script.script == null)
			return null;

		script.setValue({name: "allyGrid", value: allyGrid});
		script.setValue({name: "enemyGrid", value: enemyGrid});
		script.setValue({name: "grids", value: grids});

		script.setValue({name: "camUI", value: camUI});
		script.setValue({name: "camGame", value: camGame});
		script.setValue({name: "camDialogue", value: camDialogue});

		script.setValue({name: "goBackToOverworld", value: goBackToOverworld});
		
		script.setValue({name: "placeUnit", value: placeUnit});
		script.setValue({name: "placeUnitChain", value: placeUnitChain});

		script.setValue({name: "getUnitByTag", value: getUnitByTag});

		script.setValue({name: "calculateTurnOrder", value: calculateTurnOrder});

		script.setValue({name: "startDialogue", value: startDialogue});

		script.setValue({name: "advanceTurn", value: advanceTurn});
		
		script.setValue({name: "menuManagerPlayerUI", value: menuManagerPlayerUI});
		script.setValue({name: "menuManagerGridSelector", value: menuManagerGridSelector});

		// get / set
		script.setValue({name: "get_disableEndTurnButton", value: get_disableEndTurnButton});
		script.setValue({name: "set_disableEndTurnButton", value: set_disableEndTurnButton});

		script.setValue({name: "get_disableInspectButton", value: get_disableInspectButton});
		script.setValue({name: "set_disableInspectButton", value: set_disableInspectButton});

		script.setValue({name: "get_dialogueBox", value: get_dialogueBox});
		script.setValue({name: "set_dialogueBox", value: set_dialogueBox});

		script.setValue({name: "get_bottomBar", value: get_bottomBar});
		script.setValue({name: "set_bottomBar", value: set_bottomBar});

		script.setValue({name: "get_turnOrderDisplay", value: get_turnOrderDisplay});
		script.setValue({name: "set_turnOrderDisplay", value: set_turnOrderDisplay});

		script.setValue({name: "get_bgLine", value: get_bgLine});
		script.setValue({name: "set_bgLine", value: set_bgLine});

		script.setValue({name: "get_currentTurnUnit", value: get_currentTurnUnit});
		script.setValue({name: "set_currentTurnUnit", value: set_currentTurnUnit});

		scripts.push(script);
		script.executeFunction("create");

		return script;
	}

	// disableEndTurnButton
	
	public function get_disableEndTurnButton():Bool
	{
		return disableEndTurnButton;
	}

	function set_disableEndTurnButton(val:Bool):Void
	{
		disableEndTurnButton = val;
	}

	// disableInspectButton
	
	public function get_disableInspectButton():Bool
	{
		return disableInspectButton;
	}

	function set_disableInspectButton(val:Bool):Void
	{
		disableInspectButton = val;
	}

	// dialogueBox
	
	public function get_dialogueBox():CtDialogueBox
	{
		return dialogueBox;
	}

	public function set_dialogueBox(val:CtDialogueBox):Void{
		dialogueBox = val;
	}

	// bottomBar
	
	public function get_bottomBar():BottomBar
	{
		return bottomBar;
	}

	public function set_bottomBar(val:BottomBar):Void{
		bottomBar = val;
	}
	
	// turnOrderDisplay
	
	public function get_turnOrderDisplay():TurnOrderDisplay
	{
		return turnOrderDisplay;
	}

	public function set_turnOrderDisplay(val:TurnOrderDisplay):Void{
		turnOrderDisplay = val;
	}

	// bgLine
	
	public function get_bgLine():CtSprite
	{
		return bgLine;
	}

	public function set_bgLine(val:CtSprite):Void{
		bgLine = val;
	}

	// currentTurnUnit
	
	public function get_currentTurnUnit():Unit
	{
		return currentTurnUnit;
	}

	public function set_currentTurnUnit(val:Unit):Void{
		currentTurnUnit = val;
	}

	function executeScriptFunction(name:String, args:Array<Any>):Void 
	{
		for (script in scripts)
		{
			script.executeFunction(name, args);
		}
	}

	function executeSingleScriptFunction(scriptName:String, name:String, args:Array<Any>):Dynamic
	{
		for (script in scripts)
		{
			if (script.name == scriptName)
			{
				return script.executeFunction(name, args);
			}
		}

		return null;
	}
	
	public static function setBattle(name:String, type:BattleType):Void
	{
		battleName = name;
		battleType = type;
		battleData = Registry.get(BattleData, battleName);
	}

	function doIntroAnim():Void
	{
		bottomBar.visible = false;
		turnOrderDisplay.visible = false;
		miniHealthBars.visible = false;
		statusEffectBars.visible = false;
		
		hideGrid(allyGrid);
		hideGrid(enemyGrid);

		if (battleType == STORY)
		{
			var isBoss = BattleData.isBoss(battleData);

			var spr = new CtSprite().createColorBlock(FlxG.width, FlxG.height, isBoss ? FlxColor.RED : FlxColor.WHITE);
			spr.camera = camUI;
			add(spr);
			
			eventManager.addEvent(function():Void
			{
				eventManager.startTransaction("fadein");
				FlxTween.tween(spr, {alpha: 0}, 1, {
					onComplete: function(f):Void
					{
						spr.destroy();
						eventManager.finishTransaction("fadein");
					}
				});
			});
		}
		eventManager.addEvent(function():Void
		{
			eventManager.startTransaction("buildGrid");

			buildGrid(allyGrid, 1, FlxEase.quartIn, function():Void
			{
				buildGrid(enemyGrid, 1, FlxEase.quartOut, function():Void
				{
					eventManager.finishTransaction("buildGrid");
				});
			});
		});
		eventManager.addEvent(function():Void
		{
			doGridPlacer();
		});
	}

	function doGridPlacer():Void
	{
		if (battleData.disableUnitPlacer)
		{
			advanceRound(true);
			return;
		}
		
		gridUnitPlacer.inspectTrigger.add(function():Void
		{
			bottomBar.visible = true;
			bottomBar.alpha = 0;
			bottomBar.updateCurrentUnit(null);

			turnOrderDisplay.topBar.updateCurrentUnit(null);
			FlxTween.tween(bottomBar, {alpha: 1}, .3, {
				onComplete: function(f):Void
				{
					uiStatus = GRID_PLACER_INSPECT;

					addGridSelector();
				}
			});
		});
		gridUnitPlacer.activate(function(placedUnits):Void
		{
			if (placedUnits.length == 0)
			{
				advanceRound(true);
			}
			else
			{
				var placements:Array<UnitPlacementInfo> = [];

				for (i in 0...placedUnits.length)
				{
					var unitInfo = placedUnits[i];

					placements.push({
						unitID: unitInfo.unit, 
						grid: allyGrid, 
						position: FlxPoint.get(unitInfo.x, unitInfo.y),
						controllable: true, 
						level: Save.levelUnits.get(unitInfo.unit).getLevel(),
						doAnim: true, 
						placedByPlayer: true
					});
				}

				placeUnitChain(placements, function():Void{
					advanceRound(true);
				});
			}
		});
	}

	function hideGrid(grid:Grid):Void
	{
		for (space in grid.spaces)
		{
			space.visible = false;
			if (space.unit != null)
				space.unit.visible = false;
		}
	}

	function buildGrid(grid:Grid, time:Float, ease:Float->Float, ?onComplete:Void->Void):Void
	{
		FlxTween.num(0, 1, time, {
			ease: ease,
			onComplete: function(f):Void
			{
				if (onComplete != null)
					onComplete();
			}
		}, function(f):Void
		{
			for (i in 0...grid.spaces.length)
			{
				var space = grid.spaces[i];

				if (f >= (i / grid.spaces.length) && !space.visible)
				{
					space.visible = true;
					if (space.unit != null)
					{
						space.unit.visible = true;
						space.unit.doEntranceAnimation();
					}

					CtSound.play(Constants.sfx_gridPlace).pitch = FlxG.random.float(.6, 1.4);
				}
			}
		});
	}

	/**
	 * check if items should be usable this turn
	**/
	public static function checkItemValidity():Bool{
		var list = Items.getListOfAvailableBattleItems();

		return list.length > 0; 
	}

	function openItemsMenu():Void{
		itemsMenu.openPage(Std.int(FlxG.width / 2 - itemsMenu.bg.bgCenter.width / 2));
		itemsMenu.setActivePage();
		menuManagerPlayerUI.disable(false);
		itemsMenuBg.revive();

		for (grid in grids)
		{
			grid.updateFlashingSprites([]);
		}
	}

	function closeItemsMenu(openPlayerUI:Bool = true):Void{
		itemsMenu.removeActivePage();
		itemsMenu.closePage();
		if(openPlayerUI) menuManagerPlayerUI.enable();
		itemsMenuBg.kill();
	}

	function startUsingItem(item:String):Void{
		currentItem = item;

		uiStatus = GRID_ITEM;
		closeItemsMenu(false);

		new FlxTimer().start(0.01, function(f):Void{
			var data:ItemData = cast Registry.get(ItemData, item);

			updateGridSelectorOptions(data.selectType);
			addGridSelector();	
		});
	}

	override function destroy():Void{
		for(script in scripts){
			script.executeFunction("destroy");
			script.destroy();
		}
		scripts = [];
		
		super.destroy();
	}
	
	function cacheAudio():Void{
		// base battle sounds
		var audio:Array<String> = Constants.baseCachableAudios;
		
		audio = audio.concat([
			Constants.mus_victory,
			Constants.sfx_bat_damage,
			Constants.sfx_bat_death,
			Constants.sfx_bat_placeunit,
			Constants.sfx_bossflare,
			Constants.sfx_vic_crash,
			Constants.sfx_resultphone,
			Constants.sfx_levelup,
			Constants.sfx_gridPlace,
			Constants.sfx_ui_gridSelect,
			Constants.sfx_ui_gridScroll
		]);

		// music
		if(FlxG.sound.music == null && battleData.music != "") audio.push(Constants.battleDataMusicPath + battleData.music + ".ogg");

		// add status effect sfx
		for(status in StatusEffect.getListOfStatusEffects()){
			var data = Registry.get(StatusEffectData, status);

			if(data.sound != "") audio.push(Constants.sfx_statusPath + data.sound + ".ogg");
		}

		// add from scripts
		for(script in scripts){
			var result = script.executeFunction("cacheAudio", []);

			if(result is Array){
				audio = audio.concat(result);
			}
		}

		CtCache.cacheAudio(audio);
	}

	#if debug
	function addDebugFunctions():Void
	{
		FlxG.console.registerFunction("advanceTurn", function()
		{
			advanceTurn(1);
		});
	}
	#end
}
