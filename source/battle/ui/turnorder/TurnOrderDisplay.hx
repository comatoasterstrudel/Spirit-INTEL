package battle.ui.turnorder;

class TurnOrderDisplay extends FlxSpriteGroup
{
	public var topBar:TopBar;

	public var upperBar:CtSprite;
	var upperBarDark:CtSprite;
	var upperBarOverlay:CtSprite;

    var iconAmount:Int;
    
    var icons:Array<TurnOrderIcon> = [];
    
    var aliveIcons:Array<FlxSprite> = [];
    
    public function new(gridSize:FlxPoint):Void{
        super();
        
		upperBar = new CtSprite().createFromImage(Constants.turnOrderDisplayUpperBarGraphicPath);
		upperBar.setGraphicSize(Constants.turnOrderDisplayStartingX, upperBar.height);
		upperBar.updateHitbox();
		upperBar.x = 0;
		add(upperBar);
        
		upperBarDark = new CtSprite(Constants.turnOrderDisplayStartingX).createFromImage(Constants.turnOrderDisplayUpperBarDarkGraphicPath);
		upperBarDark.color = 0xFFA9A9A9;
		upperBarDark.setGraphicSize(FlxG.width - Constants.turnOrderDisplayStartingX, upperBar.height);
		upperBarDark.updateHitbox();
		add(upperBarDark);

		upperBarOverlay = new CtSprite(upperBar.x + upperBar.width, upperBar.y).createFromImage(Constants.turnOrderDisplayUpperBarOverlayGraphicPath);
		upperBarOverlay.updateHitbox();
		add(upperBarOverlay);

		topBar = new TopBar(this);
		add(topBar);
        
        iconAmount = Std.int((gridSize.x * gridSize.y) * 2);
        
        for(i in 0...iconAmount){
            var icon = new TurnOrderIcon(upperBarDark);
            add(icon);
             
            icon.kill();
            
            icons.push(icon);
        }

		icons.reverse();
		
		updateTurnOrderDisplay([]);
		topBar.updateCurrentUnit(null);
    }
    
    public function updateTurnOrderDisplay(turnOrder:Array<Unit>):Void{
        for(icon in icons){
            icon.kill();
			icon.uniqueID = -1;
        }
        
        aliveIcons = [];
        
        for(i in 0...turnOrder.length){
            icons[i].revive();
            icons[i].updateTurnOrderIcon(turnOrder[i]);
            
            aliveIcons.push(icons[i].bg);

			icons[i].uniqueID = i;
        }

		var bgs:Array<CtSprite> = [];

		for(i in icons){
			if(i.alive){
				bgs.push(i.bg);
			}
		}

		// resize stuff here

		var spacing:Float = 20;
		var centered:Bool = false;

		while(!centered || bgs.length > 0 && bgs[0].x < (upperBarOverlay.x + upperBarOverlay.width + 5)){
			CtUtil.centerGroup(X, cast bgs, spacing, (upperBarDark.x + upperBarDark.width / 2) + upperBarOverlay.width / 2);
			spacing -= 0.1;

			centered = true;
		}

		if(turnOrder.length > 0){
			upperBarDark.color = 0xFFDADADA;
			upperBarDark.createFromImage(Constants.turnOrderDisplayUpperBarDarkGraphicPath);
			upperBarDark.setGraphicSize(FlxG.width - Constants.turnOrderDisplayStartingX, upperBar.height);
			upperBarDark.updateHitbox();
		} else {
			upperBarDark.color = FlxColor.WHITE;
			upperBarDark.createFromImage(Constants.turnOrderDisplayUpperBarGraphicPath);
			upperBarDark.setGraphicSize(FlxG.width - Constants.turnOrderDisplayStartingX, upperBar.height);
			upperBarDark.updateHitbox();
		}
	}

	public function updateCurrentTurn(unit:Unit):Void
	{ 
		for (icon in icons)
		{
			if (!icon.alive)
				continue;

			icon.updateCurrentTurn(unit);
		}
	}

	public function updateCurrentTurnWithID(id:Int):Void
	{ 
		for (icon in icons)
		{
			if (!icon.alive)
				continue;

			icon.updateCurrentTurnWithID(id);
		}
	}
}