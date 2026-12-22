package config;

class ConfigMenu extends FlxSubState
{
    // signals
    public var onStart = new FlxSignal();
    public var onExit = new FlxSignal();

    // camera heh
    var camConfig:CtCamera;

    // bg
    var bg:PlayerMenuPageBg;

    // menu manager
    var menuManager:CtMenuManager;
    var cursor:Cursor;

    // texts
    var texts:Array<CtText> = [];
    var rightTexts:Map<String, ConfigRightText> = [];

    // arrows
    var lArrow:CtSprite;
    var rArrow:CtSprite;
    
    var curOption:Option;

    var changesMade:Bool = false;

    override function create():Void{
        super.create();

        initCamera();

        bg = new PlayerMenuPageBg();
        bg.makeBg(Std.int(FlxG.width / 1.3), Std.int(FlxG.height / 1.3));
        bg.position(Std.int(FlxG.width / 2 - bg.bgCenter.width / 2));
        bg.camera = camConfig;
        add(bg);

        setUpMenu();

        makeTexts();

        addArrows();
    }

    override function update(elapsed:Float):Void{
        super.update(elapsed);

        menuManager.update();

        handleInput();
    }

    function initCamera():Void{
        camConfig = new CtCamera();
        camConfig.bgColor.alpha = 0;
        FlxG.cameras.add(camConfig, false);
    }

	function setUpMenu():Void
	{
		menuManager = new CtMenuManager();
		cursor = new Cursor(Constants.cursorArrowGraphic);
        cursor.camera = camConfig;
		add(menuManager.addCursor(cursor, 20, false));
	}

    function makeTexts():Void{
        var menuOptions:Array<Array<CtMenuOption>> = [];

        for (name => option in Config.options){
            var lText = addText(option.base.name);
            var rText = addRightText(option, lText);

            menuOptions.push([{sprite: lText, cursorDirection: LEFT, 
                cancelFunction: function(f):Void{
                    menuManager.disable();
                    close();
                    if(changesMade) Save.saveConfig();
                }, 
                hoverFunction: function(f):Void{
                    setCurrentOption(option);
                    for(arrow in [lArrow, rArrow]){
                        CtUtil.centerSpriteOnSprite(arrow, rightTexts.get(option.base.id), false, true);
                    }
                }
            }]);
        }

        for (name => option in Config.options){
            rightTexts.get(name).updateText();
        }

        menuManager.setMenuOptions(menuOptions);
    }

    function addText(text:String):CtText{
        var txt = new CtText(bg.bgCenter.x + 80,0,text);
        txt.setFormat(Constants.fontName, 50, FlxColor.BLACK);
        txt.camera = camConfig;
        add(txt);

        texts.push(txt);

        CtUtil.centerGroup(Y, cast texts, 30);

        return txt;
    }

    function addRightText(option:Option, leftText:CtText):ConfigRightText{
        var txt = new ConfigRightText(option, leftText, bg.bgCenter);
        txt.camera = camConfig;
        add(txt);

        rightTexts.set(option.base.id, txt);

        return txt;
    }

    function addArrows():Void{
        lArrow = new CtSprite().createFromImage(Constants.configMenuArrowPath);
        lArrow.camera = camConfig;
        lArrow.antialiasing = false;
        lArrow.kill();
        add(lArrow);

        rArrow = new CtSprite().createFromImage(Constants.configMenuArrowPath);
        rArrow.camera = camConfig;
        rArrow.antialiasing = false;
        rArrow.flipX = true;
        rArrow.kill();
        add(rArrow);

        for(arrow in [lArrow, rArrow]) arrow.x = bg.bgCenter.x + Constants.configMenuMiddlePos - arrow.width / 2;
        lArrow.x -= 200;
        rArrow.x += 200;
    }

    function setCurrentOption(option:Option):Void{
        curOption = option;
    }

    function handleInput():Void{
        var left = CtControls.checkInput("left", JUSTPRESSED);
        var right = CtControls.checkInput("right", JUSTPRESSED);

        if(left || right){
            switch(curOption.type){
                case INT:
                    var value = Config.optionValues.get(curOption.base.id);
                    value += (left ? -curOption.intIncreaseValue : curOption.intIncreaseValue);

                    if(value > curOption.intMaxValue) value = curOption.intMinValue;
                    else if(value < curOption.intMinValue) value = curOption.intMaxValue;

                    Config.optionValues.set(curOption.base.id, value);
                case STRING:
                    var value = Config.optionValues.get(curOption.base.id);
                    value += (left ? -1 : 1);

                    if(value >= curOption.stringPossibleValues.length) value = 0;
                    else if(value < 0) value = curOption.stringPossibleValues.length - 1;

                    Config.optionValues.set(curOption.base.id, value);
                case BOOL:
                    Config.optionValues.set(curOption.base.id, !Config.optionValues.get(curOption.base.id));
            }

            rightTexts.get(curOption.base.id).updateText();

            changesMade = true;

            CtSound.play(Constants.sfx_ui_scroll);
        }
    }

    public function start():Void{
        if(menuManager != null) menuManager.enable();

        onStart.dispatch();

        changesMade = false;

        lArrow.revive();
        rArrow.revive();
    }

    override function close():Void{
        super.close();
        onExit.dispatch();

        lArrow.kill();
        rArrow.kill();
    }
}