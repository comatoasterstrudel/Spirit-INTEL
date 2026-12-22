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
    }

    override function update(elapsed:Float):Void{
        super.update(elapsed);

        menuManager.update();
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
            menuOptions.push([{sprite: addText(option.base.name), cursorDirection: LEFT, cancelFunction: function(f):Void{
                menuManager.disable();
                close();
            }}]);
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

    public function start():Void{
        if(menuManager != null) menuManager.enable();

        onStart.dispatch();

        trace("hello");
    }

    override function close():Void{
        super.close();
        onExit.dispatch();
    }
}