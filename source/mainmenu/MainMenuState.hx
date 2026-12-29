package mainmenu;

class MainMenuState extends FlxState
{
	var texts:FlxTypedGroup<CtText>;

	var menuManager:CtMenuManager;
	var cursor:Cursor;
	var menuOptions:Array<Array<CtMenuOption>> = [];

	var bg:CtSprite;
	var logo:CtSprite;
    
	var statusText:CtText;

	var configMenu:ConfigMenu;

	var camMenu:CtCamera;
	var blur = new BlurFilter();

    override function create():Void{
        super.create();
        
		initCamera();

		bg = new CtSprite().createFromImage(Constants.mainMainBgPath);
		bg.screenCenter();
		add(bg);
		
		setUpMenu();

		addTexts(Constants.mainMenuIntroTime);

		logo = new CtSprite(30, 40).createFromImage(Constants.mainMenuLogoPath, .7);
		add(logo);

		statusText = new CtText(0, 0, "", Constants.fontName, 30);
		statusText.alpha = .5;

		if(GameStatus.isPrologueDemo()){
			statusText.text = "PROLOGUE DEMO";
		} else {
			statusText.text = "";
		}

		statusText.setPosition(FlxG.width - statusText.width - 3, FlxG.height - statusText.height - 3);
		add(statusText);

		configMenu = new ConfigMenu();
		configMenu.onStart.add(function():Void{
			menuManager.disable();
			camMenu.filters.push(blur);
		});
		configMenu.onExit.add(function():Void{
			menuManager.enable(false);
			camMenu.filters.remove(blur);
		});

		doIntroAnim();

		cacheAudio();

		addMusic();
    }

	override function update(elapsed:Float):Void
	{
		super.update(elapsed);

		menuManager.update();
	}

	function initCamera():Void{
		camMenu = new CtCamera();
		camMenu.filters = [];
		FlxG.cameras.add(camMenu, true);
	}

	/**
	 * Call this to set up the MenuManager. in a seperate function for tidiness
	 */
	function setUpMenu():Void
	{
		menuManager = new CtMenuManager();
		cursor = new Cursor(Constants.cursorArrowGraphic);
		add(menuManager.addCursor(cursor, 20, false));

		texts = new FlxTypedGroup<CtText>();
		add(texts);
	}

	function addTexts(delay:Float = 0):Void
	{
		clearMenuOptions();

		addOption("New File", function():Void
		{
			menuManager.disable();

			var saveloadmenu = new SaveLoadMenu(NEWGAME, "mainmenu", null, function():Void
			{
				menuManager.enable();
			});

			saveloadmenu.leaveSignal.add(removeMusic);

			destroySubStates = true;

			openSubState(saveloadmenu);
		});

		var allowContinue:Bool = Save.isAnySaveStarted();
		
		var continueText:CtText = addOption("Continue", function():Void
		{
			if (allowContinue)
			{
				menuManager.disable();

				var saveloadmenu = new SaveLoadMenu(CONTINUE, "mainmenu", null, function():Void
				{
					menuManager.enable();
				});

				saveloadmenu.leaveSignal.add(removeMusic);

				destroySubStates = true;

				openSubState(saveloadmenu);
			}
		});

		var eraseText:CtText = addOption("Erase File", function():Void
		{
			if (allowContinue)
			{
				menuManager.disable();

				destroySubStates = true;

				openSubState(new SaveLoadMenu(ERASE, "mainmenu", function():Void
				{
					FlxG.camera.shake(0.05, 0.1, null, true, X);
					addTexts();
					menuManager.enable();
				}, function():Void
				{
					menuManager.enable();
				}));
			}
		});

		if (!allowContinue)
		{
			continueText.alpha = .25;
			eraseText.alpha = .25;
		}

		addOption("Config", function():Void
		{
			destroySubStates = false;

			openSubState(configMenu);

			new FlxTimer().start(.001, function(f):Void{
				configMenu.start();
			});
		});

		addOption("Quit", function():Void
		{
			Sys.exit(1);
		});

		#if debug
		addOption("DEBUG: Level Select", function():Void
		{
			menuManager.disable();

			var saveloadmenu = new SaveLoadMenu(CONTINUEDEBUG, "mainmenu", null, function():Void
			{
				menuManager.enable();
			});

			saveloadmenu.leaveSignal.add(removeMusic);
			
			destroySubStates = true;
			
			openSubState(saveloadmenu);
		});

		#if addCrashOption
		addOption("DEBUG: Crash", function():Void // testing cataclysm LOL
		{
			var funny:CtSprite = null;
			trace(funny.x);
		});
		#end
		#end

		menuManager.setMenuOptions(menuOptions);

		new FlxTimer().start(delay, function(f):Void
		{
			menuManager.enable();
		});
	}

	function addOption(text:String, onClick:Void->Void):CtText
	{
		var text = new CtText(140, 0, text, Constants.fontName, 50);
		texts.add(text);

		CtUtil.centerGroup(Y, cast texts.members, 3, FlxG.height / 2 + 110);

		menuOptions.push([
			{
				sprite: text,
				clickFunction: function(f):Void
				{
					onClick();
				},
				cursorDirection: LEFT
			}
		]);
		return text;
	}

	function clearMenuOptions():Void
	{
		var destroyThese:Array<CtText> = [];

		for (text in texts.members)
		{
			destroyThese.push(text);
		}

		texts.clear();

		for (i in destroyThese)
		{
			i.destroy();
		}

		menuOptions = [];
		menuManager.disable();
	}
	function doIntroAnim():Void
	{
		var black = new CtSprite().createColorBlock(FlxG.width, FlxG.height, FlxColor.BLACK);
		add(black);

		FlxTween.tween(black, {alpha: 0}, Constants.mainMenuIntroTime, {
			onComplete: function(f):Void
			{
				black.destroy();
			}
		});
	}

	function addMusic():Void{
		CtSound.playMusic(Constants.mus_title);
	}

	function removeMusic():Void{
		FlxG.sound.music.fadeOut(.25, 0, function(f):Void{
			FlxG.sound.music.stop();
			FlxG.sound.music.destroy();
			FlxG.sound.music = null;
		});
	}

	function cacheAudio():Void{
		var audio:Array<String> = Constants.baseCachableAudios;

		audio = audio.concat([
			Constants.mus_title,
		]);

		CtCache.cacheAudio(audio);
	}
	
	override function destroy():Void{
		configMenu.destroy();

		super.destroy();
	}
}