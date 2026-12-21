package battle.ui.turnorder;

class TurnOrderIcon extends FlxSpriteGroup
{
	var shadow:CtSprite;
    public var bg:CtSprite;
    
    public var unitGraphic:CtSprite;
    		
	var pointer:CtSprite;

	var curUnit:Unit;
    
	var ogColor:FlxColor = FlxColor.WHITE;
	 
	var targetLightening:Float = .8;
	var lightening:Float = .8;
	
	public var uniqueID:Int = 0;

	var upperBar:CtSprite;

	var selected:Bool = false;
	var yOffset:Float = 0;

    public function new(upperBar:CtSprite):Void{
        super();
        
		this.upperBar = upperBar;

		shadow = new CtSprite().createFromImage(Constants.turnOrderCircle);
		shadow.color = FlxColor.BLACK;
        add(shadow);

		bg = new CtSprite().createFromImage(Constants.turnOrderCircle);
        add(bg);
        
        unitGraphic = new CtSprite();
        add(unitGraphic);
        
		pointer = new CtSprite().createFromImage(Constants.turnOrderPointer);
		add(pointer);
		
		bg.antialiasing = false;
		unitGraphic.antialiasing = false;
		shadow.antialiasing = false;
    }
    
    override function update(elapsed:Float):Void{
        super.update(elapsed);

		updateSpritePositions(elapsed);
    }
    
	public function updateTurnOrderIcon(unit:Unit):Void
	{
		this.curUnit = unit;

		unitGraphic.loadGraphicFromSprite(curUnit);
		unitGraphic.scale.set(2,2);
		unitGraphic.updateHitbox();

		ogColor = curUnit.controllable ? Constants.color_ally : Constants.color_enemy;

		updateSpritePositions(1);
	}

	public function updateSpritePositions(elapsed:Float):Void
	{
		CtUtil.centerSpriteOnSprite(bg, upperBar, false, true);
		bg.y += yOffset;

		CtUtil.centerSpriteOnSprite(unitGraphic, bg, true, true);

		CtUtil.centerSpriteOnSprite(shadow, bg, true, true);
		shadow.y += 10;
		shadow.alpha = .15 * alpha;

		lightening = CtUtil.lerpThing(lightening, targetLightening, elapsed, 12);

		bg.color = ogColor.getLightened(lightening);

		unitGraphic.alpha = (FlxMath.bound(1 - lightening, 0.3, 1) * alpha);

		var offset:Float = 15;

		if(selected){
			yOffset = CtUtil.lerpThing(yOffset, offset, elapsed);
		} else {
			yOffset = CtUtil.lerpThing(yOffset, 0, elapsed);
		}

		CtUtil.centerSpriteOnSprite(pointer, bg, true, false);
		pointer.alpha = yOffset / offset * alpha;
		pointer.y = bg.y - pointer.height - 15;
	}

	public function updateCurrentTurn(unit:Unit):Void
	{
		if (unit != null && curUnit.uniqueUnitID == unit.uniqueUnitID)
		{
			selected = true;
			targetLightening = 0;
		}
		else
		{
			selected = false;
			targetLightening = 0.9;
		}
	}

	public function updateCurrentTurnWithID(id:Int):Void
	{
		if (id == uniqueID)
		{
			selected = true;
			targetLightening = 0;
		}
		else
		{
			selected = false;
			targetLightening = 0.9;
		}
	}
}